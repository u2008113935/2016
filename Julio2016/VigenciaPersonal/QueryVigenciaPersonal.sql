
SELECT dFecIngIns, YEAR(GETDATE()) - YEAR(dFecNacPer), cNomPerson, dFecNacPer, dFecCesIns
FROM SIPMPERSONAL
WHERE --cNomPerson LIKE '%%'
    YEAR(GETDATE()) - YEAR(dFecNacPer) >= 40
	AND dFecCesIns IS NULL
ORDER BY  YEAR(GETDATE()) - YEAR(dFecNacPer) DESC

