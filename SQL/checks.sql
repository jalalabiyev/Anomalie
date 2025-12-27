CREATE SCHEMA IF NOT EXISTS silver_calgari;

CREATE TABLE silver_calgari.building_permit AS
WITH cleaned AS (
  SELECT
    nullif(trim(permitnum), '') AS permitnum,
    nullif(trim(statuscurrent), '') AS statuscurrent,

    -- dates: TEXT -> DATE 
    CASE  WHEN applieddate IS NOT NULL AND length(applieddate) >= 10 THEN left(applieddate, 10)::date END AS applied_date,
    CASE WHEN issueddate    IS NOT NULL AND length(issueddate)    >= 10 THEN left(issueddate,10)::date END AS issued_date,
    CASE WHEN completeddate IS NOT NULL AND length(completeddate) >= 10 THEN left(completeddate,10)::date END AS completed_date,
    -- numerics: TEXT -> INT/NUMERIC/DOUBLE 
    CASE
      WHEN nullif(trim(housingunits),'') ~ '^\d+$' THEN housingunits::int
    END AS housing_units,

    CASE
      WHEN regexp_replace(coalesce(estprojectcost,''), '[^0-9\.\-]', '', 'g') ~ '^-?\d+(\.\d+)?$'
      THEN regexp_replace(estprojectcost, '[^0-9\.\-]', '', 'g')::numeric(14,2)
    END AS est_project_cost,

    CASE
      WHEN nullif(trim(totalsqft),'') ~ '^\d+$' THEN totalsqft::int
    END AS total_sqft,

    CASE
      WHEN regexp_replace(coalesce(latitude,''),  '[^0-9\.\-]', '', 'g') ~ '^-?\d+(\.\d+)?$'
      THEN regexp_replace(latitude, '[^0-9\.\-]', '', 'g')::double precision
    END AS latitude,

    CASE
      WHEN regexp_replace(coalesce(longitude,''), '[^0-9\.\-]', '', 'g') ~ '^-?\d+(\.\d+)?$'
      THEN regexp_replace(longitude, '[^0-9\.\-]', '', 'g')::double precision
    END AS longitude,

    CASE
      WHEN nullif(trim(locationcount),'') ~ '^\d+$' THEN locationcount::int
    END AS location_count,

    -- I keep the other text columns as they are.
    nullif(trim(permittype),'')        AS permittype,
    nullif(trim(permittypemapped),'')  AS permittypemapped,
    nullif(trim(permitclass),'')       AS permitclass,
    nullif(trim(permitclassgroup),'')  AS permitclassgroup,
    nullif(trim(permitclassmapped),'') AS permitclassmapped,
    nullif(trim(workclass),'')         AS workclass,
    nullif(trim(workclassgroup),'')    AS workclassgroup,
    nullif(trim(workclassmapped),'')   AS workclassmapped,
    nullif(trim(description),'')       AS description,
    nullif(trim(applicantname),'')     AS applicantname,
    nullif(trim(contractorname),'')    AS contractorname,
    nullif(trim(originaladdress),'')   AS originaladdress,
    nullif(trim(communitycode),'')     AS communitycode,
    nullif(trim(communityname),'')     AS communityname,
    nullif(trim(locationtypes),'')     AS locationtypes,
    nullif(trim(locationaddresses),'') AS locationaddresses,
    nullif(trim(locationswkt),'')      AS locationswkt,
    nullif(trim(locationsgeojson),'')  AS locationsgeojson,

    --  quote + clean alias
    ":@computed_region_4b54_tmc4" AS computed_region_4b54_tmc4,
    ":@computed_region_4a3i_ccfj" AS computed_region_4a3i_ccfj,
    ":@computed_region_kxmf_bzkv" AS computed_region_kxmf_bzkv,
    ":@computed_region_p8tp_5dkv" AS computed_region_p8tp_5dkv,
    ":@computed_region_qeuu_piif" AS computed_region_qeuu_piif,
    ":@computed_region_xxr9_iwz2" AS computed_region_xxr9_iwz2,
    "point.type"                  AS point_type,
    "point.coordinates"           AS point_coordinates
  FROM bronze.building_permit_raw
),
dedup AS (
  SELECT
    *,
    row_number() OVER (
      PARTITION BY permitnum
      ORDER BY coalesce(issued_date, applied_date, completed_date) DESC NULLS LAST
    ) AS rn
  FROM cleaned
)
SELECT * FROM dedup WHERE rn = 1;
