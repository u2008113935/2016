
/*

SELECT * 
FROM KPYHSalCarAna
WHERE dFecProces BETWEEN '2014-04-01'  AND '2015-03-31'	AND cCodOficin = '073' 	
ORDER BY dFecProces


SELECT * FROM [GENTOficinas] 
WHERE cDesOficin LIKE '%CHUPACA%'

SELECT * FROM [sipmpersonal] 
WHERE --cCodPerson = 'AHUAYN'
	cNomPerson LIKE '%Chavez%Estrada%Romeld%'

*/

/*
	
	Metas de los Asesores de Negocios de la Agencia Chupaca – Bruno Terreros. 
	Así como el cumplimiento mensual de estas. Desde el 01-04-2014 al 31-03-2015 (Metas versus Ejecución).

*/

SELECT	cCodOficin, cCodUsuAna, dFecProces,
		nSalCarTot   = (nMonSalVig + nSalCreJud), nSalVen830   = (nSalCreR2 + nSalCreR3),
		nMonSalVen   = (nSalCreVen), nMonSalJud = (nSalCreJud), nNumCreNue = (nNumCreNueCom),
		nNumCreRep   = (nNumCreRepCom), nNumCliTot = (nNumCliAna), 
		nMonIngGen   = (ISNULL(nMonIngGen,0.00)), nMonProvCre  = (ISNULL(nMonProvCre,0.00)), lEstadoSal
INTO #curSalCarAna
--SELECT TOP 5 *
FROM KPYHSalCarAna
WHERE --cCodOficin = '073' AND 
	dFecProces BETWEEN '2015-01-01'  AND '2016-03-31' 
	AND cCodUsuAna = 'OCHAVE' AND lEstadoSal = 1
--GROUP BY cCodOficin, cCodUsuAna, dFecProces
ORDER BY dFecProces

/*
	SELECT * FROM #curSalCarAna
	DROP TABLE #curSalCarAna
*/

CREATE TABLE #curFinMes01 (cCodFinMes01 INT,cFinMesPri01 DATETIME)

INSERT INTO #curFinMes01 VALUES
(1,'2015-01-31'),
(2,'2015-02-28'),
(3,'2015-03-31'),
(4,'2015-04-30'),
(5,'2015-05-31'),
(6,'2015-06-30'),
(7,'2015-07-31'),
(8,'2015-08-31'),
(9,'2015-09-30'),
(10,'2015-10-31'),
(11,'2015-11-30'),
(12,'2015-12-31'),
(13,'2016-01-31'),
(14,'2016-02-29'),
(15,'2016-03-31')

/*

	Desde el 01-04-2014 al 31-03-2015

	SELECT * FROM #curFinMes01

*/

SELECT  cCodOficin, cCodUsuAna, dFecProces,
		nSalCarTot   = (nSalCarTot), nSalVen830   = (nSalVen830), nMonSalVen   = (nMonSalVen),
        nMonSalJud   = (nMonSalJud), nNumCreNue   = (nNumCreNue), nNumCreRep   = (nNumCreRep),
        nNumCliTot   = (nNumCliTot), nMonIngGen   = (ISNULL(nMonIngGen,0.00)), nMonProvCre  = (ISNULL(nMonProvCre,0.00))
INTO #curSalCarAna01
FROM #curSalCarAna
WHERE dFecProces IN (SELECT cFinMesPri01 FROM #curFinMes01)
ORDER BY dFecProces

-- SELECT * FROM #curSalCarAna01

---------------------------------------------------------------------------------------------------------

-- METAS DE LOS ASESORES

SELECT  cCodPeriodo, cCodOficin, cCodUsuAna, 
		nSalCarTotMet = SUM(ISNULL(nSalCreMet,0.00)), nSalVen830Met = SUM(ISNULL(nSalVen23,0.00)),
		nSalVenJudMet = SUM(ISNULL(nSalVenJud,0.00)), nNumCreNueMet = SUM(ISNULL(nNumNueMet,0.00)),
        nNumCliTotMet = SUM(ISNULL(nNumCliMet,0.00))
--SELECT *
INTO #curMetAnaCre
-- SELECT TOP 5 *
FROM KPYMMetAnaCre
WHERE   --cCodOficin = '073' 		
	cCodPeriodo BETWEEN '2015/01' AND '2016/03'
    AND cCodUsuAna = 'OCHAVE'
GROUP BY cCodPeriodo, cCodOficin, cCodUsuAna

---------------------------------------------------------------------------------------------------------

SELECT  A.cCodOficin, Oficina = O.cDesOficin, CodigoAsesor = A.cCodUsuAna, NombreAsesor = SP.cNomPerson, 			
		FechaProceso = LEFT(CAST(A.dFecProces AS DATE),7), 
		SaldoCarteraTotal = A.nSalCarTot, SaldoCarteraTotalMeta = ISNULL(B.nSalCarTotMet,0),
		SaldoVencido830 = A.nSalVen830, SaldoVencido830Meta = ISNULL(B.nSalVen830Met,0), 
		SaldoVencido = A.nMonSalVen, SaldoJudicial = A.nMonSalJud, SaldoVencidoJudicialMeta = ISNULL(B.nSalVenJudMet,0),
		NumeroCreditosNuevos = A.nNumCreNue, NumeroCreditosNuevosMeta = ISNULL(B.nNumCreNueMet,0), 
		--A.nNumCreRep, 
		NumeroClientesTotal = A.nNumCliTot, NumeroClientesTotalMeta = ISNULL(B.nNumCliTotMet,0)
		/*
		A.nMonIngGen, A.nMonProvCre,
		cCodPeriodo = ISNULL(REPLACE(B.cCodPeriodo,'/','-'),''), cCodOficin = ISNULL(B.cCodOficin,''), 
		cCodUsuAna= ISNULL(B.cCodUsuAna,'')		 		
		*/
FROM #curSalCarAna01 A
	LEFT JOIN #curMetAnaCre B
		ON B.cCodUsuAna = A.cCodUsuAna AND REPLACE(B.cCodPeriodo,'/','-') = LEFT(CAST(A.dFecProces AS DATE),7)	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna		
ORDER BY A.dFecProces

-- (69 row(s) affected)


/*
	
	DROP TABLE #curSalCarAna
	DROP TABLE #curSalCarAna01
	DROP TABLE #curFinMes01
	DROP TABLE #curMetAnaCre

*/