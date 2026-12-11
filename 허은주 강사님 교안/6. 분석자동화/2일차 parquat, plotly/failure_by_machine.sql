SELECT machineid AS machine_id, COUNT(*) AS failure_count
FROM pdm.pdm_failures
GROUP BY machineid
ORDER BY failure_count DESC, machineid;
