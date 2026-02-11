


DECLARE		@lnTipCambio NUMERIC(14,4)		
				
SET @lnTipCambio = 3.3260

SELECT A.cCodCtaCre, B.cCodLinCre,B.cCodCliente, A.cCodSolCre, 
	   nSaldoCapi = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),
		nSaldoVig = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.cCodRefina = 'N' THEN A.nMonSalNor * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					END),
		nSaldoVen = (CASE 
						WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ElSE 1
								END
						ELSE 0 
					END),
		nSaldoJud = (CASE 
						WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1
								END
						ELSE 0 
					END),
		nSaldoRef = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 AND A.cCodRefina = 'S' THEN A.nMonSalNor	* 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1
									END
						ELSE 0 
					 END),
		cCodModCre = 'KPY', A.cCodTipCre, A.cCodProduc, A.cCodSubPro, 
		Cadena = A.cCodTipCre + A.cCodProduc + A.cCodSubPro, A.cCodOficin			
INTO #curListCartGarant 
FROM	KPYMCREconven A WITH(NOLOCK)
	INNER JOIN GENMCreCli B WITH(NOLOCK)
		ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')		


CREATE NONCLUSTERED INDEX #curListCartGarant_cCodLinCre_IXN ON #curListCartGarant(cCodLinCre)

----------------------------------------------------------------------------------------------------------------------

/*
	
	DROP TABLE #curListCartGarant 
	DROP TABLE #curListGarant
	DROP TABLE #curListCred00
	DROP TABLE #curListCred01
	

*/

SELECT  B.cCodCtaCre, B.cCodCliente, B.cCodLinCre, B.cCodSolCre,B.nSaldoCapi, B.nSaldoVen, B.nSaldoJud,
		CodigoGarantia = A.CCODGARCLI, CodCliente = A.CCODCLIENTE, 
		TipoGarantia = A.CCODTIPGAR, B.cCodOficin , B.cCodTipCre	
INTO #curListGarant		
FROM KPYDGARLINCRE A WITH(NOLOCK)
	INNER JOIN #curListCartGarant B
		ON B.cCodLinCre =	A.cCodLinCre 
WHERE   A.cCodEstGar = 'A' 	AND B.nSaldoCapi > 0 AND B.cCodTipCre = '03'								

/*
SELECT  SaldoCapital = SUM(nSaldoCapi), SaldoAtrasado = SUM(nSaldoVen + nSaldoJud), 
		Mora = SUM(nSaldoVen + nSaldoJud) / SUM(nSaldoCapi)
FROM #curListCartGarant
WHERE cCodTipCre = '03' AND nSaldoCapi > 0
*/


SELECT  cCodCtaCre, cCodCliente, cCodLinCre, cCodSolCre, nSaldoCapi, nSaldoVen, nSaldoJud, CodCliente, TipoGarantia, cCodOficin, 
		cCodTipCre
INTO #curListCred00
FROM #curListGarant
GROUP BY cCodCtaCre, cCodCliente, cCodLinCre, cCodSolCre, nSaldoCapi, nSaldoVen, nSaldoJud, CodCliente, TipoGarantia, cCodOficin, 
			cCodTipCre
ORDER BY cCodCtaCre

CREATE NONCLUSTERED INDEX #curListCred00_cCodCtaCre_IXN ON #curListCred00(cCodCtaCre)

/*

SELECT cCodCtaCre, COUNT(cCodCtaCre)  
FROM #curListCred00
GROUP BY cCodCtaCre
HAVING COUNT(cCodCtaCre) > 1
ORDER BY COUNT(cCodCtaCre) DESC
*/

SELECT * INTO #curListCred01 FROM (SELECT top 1 *  FROM #curListCred00) as tmp
DELETE FROM #curListCred01
-- DROP TABLE #curListCred01

/*
SELECT * FROM #curListCred00
WHERE cCodCtaCre = '107010101003895376' --'107004101006260920' -- '107002101008803670'
ORDER BY cCodCtaCre
*/
------------------------------------------------------------------------------------

DECLARE @codcredito VARCHAR(18)
DECLARE cCursor01 CURSOR FOR
	
	SELECT DISTINCT cCodCtaCre FROM #curListCred00

OPEN cCursor01
FETCH cCursor01 INTO @codcredito
WHILE (@@FETCH_STATUS=0)
BEGIN	
	INSERT INTO #curListCred01
	SELECT TOP 1 * FROM #curListCred00 WHERE cCodCtaCre = @codcredito	

FETCH cCursor01 INTO @codcredito
END
CLOSE cCursor01
DEALLOCATE cCursor01
-----------------------------------------------------------------------------------


/*

SELECT * FROM #curListCred01

SELECT  SaldoCapital = SUM(nSaldoCapi), SaldoAtrasado = SUM(nSaldoVen + nSaldoJud), 
		Mora = SUM(nSaldoVen + nSaldoJud) / SUM(nSaldoCapi)
FROM #curListCred01


SELECT cCodCtaCre, COUNT(cCodCtaCre)  
FROM #curListCred01
GROUP BY cCodCtaCre
HAVING COUNT(cCodCtaCre) > 1
ORDER BY COUNT(cCodCtaCre) DESC
*/

/*
SELECT * FROM #curListCred01


SELECT A.* 
FROM #curListCred01 A
WHERE A.cCodTipCre = '03'
*/
------------------------------------------------------------------------------

SELECT	A.nNumEvaMes, A.cCodSolCre		
INTO #curEva01
FROM KpyDEvaSolici A	 
	LEFT JOIN KpydEpgEvaSol1 B
		ON B.nNumEvaMes = A.nNumEvaMes
	LEFT JOIN KpyMEvaSolMes c
		ON C.nNumEvaMes = A.nNumEvaMes	
WHERE A.cCodSolCre IN (SELECT cCodSolCre FROM #curListCred01 )
ORDER BY A.nNumEvaMes

------------------------------------------------------------------------------
-- SELECT * FROM #curEva01
-- (130,098 row(s) affected)
-- DROP TABLE #curConsumo00

SELECT  A.nNumEvaMes, A.cCodSolCre, B.cDesIngDeu, B.cTipIngDeu
INTO #curConsumo00
FROM #curEva01 A
	LEFT JOIN KpyDIngDeuInt B
		ON B.nNumEvaMes =  A.nNumEvaMes
WHERE B.cTipIngDeu = 'I' --AND (cDesIngDeu LIKE '%BOLETA%PAGO%' OR cDesIngDeu LIKE '%CON%TRABAJO%')

--SELECT * FROM KpyDIngDeuInt  WHERE nNumEvaMes = '6954' AND cTipIngDeu = 'I' 
-- (90,213 row(s) affected)

-- DROP TABLE #curConsumo00

-- SELECT * FROM #curConsumo00

SELECT  A.cCodCtaCre, A.cCodCliente, A.cCodLinCre, A.cCodSolCre, A.nSaldoCapi, A.nSaldoVen, A.nSaldoJud, A.CodCliente, 
		A.TipoGarantia, A.cCodOficin, A.cCodTipCre,		 
		nNumEvaMes = ISNULL(B.nNumEvaMes,'0'), -- cCodSolCre = ISNULL(B.cCodSolCre,'0'), 
		CodIng = CASE WHEN B.cDesIngDeu LIKE '%BOLETA%PAGO%' THEN 'BP'
					  WHEN B.cDesIngDeu LIKE '%CON%TANCIA%TRABAJO%' THEN 'CT'	
					  ELSE 'X'
				 END,
		cDesIngDeu = ISNULL(B.cDesIngDeu,'NO REGISTRA'),
		
		cTipIngDeu = ISNULL(B.cTipIngDeu,'O')
INTO #curConsumo01
FROM #curListCred01 A
	LEFT JOIN #curConsumo00 B
		ON B.cCodSolCre = A.cCodSolCre
WHERE A.cCodTipCre = '03'
ORDER BY A.cCodCtaCre

CREATE NONCLUSTERED INDEX #curConsumo01_cCodCtaCre_IXN ON #curConsumo01(cCodCtaCre)

-- DROP TABLE #curConsumo01

SELECT * INTO #curConsumo02 FROM (SELECT top 1 *  FROM #curConsumo01) as tmp
DELETE FROM #curConsumo02
-- DROP TABLE #curConsumo02

-------------------------------------------------------------------------------------

DECLARE @codcredito01 VARCHAR(18)
DECLARE cCursor02 CURSOR FOR
	
	SELECT DISTINCT cCodCtaCre FROM #curConsumo01

OPEN cCursor02
FETCH cCursor02 INTO @codcredito01
WHILE (@@FETCH_STATUS=0)
BEGIN	
	INSERT INTO #curConsumo02
	SELECT TOP 1 * FROM #curConsumo01 WHERE cCodCtaCre = @codcredito01	

FETCH cCursor02 INTO @codcredito01
END
CLOSE cCursor02
DEALLOCATE cCursor02

-------------------------------------------------------------------------------------
/*
SELECT  SaldoCapital = SUM(nSaldoCapi), SaldoAtrasado = SUM(nSaldoVen + nSaldoJud), 
		Mora = SUM(nSaldoVen + nSaldoJud) / SUM(nSaldoCapi)
FROM #curConsumo02
*/


/*
SELECT * 
FROM #curConsumo02
ORDER BY cCodCtaCre
*/

-- DROP TABLE #curGarantia

SELECT ccodgarant, cdestipgar
INTO #curGarantia
FROM  GENDGARANTIA 
WHERE  lconestado = 1 AND ccodgarant IN (SELECT TipoGarantia FROM #curConsumo01)

-- SELECT * FROM #curGarantia

SELECT A.*, B.cdestipgar
INTO #curConsumo03
FROM #curConsumo02 A
	INNER JOIN #curGarantia B
		ON B.ccodgarant = A.TipoGarantia 
ORDER BY A.cCodCtaCre

CREATE NONCLUSTERED INDEX #curConsumo03_cCodCtaCre_IXN ON #curConsumo03(cCodCtaCre)

SELECT * INTO #curConsumo04 FROM (SELECT top 1 *  FROM #curConsumo03) as tmp
DELETE FROM #curConsumo04
-- DROP TABLE #curConsumo04


-------------------------------------------------------------------------------------

DECLARE @codcredito02 VARCHAR(18)
DECLARE cCursor03 CURSOR FOR
	
	SELECT DISTINCT cCodCtaCre FROM #curConsumo03

OPEN cCursor03
FETCH cCursor03 INTO @codcredito02
WHILE (@@FETCH_STATUS=0)
BEGIN	
	INSERT INTO #curConsumo04
	SELECT TOP 1 * FROM #curConsumo03 WHERE cCodCtaCre = @codcredito02

FETCH cCursor03 INTO @codcredito02
END
CLOSE cCursor03
DEALLOCATE cCursor03

-------------------------------------------------------------------------------------

/*

SELECT  SaldoCapital = SUM(nSaldoCapi), SaldoAtrasado = SUM(nSaldoVen + nSaldoJud), 
		Mora = SUM(nSaldoVen + nSaldoJud) / SUM(nSaldoCapi)
FROM #curConsumo04

*/


SELECT  CodIng, cDesIngDeu, 
		TipoGarantia, cdestipgar, 
		SaldoCapital = SUM(nSaldoCapi), SaldoAtrasado = SUM(nSaldoVen + nSaldoJud), 
		Mora = SUM(nSaldoVen + nSaldoJud) / SUM(nSaldoCapi)
FROM #curConsumo04
--GROUP BY CodIng, cDesIngDeu, TipoGarantia, cdestipgar
GROUP BY GROUPING SETS((CodIng, cDesIngDeu, 
						  TipoGarantia, cdestipgar
						),())  							
ORDER BY  CodIng ,
		  TipoGarantia

-----------------------------------------------------------------------------------

/*
	DROP TABLE #curListCartGarant
	DROP TABLE #curConsumo00
	DROP TABLE #curConsumo01
	DROP TABLE #curConsumo02
	DROP TABLE #curConsumo03
	DROP TABLE #curConsumo04
	DROP TABLE #curListCred01
	DROP TABLE #curEva01
	DROP TABLE #curListCred00
	DROP TABLE #curGarantia
	
*/