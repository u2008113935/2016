
SELECT *
FROM GENTCodCiiu

/*
SELECT a.name, a.crdate, b.text
FROM sysobjects a 
	INNER JOIN syscomments b
		ON a.id = b.id
WHERE b.text LIKE '%CIIU%'
*/