SELECT machineid AS machine_id, datetime, volt, rotate, pressure, vibration
FROM pdm.pdm_telemetry
WHERE datetime >= :start_date AND datetime < :end_date
ORDER BY machineid, datetime;
