

SET LANGUAGE spanish;

SELECT  --TOP 5 
		Anio = YEAR(S.dFecSolCre), NomMes = DATENAME(MONTH,S.dFecSolCre), 
		FechaSolicitud = LEFT(CAST(S.dFecSolCre AS DATE),10), S.cCodSolCre, T.cDesMotSol 
FROM KPYMSolicitud	S
	LEFT JOIN KPYTMOTSOLICI T
		ON T.cCodMotSol =  S.cCodMotSol AND T.lConEstado = 1
WHERE YEAR(S.dFecSolCre) = '2013'
ORDER BY S.dFecSolCre

-- (2,390,481 row(s) affected)
-- (425,375 row(s) affected) - 2016

-- SELECT  TOP 5 * FROM KPYTMOTSOLICI