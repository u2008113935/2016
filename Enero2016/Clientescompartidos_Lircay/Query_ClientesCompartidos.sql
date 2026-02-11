


SELECT 
	A.cCodUsuAna,A.cCodCtaCre, C.cCodCliente, A.cCodOficin
-- INTO #curListAsesorCliente00			-- DROP TABLE #curListAsesorCliente00
FROM KPYMCRECONVEN A	
	INNER JOIN [GENMCRECLI] B 
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin 
		AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin 
		AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
WHERE A.cEstCreCon IN ('F','H') 
	--AND A.cCodOficin = '044'

ORDER BY B.cCodCliente

SELECT * FROM #curListAsesorCliente00

-- (350,997 row(s) affected)

SELECT cCodCliente, Indicador	=	COUNT(cCodCliente)
INTO #curListAsesorCliente01
FROM #curListAsesorCliente00
GROUP BY cCodCliente
HAVING COUNT(cCodCliente) > 1 
ORDER BY COUNT(cCodCliente) DESC

SELECT *
FROM #curListAsesorCliente01

SELECT  cCodUsuAna, cCodCliente, cCodOficin,
		Ind = CASE cCodOficin
				WHEN '044' THEN '1'
				ELSE 0
			  END
INTO #curListAsesorCliente02
FROM #curListAsesorCliente00
WHERE cCodCliente IN (SELECT cCodCliente FROM #curListAsesorCliente01)	
GROUP BY cCodUsuAna, cCodCliente, cCodOficin
ORDER BY cCodCliente

SELECT cCodUsuAna, 	cCodCliente,	cCodOficin
INTO #curListAsesorCliente03
FROM #curListAsesorCliente00
WHERE cCodCliente	IN (SELECT cCodCliente FROM #curListAsesorCliente02 WHERE Ind = '1')
GROUP BY cCodUsuAna, cCodCliente,	cCodOficin
ORDER BY cCodCliente

/*
JCAMPO	107010563545	044
YQUISE	107010563545	044
JCAMPO	107010563602	044
YQUISE	107010563735	044
HPAROD	107010564121	044
YQUISE	107010564121	044
SSALDA	107010597865	044
YQUISE	107010597865	044
YQUISE	107010600628	044
CRAMOS	107010600644	044
HPAROD	107010634098	044
CRAMOS	107010638941	044
YQUISE	107010638941	044
*/

SELECT *
FROM #curListAsesorCliente03	-- 378

SELECT cCodCliente,Num = COUNT(cCodCliente) 
INTO #curUnicos
FROM #curListAsesorCliente03
GROUP BY cCodCliente
HAVING COUNT(cCodCliente) = 1

SELECT cCodUsuAna, cCodCliente, cCodOficin
INTO #curListAsesorCliente04
FROM #curListAsesorCliente03
WHERE cCodCliente NOT IN (SELECT cCodCliente FROM #curUnicos)
ORDER BY cCodCliente

-- SELECT * FROM #curListAsesorCliente04 ORDER BY cCodCliente

SELECT  CodigoAsesor =	A.cCodUsuAna, NombreAsesor = B.cNomPerson, CodigoCliente = A.cCodCliente, 
		NombreCliente = C.cNomCliente, CodigoOficina = A.cCodOficin, Oficina = O.cDesOficin
FROM #curListAsesorCliente04 A
	INNER JOIN [sipmpersonal] B
		ON B.cCodPerson = A.cCodUsuAna	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = A.cCodCliente
	INNER JOIN [GENTOficinas] O
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'
-- WHERE A.cCodCliente = '107010638941'
ORDER BY A.cCodCliente


DROP TABLE #curListAsesorCliente00
DROP TABLE #curListAsesorCliente01
DROP TABLE #curListAsesorCliente02
DROP TABLE #curListAsesorCliente03
DROP TABLE #curListAsesorCliente04


SELECT *
FROM [GENTOficinas] 
WHERE lConEstado = '1' AND cDesOficin LIKE '%LIRCAY%'

