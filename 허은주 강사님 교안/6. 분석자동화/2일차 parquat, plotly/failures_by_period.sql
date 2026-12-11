SELECT datetime, machineid AS machine_id, failure
FROM pdm.pdm_failures
WHERE datetime >= :start_date
  AND datetime <  :end_date
ORDER BY datetime, machineid, failure;
