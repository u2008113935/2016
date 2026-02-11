

SELECT  DISTINCT dFecProces
INTO #curCierres		-- DROP TABLE #curCierres
FROM KPYHSALCARTOT
WHERE dFecProces BETWEEN '2015-01-01' AND '2016-11-30'
ORDER BY dFecProces


SELECT  FechaCierre = MAX(dFecProces)
INTO #curCierres01
FROM #curCierres
WHERE YEAR(dFecProces) = '2015'
		AND MONTH(dFecProces) = '1'


INSERT INTO #curCierres01
SELECT  FechaCierre = MAX(dFecProces)
FROM #curCierres
WHERE YEAR(dFecProces) = '2016'
		AND MONTH(dFecProces) = '11'

/*
	
	SELECT * FROM #curCierres01
	ORDER BY FechaCierre

*/

/*
DELETE FROM #curCierres01 
WHERE FechaCierre = '2015-03-31'
*/


SELECT	TOP 1  
		CodigoCliente = B.cCodCliente,	CodigoCredito = A.ccodctacre, CRE.cCodSolCre,	
		SaldoCapital  = A.nmonsalcap, TipoCambio = A.nTipCamFij,		
		SaldoCapitalSoles =  CASE A.ccodtipmon 
								WHEN '1' THEN A.nmonsalcap
								WHEN '2' THEN A.nmonsalcap * A.nTipCamFij
							END,
		MontoDesemb = CRE.nMonCapDes,
		Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				END,
		MontoDesembSoles = 
				CASE cre.cCodTipMon
					WHEN '1' THEN CRE.nMonCapDes
					WHEN '2' THEN CRE.nMonCapDes * A.nTipCamFij
				END,						
		TipoCredito = STC.cDesTipCre, SubProductoCrediticio = STC.cDesSubcRE, TEM = CRE.nTasintCom ,
		A.cEstCreCon	, A.cCodTipCre	, A.cCodProduc	, A.cCodSubPro	, A.cCodModCre , A.DFECPROCES ,
		TEA	= CAST( ROUND((POWER((( CRE.nTasintCom / 100 ) + 1 ), 12)-1) * 100 , 6) AS NUMERIC(14,4))		
INTO #curDatos01		-- DROP TABLE #curDatos01
FROM KPYHSALCARTOT A
	INNER JOIN GENMCRECLI B
		ON A.CCODCTACRE = B.CCODCTACRE
	INNER JOIN [KPYMCRECONVEN] CRE
		ON CRE.cCodCtaCre = A.ccodctacre
	LEFT JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre 
			AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro 
			AND STC.lEstado = '1'			
WHERE	A.DFECPROCES = '2015-01-31'
		AND A.CESTCRECON IN ('F','H')	

DELETE FROM #curDatos01

-- DROP TABLE #curDatos01

-- SELECT * FROM #curDatos01

----------------------------------------------------------------------------------------------

SELECT	SaldoCapitalSoles =  SUM(
							 CASE A.ccodtipmon 
								WHEN '1' THEN A.nmonsalcap
								WHEN '2' THEN A.nmonsalcap * A.nTipCamFij
							 END),		
		A.DFECPROCES 			
INTO #curSalCie		-- DROP TABLE #curSalCie
FROM KPYHSALCARTOT A
	INNER JOIN GENMCRECLI B
		ON A.CCODCTACRE = B.CCODCTACRE		
WHERE	A.DFECPROCES = '2015-01-31'
		AND A.CESTCRECON IN ('F','H')	
GROUP BY A.DFECPROCES 			
		
DELETE FROM #curSalCie
-- SELECT * FROM #curSalCie

-------------------------------------------------------------------------------------------------

CREATE NONCLUSTERED INDEX #curDatos01_CodigoCredito_IXN ON #curDatos01 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curDatos01_DFECPROCES_IXN ON #curDatos01 (DFECPROCES)
CREATE NONCLUSTERED INDEX #curSalCie_DFECPROCES_IXN ON #curSalCie (DFECPROCES)

-------------------------------------------------------------------------------------------------
--CURSOR

DECLARE @FechaCierre DATETIME 
				
DECLARE cDataCierre CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cDataCierre
FETCH cDataCierre INTO @FechaCierre
WHILE (@@FETCH_STATUS=0)
BEGIN							
			
	INSERT INTO #curDatos01
	SELECT	  
		CodigoCliente = B.cCodCliente,	CodigoCredito = A.ccodctacre, CRE.cCodSolCre,	
		SaldoCapital  = A.nmonsalcap, TipoCambio = A.nTipCamFij,		
		SaldoCapitalSoles =  CASE A.ccodtipmon 
								WHEN '1' THEN A.nmonsalcap
								WHEN '2' THEN A.nmonsalcap * A.nTipCamFij
							END,
		MontoDesemb = CRE.nMonCapDes,
		Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				END,
		MontoDesembSoles = 
				CASE cre.cCodTipMon
					WHEN '1' THEN CRE.nMonCapDes
					WHEN '2' THEN CRE.nMonCapDes * A.nTipCamFij
				END,						
		TipoCredito = STC.cDesTipCre, SubProductoCrediticio = STC.cDesSubcRE, TEM = CRE.nTasintCom ,
		A.cEstCreCon	, A.cCodTipCre	, A.cCodProduc	, A.cCodSubPro	, A.cCodModCre	, A.DFECPROCES, 	
		TEA	= CAST( ROUND((POWER((( CRE.nTasintCom / 100 ) + 1 ), 12)-1) * 100 , 6) AS NUMERIC(14,4))		
	FROM KPYHSALCARTOT A
		INNER JOIN GENMCRECLI B
			ON A.CCODCTACRE = B.CCODCTACRE
		INNER JOIN [KPYMCRECONVEN] CRE
			ON CRE.cCodCtaCre = A.ccodctacre
		LEFT JOIN [KPYTSUBTIPCRE] STC
			ON CRE.cCodTipCre = STC.cCodTipCre 
				AND CRE.cCodProduc = STC.cCodProduc 
				AND CRE.cCodSubPro = STC.cCodSubPro 
				AND STC.lEstado = '1'			
	WHERE	A.dFecProces = @FechaCierre
			AND A.CESTCRECON IN ('F','H')	

	INSERT INTO #curSalCie 		
	SELECT	SaldoCapitalSoles =  SUM(
							 CASE A.ccodtipmon 
								WHEN '1' THEN A.nmonsalcap
								WHEN '2' THEN A.nmonsalcap * A.nTipCamFij
							 END),		
		A.DFECPROCES 				
	FROM KPYHSALCARTOT A
		INNER JOIN GENMCRECLI B
			ON A.CCODCTACRE = B.CCODCTACRE		
	WHERE	A.DFECPROCES = @FechaCierre
			AND A.CESTCRECON IN ('F','H')	
	GROUP BY A.DFECPROCES 	

FETCH cDataCierre INTO @FechaCierre
END
CLOSE cDataCierre
DEALLOCATE cDataCierre

-------------------------------------------------------------------------------------------------

SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

SELECT * FROM #curDatos01
WHERE DFECPROCES = '2016-11-30 00:00:00.000'

SELECT 	SaldoCapitalSoles = SUM(SaldoCapitalSoles) FROM #curDatos01
WHERE DFECPROCES = '2016-10-31 00:00:00.000'

SELECT *  FROM #curSalCie
SELECT * FROM #curDatos01
-- (5,636,677 row(s) affected)

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot NUMERIC(14,4) , @dFecCie DATETIME

SET @lnSalCapTot = (
SELECT	SaldoCapitalSoles
FROM #curSalCie
WHERE DFECPROCES = '2015-01-31 00:00:00.000')

SELECT  TOP 1  
		CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb, 
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, TEA,
		TAP = ((SaldoCapitalSoles) / (@lnSalCapTot)) * CAST(ROUND (TEA ,6) AS NUMERIC(14,4))				
INTO #curDatos02
FROM #curDatos01 
WHERE DFECPROCES = '2015-01-31 00:00:00.000'

/*
SELECT	TAP = SUM(TAP)
FROM #curDatos02
*/

DELETE FROM #curDatos02
-- SELECT * FROM #curDatos02

-- DROP TABLE #curDatos02

CREATE NONCLUSTERED INDEX #curDatos02_DFECPROCES_IXN ON #curDatos02 (DFECPROCES)
CREATE NONCLUSTERED INDEX #curDatos02_CodigoCredito_IXN ON #curDatos02 (CodigoCredito)

-------------------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot1 NUMERIC(14,4) , @dFecCie1 DATETIME
				
DECLARE cDataCierre CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cDataCierre
FETCH cDataCierre INTO @dFecCie1
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot1 = (
	SELECT	SaldoCapitalSoles
	FROM #curSalCie
	WHERE DFECPROCES = @dFecCie1)

	INSERT INTO #curDatos02
	SELECT    
			CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb, 
			Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
			cCodSubPro, cCodModCre, DFECPROCES, TEA,
			TAP = ((SaldoCapitalSoles) / (@lnSalCapTot1)) * CAST(ROUND (TEA ,6) AS NUMERIC(14,4))					
	FROM #curDatos01 
	WHERE DFECPROCES = @dFecCie1

FETCH cDataCierre INTO @dFecCie1
END
CLOSE cDataCierre
DEALLOCATE cDataCierre

-------------------------------------------------------------------------------------------------

SELECT * FROM #curDatos02

SELECT	DFECPROCES, TAP = SUM(TAP)
FROM #curDatos02
GROUP BY DFECPROCES
ORDER BY DFECPROCES
--WHERE DFECPROCES = '2015-01-31 00:00:00.000'

-------------------------------------------------------------------------------------------------

SELECT  * FROM #curDatos02 A
-- (5,636,677 row(s) affected)


SELECT	A.* ,
		AprobacionTasaEspecial = CONVERT(VARCHAR(12), T.dFecUsuApr,103), TasaEspecial = T.nTasIntApr, 
		CodTasaEspecial = T.cTipTasCom, DetalleTasaEspecial = B1.cDesCorta ,
		TEAesp =  CAST( ROUND((POWER((( T.nTasIntApr / 100 ) + 1 ), 12)-1) * 100 , 6) AS NUMERIC(14,4)) 	
INTO #curDatos03		-- DROP TABLE #curDatos03
FROM #curDatos02 A
	INNER JOIN KPYMSolicitud S
		ON S.cCodSolCre = A.cCodSolCre	
	LEFT JOIN KPYDSolTasEsp T
		ON T.cCodSolCre = A.cCodSolCre
	LEFT JOIN KPYTTipTasInt B1
		ON B1.cCodTipTas = T.cTipTasCom AND B1.lConEstado = 1	
WHERE T.cEstSolTas = 'B'	
		--AND A.DFECPROCES = '2015-01-31 00:00:00.000'	
-- (244,201 row(s) affected)


CREATE NONCLUSTERED INDEX #curDatos03_CodigoCredito_IXN ON #curDatos03 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curDatos03_TasaEspecial_IXN ON #curDatos03 (TasaEspecial)
CREATE NONCLUSTERED INDEX #curDatos03_DFECPROCES_IXN ON #curDatos03 (DFECPROCES)

-------------------------------------------------------------------------------------------------

SELECT *  FROM #curDatos03
-- (244,201 row(s) affected)

---------------------------------------------------------
-- NUEVOS SALDOS 

SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSal
FROM #curDatos03
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
GROUP BY DFECPROCES

-- SELECT * FROM #curNewSal
DELETE FROM #curNewSal

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCie00 DATETIME
				
DECLARE cNewSaldos CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldos
FETCH cNewSaldos INTO @dFecCie00
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSal
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos03
	WHERE DFECPROCES = @dFecCie00
	GROUP BY DFECPROCES

FETCH cNewSaldos INTO @dFecCie00
END
CLOSE cNewSaldos
DEALLOCATE cNewSaldos

-------------------------------------------------------------------------------------------------

SELECT * FROM #curNewSal
ORDER BY DFECPROCES

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot2 NUMERIC(14,4) , @dFecCie2 DATETIME

SET @lnSalCapTot2 = (
SELECT	SaldoCapitalSoles
FROM #curNewSal
WHERE DFECPROCES = '2015-01-31 00:00:00.000')

SELECT  TOP 1  
		CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, TEA, TAP, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial,
		DetalleTasaEspecial, TEAesp,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot2)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))				
INTO #curDatos04		-- DROP TABLE #curDatos04
FROM #curDatos03 
WHERE DFECPROCES = '2015-01-31 00:00:00.000'

/*
SELECT	TAP = SUM(TAP)
FROM #curDatos02
*/

DELETE FROM #curDatos04
-- SELECT * FROM #curDatos04

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot3 NUMERIC(14,4) , @dFecCie3 DATETIME
				
DECLARE cDataCierre99 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cDataCierre99
FETCH cDataCierre99 INTO @dFecCie3
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot3 = (
	SELECT	SaldoCapitalSoles
	FROM #curNewSal
	WHERE DFECPROCES = @dFecCie3)

	INSERT INTO #curDatos04
	SELECT    
		CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, TEA, TAP, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial,
		DetalleTasaEspecial, TEAesp,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot3)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))				
	FROM #curDatos03 
	WHERE DFECPROCES = @dFecCie3

FETCH cDataCierre99 INTO @dFecCie3
END
CLOSE cDataCierre99
DEALLOCATE cDataCierre99

-------------------------------------------------------------------------------------------------

SELECT	* FROM #curDatos04 
-- (244,201 row(s) affected)

SELECT	* FROM #curDatos04 

SELECT	* FROM #curDatos04
WHERE DFECPROCES  = '2015-01-31 00:00:00.000'

SELECT	* FROM #curDatos04 
WHERE DFECPROCES  = '2015-02-28 00:00:00.000'

SELECT	CodTasaEspecial, DetalleTasaEspecial
FROM #curDatos04
GROUP BY CodTasaEspecial, DetalleTasaEspecial

SELECT * FROM #curDatos04
-- (244,201 row(s) affected)

-----------------------------------------------------------------------------------------
-- POR CADA CIERRE

SELECT  
		DFECPROCES, TAPesp = SUM(TAPesp)
FROM #curDatos04
GROUP BY DFECPROCES
ORDER BY DFECPROCES

-----------------------------------------------------------------------------------------
SELECT  A.* ,		
		CRE.cCodOficin, Oficina = O.cDesOficin , ZON.nCodZona, Zona = ZON.cAbrZona
INTO #curDatos05		-- DROP TABLE #curDatos05
FROM #curDatos04 A
	INNER JOIN [KPYMCRECONVEN] CRE
		ON CRE.cCodCtaCre = A.CodigoCredito
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	

-- (244,201 row(s) affected)

-- SELECT * FROM #curDatos05
-- DROP TABLE #curDatos05

-------------------------------------------------------------------------------------------------

SELECT  nCodZona, Zona
FROM #curDatos05 
GROUP BY nCodZona, Zona

/*
nCodZona	Zona
1			LIMA SUR
2			CENTRO
3			CENTRO ORIENTE
4			LIMA NORTE
5			SELVA CENTRAL
6			CENTRO SUR
7			SUR
*/


SELECT  CodTasaEspecial, DetalleTasaEspecial
FROM #curDatos05 
GROUP BY CodTasaEspecial, DetalleTasaEspecial

/*

CodTasaEspecial		DetalleTasaEspecial
ES					GER.OPE./FINAN.
TA					DE ADMINISTRAC.
TG					DE GERENCIA
TJ					DE JEFATURA

*/

SELECT TOP 5 * FROM #curDatos05 

-- NUEVO SALDO ZONAS 1

SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon1
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 1	
GROUP BY DFECPROCES

-- SELECT * FROM #curNewSalZon1
DELETE FROM #curNewSalZon1

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon1 DATETIME
				
DECLARE cNewSaldosZon1 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon1
FETCH cNewSaldosZon1 INTO @dFecCieZon1
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon1
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon1 AND nCodZona = 1	
	GROUP BY DFECPROCES

FETCH cNewSaldosZon1 INTO @dFecCieZon1
END
CLOSE cNewSaldosZon1
DEALLOCATE cNewSaldosZon1

-------------------------------------------------------------------------------------------------

SELECT * FROM #curNewSalZon1
---------------------------------------------------------------------------

-- ZONA LIMA SUR - 1

DECLARE @lnSalCapTot4 NUMERIC(14,4) , @dFecCie4 DATETIME

SET @lnSalCapTot4 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon1 
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)


SELECT  DFECPROCES, nCodZona, Zona ,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot4)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatos06			-- DROP TABLE #curDatos06
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 1
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

DELETE FROM #curDatos06
-- SELECT * FROM #curDatos06
 
/*

	SELECT * FROM #curDatos06
	SELECT	DFECPROCES, nCodZona, Zona, TAPesp = SUM(TAPesp) 
	FROM #curDatos06
	GROUP BY DFECPROCES, nCodZona, Zona
*/

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot5 NUMERIC(14,4) , @dFecCie5 DATETIME
				
DECLARE cDataCierre98 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cDataCierre98
FETCH cDataCierre98 INTO @dFecCie5
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot5 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon1 
	WHERE DFECPROCES = @dFecCie5)

	INSERT INTO #curDatos06
	SELECT  DFECPROCES, nCodZona, Zona ,
			TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot5)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie5 AND nCodZona = 1
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

FETCH cDataCierre98 INTO @dFecCie5
END
CLOSE cDataCierre98
DEALLOCATE cDataCierre98

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatos06

SELECT	DFECPROCES, nCodZona, Zona, TAPesp = SUM(TAPesp) 
FROM #curDatos06
GROUP BY DFECPROCES, nCodZona, Zona
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 1 - 

SELECT  * FROM #curDatos05
WHERE nCodZona = 1
--DFECPROCES = @dFecCie5
ORDER BY DFECPROCES

-------------------------------------------------------------------------------------------------

-- NUEVO SALDO ZONAS 2

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon2
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 2
GROUP BY DFECPROCES

-- SELECT * FROM #curNewSalZon2
DELETE FROM #curNewSalZon2

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon2 DATETIME
				
DECLARE cNewSaldosZon2 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon2
FETCH cNewSaldosZon2 INTO @dFecCieZon2
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon2
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon2 AND nCodZona = 2
	GROUP BY DFECPROCES

FETCH cNewSaldosZon2 INTO @dFecCieZon2
END
CLOSE cNewSaldosZon2
DEALLOCATE cNewSaldosZon2

-------------------------------------------------------------------------------------------------

SELECT * FROM #curNewSalZon2
---------------------------------------------------------------------------

-- ZONA LIMA SUR - 1

DECLARE @lnSalCapTot6 NUMERIC(14,4) , @dFecCie6 DATETIME

SET @lnSalCapTot6 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon2 
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)


SELECT  DFECPROCES, nCodZona, Zona ,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot6)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatos07			-- DROP TABLE #curDatos07
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 2
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

DELETE FROM #curDatos07
-- SELECT * FROM #curDatos07
 
/*

	SELECT * FROM #curDatos06
	SELECT	DFECPROCES, nCodZona, Zona, TAPesp = SUM(TAPesp) 
	FROM #curDatos06
	GROUP BY DFECPROCES, nCodZona, Zona
*/

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot7 NUMERIC(14,4) , @dFecCie7 DATETIME
				
DECLARE cZona2 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona2
FETCH cZona2 INTO @dFecCie7
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot7 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon2
	WHERE DFECPROCES = @dFecCie7)

	INSERT INTO #curDatos07
	SELECT  DFECPROCES, nCodZona, Zona ,
			TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot7)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie7 AND nCodZona = 2
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

FETCH cZona2 INTO @dFecCie7
END
CLOSE cZona2
DEALLOCATE cZona2

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatos07

SELECT	DFECPROCES, nCodZona, Zona, TAPesp = SUM(TAPesp) 
FROM #curDatos07
GROUP BY DFECPROCES, nCodZona, Zona
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 2

SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, TEA, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 2
ORDER BY DFECPROCES

-------------------------------------------------------------------------------------------------

-- INICIO NUEVO SALDO ZONAS 3

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon3
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 3
GROUP BY DFECPROCES

-- SELECT * FROM #curNewSalZon3
DELETE FROM #curNewSalZon3

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon3 DATETIME
				
DECLARE cNewSaldosZon3 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon3
FETCH cNewSaldosZon3 INTO @dFecCieZon3
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon3
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon3 AND nCodZona = 3
	GROUP BY DFECPROCES

FETCH cNewSaldosZon3 INTO @dFecCieZon3
END
CLOSE cNewSaldosZon3
DEALLOCATE cNewSaldosZon3

-------------------------------------------------------------------------------------------------

SELECT * FROM #curNewSalZon3
---------------------------------------------------------------------------

-- ZONA 3

DECLARE @lnSalCapTot8 NUMERIC(14,4) , @dFecCie8 DATETIME

SET @lnSalCapTot8 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon3 
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona ,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot8)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatos08			-- DROP TABLE #curDatos08
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 3
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

DELETE FROM #curDatos08
-- SELECT * FROM #curDatos08

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot9 NUMERIC(14,4) , @dFecCie9 DATETIME
				
DECLARE cZona3 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona3
FETCH cZona3 INTO @dFecCie9
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot9 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon3
	WHERE DFECPROCES = @dFecCie9)

	INSERT INTO #curDatos08
	SELECT  DFECPROCES, nCodZona, Zona ,
			TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot9)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie9 AND nCodZona = 3
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

FETCH cZona3 INTO @dFecCie9
END
CLOSE cZona3
DEALLOCATE cZona3

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatos08

SELECT	DFECPROCES, nCodZona, Zona, TAPesp = SUM(TAPesp) 
FROM #curDatos08
GROUP BY DFECPROCES, nCodZona, Zona
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 3

SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, TEA, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 3
ORDER BY DFECPROCES

-------------------------------------------------------------------------------------------------

-- INICIO NUEVO SALDO ZONAS 4

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon4
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 4
GROUP BY DFECPROCES

-- SELECT * FROM #curNewSalZon4
DELETE FROM #curNewSalZon4

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon4 DATETIME
				
DECLARE cNewSaldosZon4 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon4
FETCH cNewSaldosZon4 INTO @dFecCieZon4
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon4
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon4 AND nCodZona = 4
	GROUP BY DFECPROCES

FETCH cNewSaldosZon4 INTO @dFecCieZon4
END
CLOSE cNewSaldosZon4
DEALLOCATE cNewSaldosZon4

-------------------------------------------------------------------------------------------------

SELECT * FROM #curNewSalZon4
---------------------------------------------------------------------------

-- ZONA 4

DECLARE @lnSalCapTot10 NUMERIC(14,4) , @dFecCie10 DATETIME

SET @lnSalCapTot10 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon4 
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona ,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot10)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatos09			-- DROP TABLE #curDatos09
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 4
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

DELETE FROM #curDatos09
-- SELECT * FROM #curDatos09

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot11 NUMERIC(14,4) , @dFecCie11 DATETIME
				
DECLARE cZona4 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona4
FETCH cZona4 INTO @dFecCie11
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot11 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon4
	WHERE DFECPROCES = @dFecCie11)

	INSERT INTO #curDatos09
	SELECT  DFECPROCES, nCodZona, Zona ,
			TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot11)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie11 AND nCodZona = 4
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

FETCH cZona4 INTO @dFecCie11
END
CLOSE cZona4
DEALLOCATE cZona4

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatos09

SELECT	DFECPROCES, nCodZona, Zona, TAPesp = SUM(TAPesp) 
FROM #curDatos09
GROUP BY DFECPROCES, nCodZona, Zona
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 4

SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, TEA, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 4
ORDER BY DFECPROCES

-------------------------------------------------------------------------------------------------

-- INICIO NUEVO SALDO ZONAS 5

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon5
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 5
GROUP BY DFECPROCES

-- SELECT * FROM #curNewSalZon5
DELETE FROM #curNewSalZon5

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon5 DATETIME
				
DECLARE cNewSaldosZon5 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon5
FETCH cNewSaldosZon5 INTO @dFecCieZon5
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon5
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon5 AND nCodZona = 5
	GROUP BY DFECPROCES

FETCH cNewSaldosZon5 INTO @dFecCieZon5
END
CLOSE cNewSaldosZon5
DEALLOCATE cNewSaldosZon5

-------------------------------------------------------------------------------------------------

SELECT * FROM #curNewSalZon5
---------------------------------------------------------------------------

-- ZONA 5

DECLARE @lnSalCapTot12 NUMERIC(14,4) , @dFecCie12 DATETIME

SET @lnSalCapTot12 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon5 
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona ,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot12)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatos10			-- DROP TABLE #curDatos10
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 5
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

DELETE FROM #curDatos10
-- SELECT * FROM #curDatos10

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot13 NUMERIC(14,4) , @dFecCie13 DATETIME
				
DECLARE cZona55 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona55
FETCH cZona55 INTO @dFecCie13
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot13 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon5
	WHERE DFECPROCES = @dFecCie13)

	INSERT INTO #curDatos10
	SELECT  DFECPROCES, nCodZona, Zona ,
			TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot13)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie13 AND nCodZona = 5
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

FETCH cZona55 INTO @dFecCie13
END
CLOSE cZona55
DEALLOCATE cZona55

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatos10

SELECT	DFECPROCES, nCodZona, Zona, TAPesp = SUM(TAPesp) 
FROM #curDatos10
GROUP BY DFECPROCES, nCodZona, Zona
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 5

SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 5
ORDER BY DFECPROCES

-------------------------------------------------------------------------------------------------

-- INICIO NUEVO SALDO ZONAS 6

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon6
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 6
GROUP BY DFECPROCES

-- SELECT * FROM #curNewSalZon6
DELETE FROM #curNewSalZon6

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon6 DATETIME
				
DECLARE cNewSaldosZon6 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon6
FETCH cNewSaldosZon6 INTO @dFecCieZon6
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon6
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon6 AND nCodZona = 6
	GROUP BY DFECPROCES

FETCH cNewSaldosZon6 INTO @dFecCieZon6
END
CLOSE cNewSaldosZon6
DEALLOCATE cNewSaldosZon6

-------------------------------------------------------------------------------------------------

SELECT * FROM #curNewSalZon6

---------------------------------------------------------------------------

-- ZONA 6

DECLARE @lnSalCapTot14 NUMERIC(14,4) , @dFecCie14 DATETIME

SET @lnSalCapTot14 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon6 
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona ,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot14)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatos11			-- DROP TABLE #curDatos10
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 6
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

DELETE FROM #curDatos11
-- SELECT * FROM #curDatos11

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot15 NUMERIC(14,4) , @dFecCie15 DATETIME
				
DECLARE cZona66 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona66
FETCH cZona66 INTO @dFecCie15
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot15 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon6
	WHERE DFECPROCES = @dFecCie15)

	INSERT INTO #curDatos11
	SELECT  DFECPROCES, nCodZona, Zona ,
			TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot15)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie15 AND nCodZona = 6
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

FETCH cZona66 INTO @dFecCie15
END
CLOSE cZona66
DEALLOCATE cZona66

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatos11

SELECT	DFECPROCES, nCodZona, Zona, TAPesp = SUM(TAPesp) 
FROM #curDatos11
GROUP BY DFECPROCES, nCodZona, Zona
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 6

SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 6
ORDER BY DFECPROCES

-------------------------------------------------------------------------------------------------


-- INICIO NUEVO SALDO ZONAS 7

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon7
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 7
GROUP BY DFECPROCES

-- SELECT * FROM #curNewSalZon7
DELETE FROM #curNewSalZon7

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon7 DATETIME
				
DECLARE cNewSaldosZon7 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon7
FETCH cNewSaldosZon7 INTO @dFecCieZon7
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon7
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon7 AND nCodZona = 7
	GROUP BY DFECPROCES

FETCH cNewSaldosZon7 INTO @dFecCieZon7
END
CLOSE cNewSaldosZon7
DEALLOCATE cNewSaldosZon7

-------------------------------------------------------------------------------------------------

SELECT * FROM #curNewSalZon7

---------------------------------------------------------------------------

-- ZONA 7

DECLARE @lnSalCapTot16 NUMERIC(14,4) , @dFecCie16 DATETIME

SET @lnSalCapTot16 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon6 
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona ,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot16)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatos12			-- DROP TABLE #curDatos12
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 7
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

DELETE FROM #curDatos12
-- SELECT * FROM #curDatos12

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot17 NUMERIC(14,4) , @dFecCie17 DATETIME
				
DECLARE cZona77 CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona77
FETCH cZona77 INTO @dFecCie17
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot17 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon7
	WHERE DFECPROCES = @dFecCie17)

	INSERT INTO #curDatos12
	SELECT  DFECPROCES, nCodZona, Zona ,
			TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot17)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie17 AND nCodZona = 7
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona 

FETCH cZona77 INTO @dFecCie17
END
CLOSE cZona77
DEALLOCATE cZona77

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatos12

SELECT	DFECPROCES, nCodZona, Zona, TAPesp = SUM(TAPesp) 
FROM #curDatos12
GROUP BY DFECPROCES, nCodZona, Zona
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 7

SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 7
ORDER BY DFECPROCES

-------------------------------------------------------------------------------------------------
-------- POR ZONA Y NIVEL APROBACION ------------------------------------------------------------
-------------------------------------------------------------------------------------------------


SELECT  nCodZona, Zona
FROM #curDatos05 
GROUP BY nCodZona, Zona

/*
nCodZona	Zona
1			LIMA SUR
2			CENTRO
3			CENTRO ORIENTE
4			LIMA NORTE
5			SELVA CENTRAL
6			CENTRO SUR
7			SUR
*/


SELECT  CodTasaEspecial, DetalleTasaEspecial
FROM #curDatos05 
GROUP BY CodTasaEspecial, DetalleTasaEspecial

/*

CodTasaEspecial		DetalleTasaEspecial
ES					GER.OPE./FINAN.
TA					DE ADMINISTRAC.
TG					DE GERENCIA
TJ					DE JEFATURA

*/

SELECT TOP 5 * FROM #curDatos05 

-------------------------------------------------------------------------------------------------

-- INICIO NUEVO SALDO ZONAS 1 - GER.OPE./FINAN.

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon1ES
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 1 AND CodTasaEspecial = 'ES'
GROUP BY DFECPROCES

-- 
-- SELECT * FROM #curNewSalZon1ES
DELETE FROM #curNewSalZon1ES

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon1ES DATETIME
				
DECLARE cNewSaldosZon1ES CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon1ES
FETCH cNewSaldosZon1ES INTO @dFecCieZon1ES
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon1ES
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon1ES AND nCodZona = 1 AND CodTasaEspecial = 'ES'
	GROUP BY DFECPROCES

FETCH cNewSaldosZon1ES INTO @dFecCieZon1ES
END
CLOSE cNewSaldosZon1ES
DEALLOCATE cNewSaldosZon1ES

-------------------------------------------------------------------------------------------------
SELECT * FROM #curNewSalZon1ES
---------------------------------------------------------------------------

-- ZONA 1ES

DECLARE @lnSalCapTot18 NUMERIC(14,4) , @dFecCie18 DATETIME

SET @lnSalCapTot18 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon1ES 
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot18)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatosZona1ES			-- DROP TABLE #curDatosZona1ES
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 1 AND CodTasaEspecial = 'ES'
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

DELETE FROM #curDatosZona1ES
-- SELECT * FROM #curDatosZona1ES
-- SELECT SUM(TAPesp) FROM #curDatosZona1ES
-- 13.641204
-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot19 NUMERIC(14,4) , @dFecCie19 DATETIME
				
DECLARE cZona1ES CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona1ES
FETCH cZona1ES INTO @dFecCie19
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot19 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon1ES
	WHERE DFECPROCES = @dFecCie19)

	INSERT INTO #curDatosZona1ES
	SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot19)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie19 AND nCodZona = 1 AND CodTasaEspecial = 'ES'
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

FETCH cZona1ES INTO @dFecCie19
END
CLOSE cZona1ES
DEALLOCATE cZona1ES

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatosZona1ES

SELECT	DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial , TAPesp = SUM(TAPesp) 
FROM #curDatosZona1ES
GROUP BY DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 1ES
/*
SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 7
ORDER BY DFECPROCES
*/
-------------------------------------------------------------------------------------------------
/*

CodTasaEspecial		DetalleTasaEspecial
ES					GER.OPE./FINAN.
TA					DE ADMINISTRAC.
TG					DE GERENCIA
TJ					DE JEFATURA

*/

-- INICIO NUEVO SALDO ZONAS 1 - DE ADMINISTRAC.

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon1TA
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 1 AND CodTasaEspecial = 'TA'
GROUP BY DFECPROCES

-- 
-- SELECT * FROM #curNewSalZon1TA
DELETE FROM #curNewSalZon1TA

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon1TA DATETIME
				
DECLARE cNewSaldosZon1TA CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon1TA
FETCH cNewSaldosZon1TA INTO @dFecCieZon1TA
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon1TA
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon1TA AND nCodZona = 1 AND CodTasaEspecial = 'TA'
	GROUP BY DFECPROCES

FETCH cNewSaldosZon1TA INTO @dFecCieZon1TA
END
CLOSE cNewSaldosZon1TA
DEALLOCATE cNewSaldosZon1TA

-------------------------------------------------------------------------------------------------
SELECT * FROM #curNewSalZon1TA
---------------------------------------------------------------------------

-- ZONA 1TA

DECLARE @lnSalCapTot20 NUMERIC(14,4) 

SET @lnSalCapTot20 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon1TA
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot20)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatosZona1TA			-- DROP TABLE #curDatosZona1TA
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 1 AND CodTasaEspecial = 'TA'
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

DELETE FROM #curDatosZona1TA
-- SELECT * FROM #curDatosZona1TA
-- SELECT SUM(TAPesp) FROM #curDatosZona1TA

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot21 NUMERIC(14,4) , @dFecCie21 DATETIME
				
DECLARE cZona1TA CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona1TA
FETCH cZona1TA INTO @dFecCie21
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot21 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon1TA
	WHERE DFECPROCES = @dFecCie21)

	INSERT INTO #curDatosZona1TA
	SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot21)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie21 AND nCodZona = 1 AND CodTasaEspecial = 'TA'
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

FETCH cZona1TA INTO @dFecCie21
END
CLOSE cZona1TA
DEALLOCATE cZona1TA

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatosZona1TA

SELECT	DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial , TAPesp = SUM(TAPesp) 
FROM #curDatosZona1TA
GROUP BY DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 1TA
/*
SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 7
ORDER BY DFECPROCES
*/
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
/*

CodTasaEspecial		DetalleTasaEspecial
ES					GER.OPE./FINAN.
TA					DE ADMINISTRAC.
TG					DE GERENCIA
TJ					DE JEFATURA

*/

-- INICIO NUEVO SALDO ZONAS 1 - TG DE GERENCIA

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon1TG
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 1 AND CodTasaEspecial = 'TG'
GROUP BY DFECPROCES

-- 
-- SELECT * FROM #curNewSalZon1TG
DELETE FROM #curNewSalZon1TG

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon1TG DATETIME
				
DECLARE cNewSaldosZon1TG CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon1TG
FETCH cNewSaldosZon1TG INTO @dFecCieZon1TG
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon1TG
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon1TG AND nCodZona = 1 AND CodTasaEspecial = 'TG'
	GROUP BY DFECPROCES

FETCH cNewSaldosZon1TG INTO @dFecCieZon1TG
END
CLOSE cNewSaldosZon1TG
DEALLOCATE cNewSaldosZon1TG

-------------------------------------------------------------------------------------------------
SELECT * FROM #curNewSalZon1TG
---------------------------------------------------------------------------

-- ZONA 1TG

DECLARE @lnSalCapTot22 NUMERIC(14,4) 

SET @lnSalCapTot22 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon1TG
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot22)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatosZona1TG			-- DROP TABLE #curDatosZona1TG
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 1 AND CodTasaEspecial = 'TG'
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

DELETE FROM #curDatosZona1TG
-- SELECT * FROM #curDatosZona1TG
-- SELECT SUM(TAPesp) FROM #curDatosZona1TG

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot23 NUMERIC(14,4) , @dFecCie23 DATETIME
				
DECLARE cZona1TG CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona1TG
FETCH cZona1TG INTO @dFecCie23
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot23 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon1TG
	WHERE DFECPROCES = @dFecCie23)

	INSERT INTO #curDatosZona1TG
	SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot23)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie23 AND nCodZona = 1 AND CodTasaEspecial = 'TG'
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

FETCH cZona1TG INTO @dFecCie23
END
CLOSE cZona1TG
DEALLOCATE cZona1TG

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatosZona1TG

SELECT	DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial , TAPesp = SUM(TAPesp) 
FROM #curDatosZona1TG
GROUP BY DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 1TG
/*
SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 7
ORDER BY DFECPROCES
*/
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
/*

CodTasaEspecial		DetalleTasaEspecial
ES					GER.OPE./FINAN.
TA					DE ADMINISTRAC.
TG					DE GERENCIA
TJ					DE JEFATURA

*/

-- INICIO NUEVO SALDO ZONAS 1 - TJ DE JEFATURA

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon1TJ
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 1 AND CodTasaEspecial = 'TJ'
GROUP BY DFECPROCES

-- 
-- SELECT * FROM #curNewSalZon1TJ
DELETE FROM #curNewSalZon1TJ

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon1TJ DATETIME
				
DECLARE cNewSaldosZon1TJ CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon1TJ
FETCH cNewSaldosZon1TJ INTO @dFecCieZon1TJ
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon1TJ
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon1TJ AND nCodZona = 1 AND CodTasaEspecial = 'TJ'
	GROUP BY DFECPROCES

FETCH cNewSaldosZon1TJ INTO @dFecCieZon1TJ
END
CLOSE cNewSaldosZon1TJ
DEALLOCATE cNewSaldosZon1TJ

-------------------------------------------------------------------------------------------------
SELECT * FROM #curNewSalZon1TJ
---------------------------------------------------------------------------

-- ZONA 1TJ

DECLARE @lnSalCapTot24 NUMERIC(14,4) 

SET @lnSalCapTot24 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon1TJ
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot24)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatosZona1TJ			-- DROP TABLE #curDatosZona1TJ
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 1 AND CodTasaEspecial = 'TJ'
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

DELETE FROM #curDatosZona1TJ
-- SELECT * FROM #curDatosZona1TJ
-- SELECT SUM(TAPesp) FROM #curDatosZona1TJ

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot25 NUMERIC(14,4) , @dFecCie25 DATETIME
				
DECLARE cZona1TJ CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona1TJ
FETCH cZona1TJ INTO @dFecCie25
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot25 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon1TJ
	WHERE DFECPROCES = @dFecCie25)

	INSERT INTO #curDatosZona1TJ
	SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot25)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie25 AND nCodZona = 1 AND CodTasaEspecial = 'TJ'
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

FETCH cZona1TJ INTO @dFecCie25
END
CLOSE cZona1TJ
DEALLOCATE cZona1TJ

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatosZona1TJ

SELECT	DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial , TAPesp = SUM(TAPesp) 
FROM #curDatosZona1TJ
GROUP BY DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 1TG
/*
SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 7
ORDER BY DFECPROCES
*/
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
/*

CodTasaEspecial		DetalleTasaEspecial
ES					GER.OPE./FINAN.
TA					DE ADMINISTRAC.
TG					DE GERENCIA
TJ					DE JEFATURA

*/

-- INICIO NUEVO SALDO ZONAS 2 - ES GER.OPE./FINAN.

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon2ES
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 2 AND CodTasaEspecial = 'ES'
GROUP BY DFECPROCES

-- 
-- SELECT * FROM #curNewSalZon2ES
DELETE FROM #curNewSalZon2ES

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon2ES DATETIME
				
DECLARE cNewSaldosZon2ES CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon2ES
FETCH cNewSaldosZon2ES INTO @dFecCieZon2ES
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon2ES
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon2ES AND nCodZona = 2 AND CodTasaEspecial = 'ES'
	GROUP BY DFECPROCES

FETCH cNewSaldosZon2ES INTO @dFecCieZon2ES
END
CLOSE cNewSaldosZon2ES
DEALLOCATE cNewSaldosZon2ES

-------------------------------------------------------------------------------------------------
SELECT * FROM #curNewSalZon2ES
---------------------------------------------------------------------------

-- ZONA 2ES

DECLARE @lnSalCapTot26 NUMERIC(14,4) 

SET @lnSalCapTot26 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon2ES
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot26)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatosZona2ES			-- DROP TABLE #curDatosZona2ES
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 2 AND CodTasaEspecial = 'ES'
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

DELETE FROM #curDatosZona2ES
-- SELECT * FROM #curDatosZona2ES
-- SELECT SUM(TAPesp) FROM #curDatosZona2ES

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot27 NUMERIC(14,4) , @dFecCie27 DATETIME
				
DECLARE cZona2ES CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona2ES
FETCH cZona2ES INTO @dFecCie27
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot27 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon2ES
	WHERE DFECPROCES = @dFecCie27)

	INSERT INTO #curDatosZona2ES
	SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot27)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie27 AND nCodZona = 2 AND CodTasaEspecial = 'ES'
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

FETCH cZona2ES INTO @dFecCie27
END
CLOSE cZona2ES
DEALLOCATE cZona2ES

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatosZona2ES

SELECT	DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial , TAPesp = SUM(TAPesp) 
FROM #curDatosZona2ES
GROUP BY DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 2ES
/*
SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 7
ORDER BY DFECPROCES
*/
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
/*

CodTasaEspecial		DetalleTasaEspecial
ES					GER.OPE./FINAN.
TA					DE ADMINISTRAC.
TG					DE GERENCIA
TJ					DE JEFATURA

*/

-- INICIO NUEVO SALDO ZONAS 2 - TA DE ADMINISTRAC.

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon2TA
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 2 AND CodTasaEspecial = 'TA'
GROUP BY DFECPROCES

-- 
-- SELECT * FROM #curNewSalZon2TA
DELETE FROM #curNewSalZon2TA

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon2TA DATETIME
				
DECLARE cNewSaldosZon2TA CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon2TA
FETCH cNewSaldosZon2TA INTO @dFecCieZon2TA
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon2TA
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon2TA AND nCodZona = 2 AND CodTasaEspecial = 'TA'
	GROUP BY DFECPROCES

FETCH cNewSaldosZon2TA INTO @dFecCieZon2TA
END
CLOSE cNewSaldosZon2TA
DEALLOCATE cNewSaldosZon2TA

-------------------------------------------------------------------------------------------------
SELECT * FROM #curNewSalZon2TA
---------------------------------------------------------------------------

-- ZONA 2TA

DECLARE @lnSalCapTot28 NUMERIC(14,4) 

SET @lnSalCapTot28 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon2TA
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot28)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatosZona2TA			-- DROP TABLE #curDatosZona2TA
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 2 AND CodTasaEspecial = 'TA'
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

DELETE FROM #curDatosZona2TA
-- SELECT * FROM #curDatosZona2TA
-- SELECT SUM(TAPesp) FROM #curDatosZona2TA

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot29 NUMERIC(14,4) , @dFecCie29 DATETIME
				
DECLARE cZona2TA CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona2TA
FETCH cZona2TA INTO @dFecCie29
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot29 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon2TA
	WHERE DFECPROCES = @dFecCie29)

	INSERT INTO #curDatosZona2TA
	SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot29)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie29 AND nCodZona = 2 AND CodTasaEspecial = 'TA'
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

FETCH cZona2TA INTO @dFecCie29
END
CLOSE cZona2TA
DEALLOCATE cZona2TA

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatosZona2TA

SELECT	DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial , TAPesp = SUM(TAPesp) 
FROM #curDatosZona2TA
GROUP BY DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 2TA
/*
SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 7
ORDER BY DFECPROCES
*/
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
/*

CodTasaEspecial		DetalleTasaEspecial
ES					GER.OPE./FINAN.
TA					DE ADMINISTRAC.
TG					DE GERENCIA
TJ					DE JEFATURA

*/

-- INICIO NUEVO SALDO ZONAS 2 - TG DE GERENCIA

SELECT  DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
INTO #curNewSalZon2TG
FROM #curDatos05
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 2 AND CodTasaEspecial = 'TG'
GROUP BY DFECPROCES

-- 
-- SELECT * FROM #curNewSalZon2TG
DELETE FROM #curNewSalZon2TG

-------------------------------------------------------------------------------------------------------------

DECLARE @dFecCieZon2TG DATETIME
				
DECLARE cNewSaldosZon2TG CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cNewSaldosZon2TG
FETCH cNewSaldosZon2TG INTO @dFecCieZon2TG
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	INSERT INTO #curNewSalZon2TG
	SELECT  
		DFECPROCES, SaldoCapitalSoles = SUM(SaldoCapitalSoles)
	FROM #curDatos05
	WHERE DFECPROCES = @dFecCieZon2TG AND nCodZona = 2 AND CodTasaEspecial = 'TG'
	GROUP BY DFECPROCES

FETCH cNewSaldosZon2TG INTO @dFecCieZon2TG
END
CLOSE cNewSaldosZon2TG
DEALLOCATE cNewSaldosZon2TG

-------------------------------------------------------------------------------------------------
SELECT * FROM #curNewSalZon2TA
---------------------------------------------------------------------------

-- ZONA 2TA

DECLARE @lnSalCapTot28 NUMERIC(14,4) 

SET @lnSalCapTot28 = (
SELECT  SaldoCapitalSoles
FROM #curNewSalZon2TA
WHERE DFECPROCES = '2015-01-31 00:00:00.000'
)

SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot28)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
INTO #curDatosZona2TA			-- DROP TABLE #curDatosZona2TA
FROM #curDatos05 
WHERE DFECPROCES = '2015-01-31 00:00:00.000' AND nCodZona = 2 AND CodTasaEspecial = 'TA'
GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

DELETE FROM #curDatosZona2TA
-- SELECT * FROM #curDatosZona2TA
-- SELECT SUM(TAPesp) FROM #curDatosZona2TA

-------------------------------------------------------------------------------------------------

DECLARE @lnSalCapTot29 NUMERIC(14,4) , @dFecCie29 DATETIME
				
DECLARE cZona2TA CURSOR FOR

	SELECT FechaCierre FROM #curCierres01 ORDER BY FechaCierre

OPEN cZona2TA
FETCH cZona2TA INTO @dFecCie29
WHILE (@@FETCH_STATUS=0)
BEGIN							
		
	SET @lnSalCapTot29 = (
	SELECT  SaldoCapitalSoles
	FROM #curNewSalZon2TA
	WHERE DFECPROCES = @dFecCie29)

	INSERT INTO #curDatosZona2TA
	SELECT  DFECPROCES, nCodZona, Zona , CodTasaEspecial, DetalleTasaEspecial,
		TAPesp = ((SaldoCapitalSoles) / (@lnSalCapTot29)) * CAST(ROUND (TEAesp ,6) AS NUMERIC(14,4))			
	FROM #curDatos05 
	WHERE DFECPROCES = @dFecCie29 AND nCodZona = 2 AND CodTasaEspecial = 'TA'
	GROUP BY DFECPROCES, SaldoCapitalSoles, TEAesp, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 

FETCH cZona2TA INTO @dFecCie29
END
CLOSE cZona2TA
DEALLOCATE cZona2TA

-------------------------------------------------------------------------------------------------

SELECT	 * FROM #curDatosZona2TA

SELECT	DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial , TAPesp = SUM(TAPesp) 
FROM #curDatosZona2TA
GROUP BY DFECPROCES, nCodZona, Zona, CodTasaEspecial, DetalleTasaEspecial 
ORDER BY DFECPROCES


-------------------------------------------------------------------------------------------------
-- FIN DETALLES ZONA 2TA
/*
SELECT  CodigoCliente, CodigoCredito, cCodSolCre, SaldoCapital, TipoCambio, SaldoCapitalSoles, MontoDesemb,
		Moneda, MontoDesembSoles, TipoCredito, SubProductoCrediticio, TEM, cEstCreCon, cCodTipCre, cCodProduc,
		cCodSubPro, cCodModCre, DFECPROCES, AprobacionTasaEspecial, TasaEspecial, CodTasaEspecial, 
		DetalleTasaEspecial, TEAesp, cCodOficin, Oficina, nCodZona, Zona
FROM #curDatos05
WHERE nCodZona = 7
ORDER BY DFECPROCES
*/
-------------------------------------------------------------------------------------------------



-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------


DROP TABLE #curDatos01
DROP TABLE #curDatos02
DROP TABLE #curDatos03
DROP TABLE #curDatos04
DROP TABLE #curDatos05


