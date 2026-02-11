
/*

	Solicito su apoyo para sacar la Data de todos los créditos desembolsados en el 2016 , 
	cuales son los giros de negocios en pequeña y microempresa.

*/

--01 CREDITOS DESEMBOLSADOS 2016 ENERO A JULIO



SET LANGUAGE spanish;

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij --, LEFT(CAST(dFecTipCam AS DATE),10)
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-08' -- LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij )


SELECT Anio =  YEAR(A.dFecDesCre) , Mes = MONTH(A.dFecDesCre) , NombreMes = DATENAME (MONTH , A.dFecDesCre) , 
	   A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, 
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
		TasaInteres =	A.nTasintCom,	
		InteresProgramado = A.nMonIntPro , InteresFechA = A.nMonIntFec , InteresPagado = A.nMonIntPag ,					
		DesembolsoSoles =	CASE A.cCodTipMon
								WHEN '1' THEN A.nMonCapDes
								WHEN '2' THEN @lnTipCambio * A.nMonCapDes
							END,
		FechaDesembolso =  LEFT(CAST(A.dFecDesCre AS DATE),10) ,
		PlazoCuotaEnDias = A.nNumDiaApr , CuotasAprobadas = A.nNumCuoApr , DiasGracia = A.nNumDiaGra ,
		PlazoTotalEnDias = ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra)	 , DiasdeMora = A.nDiaAtrCre , 													
		A.cCodUsuAna , A.cCodOficin	, B.cCondicCon , B.cCodLinCre , A.cCodSolCre

INTO curCredDes00
--SELECT TOP 10 * 
FROM	[HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYMCREconven A			
			INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENMCreCli B
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H','I','G')
	AND A.dFecDesCre >= '20160101' 
ORDER BY A.cCodCtaCre , YEAR(A.dFecDesCre) , MONTH(A.dFecDesCre)


-- (168,329 row(s) affected)

/*
	DROP TABLE #curCredDes00
	SELECT * FROM #curCredDes00

*/

-- 02 VALIDACION TOTAL 

SELECT  Mes, Desembolsos =  SUM(DesembolsoSoles) , 		
		NroDesembolsos	 = COUNT(cCodCtaCre)
FROM curCredDes00
GROUP BY Mes
ORDER BY Mes

-- OK

-- 03 

SELECT  A.NombreMes , P.cCodTipCre , TipoCredito = P.cDesTipCre , Desembolsos =  SUM(A.DesembolsoSoles) ,  
		NroDesembolsos	 = COUNT(A.cCodCtaCre)
FROM curCredDes00 A
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND A.cCodSubPro = P.cCodSubPro AND P.lEstado = '1'
WHERE A.cCodTipCre IN ('02','13')
GROUP BY A.Mes , A.NombreMes , P.cCodTipCre , P.cDesTipCre
ORDER BY A.Mes , P.cCodTipCre

-- 04 DETALLE

SELECT  
	A.Anio, A.NombreMes, A.cCodCtaCre, A.cCodCliente, A.cEstCreCon, A.nSaldoCapi, A.nSaldoVig, A.nSaldoVen, A.nSaldoJud,
	A.nSaldoRef,  TipoCredito = P.cDesTipCre, ProductoCredito = P.cDesProCre, SubProductoCredito = P.cDesSubCre ,
	A.TasaInteres, A.InteresProgramado, A.InteresFechA, A.InteresPagado, A.DesembolsoSoles, A.FechaDesembolso, A.PlazoCuotaEnDias,
	A.CuotasAprobadas, A.DiasGracia, A.PlazoTotalEnDias, A.DiasdeMora, A.cCodUsuAna, A.cCodOficin, A.cCondicCon, A.cCodLinCre,
	A.cCodSolCre
INTO curCredDes01
FROM curCredDes00 A
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND A.cCodSubPro = P.cCodSubPro AND P.lEstado = '1'
WHERE A.cCodTipCre IN ('02','13')
--GROUP BY A.Mes , A.NombreMes , P.cCodTipCre , P.cDesTipCre
ORDER BY A.Mes , P.cCodTipCre

--  (75,463 row(s) affected)


/*
SELECT *  FROM #curCredDes01
WHERE cCodSolCre = '0910000852'
*/

-- 1465624	0910000852

--05 CON NUMERO DE EVALUACION

--051 CREACION DE UNA TABLA TEMPORAL PARA LAS SOLICITUDES

/*
	
	SELECT  A.cCodCtaCre, A.cCodCliente, A.cCodLinCre, A.cCodSolCre 
	FROM #curCredDes01 A		
	ORDER BY A.cCodSolCre
	-- (75,463 row(s) affected) 

*/

SELECT  TOP 1
		A.cCodCtaCre, A.cCodCliente, A.cCodLinCre, A.cCodSolCre , E.nNumEvaMes 
INTO curEval00
FROM curCredDes01 A	
	LEFT JOIN (SELECT TOP 1 cCodSolCre,nNumEvaMes FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KpyDEvaSolici
               WHERE cCodSolCre = '0910000852') E 
		ON A.cCodSolCre = E.cCodSolCre	
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KpyMEvaClient EVC 
		ON EVC.nNumEvaMes = E.nNumEvaMes      
WHERE A.cCodSolCre = '0910000852'
ORDER BY A.cCodSolCre

-- DROP TABLE #curEval00

DELETE FROM curEval00
-- SELECT * FROM #curEval00


CREATE NONCLUSTERED INDEX curCredDes01_cCodSolCre_IXN ON curCredDes01 (cCodSolCre)


CREATE NONCLUSTERED INDEX curEval00_cCodSolCre_IXN ON curEval00 (cCodSolCre)
CREATE NONCLUSTERED INDEX curEval00_nNumEvaMes_IXN ON curEval00 (nNumEvaMes)

--052 CURSOR PARA LLENAR LA TABLA TEMPORAL DE SOLICITUDES

DECLARE @cCodSolCre VARCHAR(10)
					
DECLARE cSol01 CURSOR FOR	
		
	SELECT DISTINCT cCodSolCre FROM curCredDes01

OPEN cSol01
FETCH cSol01 INTO @cCodSolCre
WHILE (@@FETCH_STATUS=0)
BEGIN	
							
	INSERT INTO curEval00
	SELECT  
		A.cCodCtaCre, A.cCodCliente, A.cCodLinCre, A.cCodSolCre, E.nNumEvaMes
	FROM curCredDes01 A	
		LEFT JOIN (SELECT TOP 1 cCodSolCre,nNumEvaMes FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KpyDEvaSolici
			       WHERE cCodSolCre = @cCodSolCre) E 
			ON A.cCodSolCre = E.cCodSolCre	
		LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KpyMEvaClient EVC 
			ON EVC.nNumEvaMes = E.nNumEvaMes      		
	WHERE A.cCodSolCre = @cCodSolCre
	ORDER BY A.cCodSolCre															
				
FETCH cSol01 INTO @cCodSolCre
END
CLOSE cSol01
DEALLOCATE cSol01

--------------------------

/*
SELECT * FROM curCredDes01

-- (75,463 row(s) affected)

SELECT * FROM #curEval00
-- (75,463 row(s) affected)
*/


--053 TABLA TEMPORAL DE GIRO D NEGOCIOS

SELECT  A.cCodCtaCre, A.cCodCliente, A.cCodLinCre, A.cCodSolCre, A.nNumEvaMes, -- B.nNumEvaMes , EVC.nNumEvaMes ,
		cgirnegeva = ISNULL(B.cgirnegeva,'')		
INTO curEval01
FROM curEval00 A  
	LEFT JOIN (SELECT TOP 1 nNumEvaMes, cgirnegeva  FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KpyMEvaSolMes 
			   WHERE nNumEvaMes = '1436815') B     
        ON B.nNumEvaMes = A.nNumEvaMes 
WHERE A.nNumEvaMes = '1436815'


DELETE FROM curEval01

-- SELECT * FROM curEval01

CREATE NONCLUSTERED INDEX curEval01_cCodSolCre_IXN ON curEval01 (cCodSolCre)
CREATE NONCLUSTERED INDEX curEval01_nNumEvaMes_IXN ON curEval01 (nNumEvaMes)
CREATE NONCLUSTERED INDEX curEval01_cCodCtaCre_IXN ON curEval01 (cCodCtaCre)

--054 CURSOR PARA LLENAR LA TABLA TEMPORAL DE DIRO D NEGOCIOS


DECLARE @nNumEvaMes VARCHAR(7)
					
DECLARE cSol02 CURSOR FOR	
		
	SELECT DISTINCT nNumEvaMes FROM curEval00 WHERE nNumEvaMes IS NOT NULL

OPEN cSol02
FETCH cSol02 INTO @nNumEvaMes
WHILE (@@FETCH_STATUS=0)
BEGIN	
							
	INSERT INTO curEval01
	SELECT  A.cCodCtaCre, A.cCodCliente, A.cCodLinCre, A.cCodSolCre, A.nNumEvaMes, -- B.nNumEvaMes , EVC.nNumEvaMes ,
			cgirnegeva = ISNULL(B.cgirnegeva,'')		
	FROM curEval00 A  
		LEFT JOIN (SELECT TOP 1 nNumEvaMes, cgirnegeva  FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KpyMEvaSolMes 
				   WHERE nNumEvaMes = @nNumEvaMes) B     
			ON B.nNumEvaMes = A.nNumEvaMes 
	WHERE A.nNumEvaMes = @nNumEvaMes														
				
FETCH cSol02 INTO @nNumEvaMes
END
CLOSE cSol02
DEALLOCATE cSol02

----------------------------

-- DROP TABLE #curEval01
-- DELETE FROM #curEval01

-- SELECT * FROM #curEval01
-- (75,402 row(s) affected)



-- 06 FINAL

SELECT	
	A.Anio, A.NombreMes, A.cCodCtaCre, A.cCodCliente, 	
	EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
	SaldoCapital =  A.nSaldoCapi, SaldoVencido = A.nSaldoVen, SaldoJudicial =  A.nSaldoJud,
	SaldoRefinan = A.nSaldoRef,  A.TipoCredito , A.ProductoCredito , A.SubProductoCredito ,
	A.TasaInteres, A.InteresProgramado, A.InteresFechA, A.InteresPagado, A.DesembolsoSoles, A.FechaDesembolso, A.PlazoCuotaEnDias,
	A.CuotasAprobadas, A.DiasGracia, A.PlazoTotalEnDias, A.DiasdeMora, 
	CodigoSolicitud = A.cCodSolCre , NumEvaluacion = B.nNumEvaMes, GiroNegocios =  ISNULL(B.cgirnegeva,'NO REGISTRA') ,	 
	A.cCodUsuAna, AsesorNegocios = SP.cNomPerson, A.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona	
INTO curCredDes02
FROM curCredDes01 A
	LEFT JOIN curEval01 B
		ON B.cCodCtaCre =  A.cCodCtaCre
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna
	--condicion credito 
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon			 		

-- (75,463 row(s) affected)


SELECT * FROM curCredDes02
ORDER BY FechaDesembolso


/*

DROP TABLE curCredDes01
DROP TABLE curEval01
DROP TABLE curEval00
DROP TABLE curCredDes00
DROP TABLE curCredDes02

*/


/*
-- VALIDANDO EVALUACIONES REPETIDAS
SELECT  cCodSolCre, nNumEvaMes , COUNT(nNumEvaMes)
FROM #curEval01
GROUP BY cCodSolCre, nNumEvaMes
HAVING COUNT(nNumEvaMes) > 1
ORDER BY COUNT(nNumEvaMes) DESC
*/

/*
cCodCtaCre			cCodCliente		cCodLinCre	cCodSolCre	nNumEvaMes	nNumEvaMes	nNumEvaMes	cgirnegeva
107059101001309288	107019598290	0590013691	0590018076	1436815		1436815		1436815		VENTA DE PANES
*/
	/*
	LEFT JOIN (SELECT TOP 1 cCodSolCre,nNumEvaMes FROM KpyDEvaSolici
			      WHERE cCodSolCre = @x_cCodSol) EVA 
		ON A.cCodSolCre = EVA.cCodSolCre	
    LEFT JOIN KpyMEvaClient EVC 
		ON EVC.nNumEvaMes = EVA.nNumEvaMes      
    LEFT JOIN KpyMEvaSolMes B
        ON EVC.nNumEvaMes = B.nNumEvaMes 
	*/


/*
	DROP TABLE #curEval00
*/

/*
-- VALIDANDO SOLICTUDES REPETIDAS
SELECT  cCodSolCre, nNumEvaMes , COUNT(nNumEvaMes)
FROM #curEval00
GROUP BY cCodSolCre, nNumEvaMes
HAVING COUNT(nNumEvaMes) > 1
ORDER BY COUNT(nNumEvaMes) DESC

SELECT * FROM #curCredDes01
WHERE cCodSolCre = '0060069242'

SELECT * FROM KpyDEvaSolici
WHERE cCodSolCre = '0060069242'
--WHERE nNumEvaMes = '1465624'
*/
------




-------------------------------------------------------------


