
/*
	
	Solicito su apoyo para facilitarme la Data 2016 de Tasas Especiales generados en el 2016, 
	para rescatar las causas mas importantes en pequeña y microempresa.

*/

/*
	
	SELECT * FROM KPYDSolTasEsp WHERE cCodSolCre= '0180052858'

*/


SELECT  --A.CCR, A.CCL, 
		C.cCodCtaCre, CLI.cCodCliente,
		CodigoSolicitud = C.cCodSolCre, 
		TasaTarifario = C.nTasIntCom, CodTasaTarifario = S.cTipTasCom, DetalleTasaTarifario = BB.cDesCorta,  	
		AprobacionTasaEspecial = CONVERT(VARCHAR(12), T.dFecUsuApr,103), T.dFecUsuApr, TasaEspecial = T.nTasIntApr, 
		CodTasaEspecial = T.cTipTasCom, DetalleTasaEspecial = B.cDesCorta, 
		MontoOtorgado =	C.nMonCapDes,									
		Moneda =	CASE C.cCodTipMon
									WHEN '1' THEN 'SOLES'
									WHEN '2' THEN 'DOLARES'
									END,
		C.cCodTipCre , C.cCodProduc , C.cCodSubPro , FechaDesembolso = LEFT(CAST(C.dFecDesCre AS DATE),10) ,  	 		
		Sustento = T.cSusTasEsp

INTO #curTasaEsp		-- DROP TABLE #curTasaEsp
--SELECT TOP 5 * 
--FROM HYO00431.SOFCMACHYO_201612.DBO.DETSBS A
	--INNER JOIN HYO00431.SOFCMACHYO_201612.DBO.KPYMCRECONVEN C
		--ON C.cCodCtaCre = A.CCR
FROM HYO00431.SOFCMACHYO_201612.DBO.KPYMCRECONVEN C
	INNER JOIN HYO00431.SOFCMACHYO_201612.DBO.[GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = C.cCodCtaCre
	INNER JOIN HYO00431.SOFCMACHYO_201612.DBO.KPYMSolicitud S
		ON S.cCodSolCre = C.cCodSolCre	
	INNER JOIN HYO00431.SOFCMACHYO_201612.DBO.KPYDSolTasEsp T
		ON T.cCodSolCre = C.cCodSolCre
	INNER JOIN HYO00431.SOFCMACHYO_201612.DBO.KPYTTipTasInt B
		ON B.cCodTipTas = T.cTipTasCom AND B.lConEstado = 1	
	INNER JOIN HYO00431.SOFCMACHYO_201612.DBO.KPYTTipTasInt BB
		ON BB.cCodTipTas = S.cTipTasCom AND B.lConEstado = 1
WHERE T.cEstSolTas = 'B' AND S.cTipTasCom != 'TT'
		-- AND C.nTasIntCom != T.nTasIntApr	-- 70
		AND C.nTasIntCom = T.nTasIntApr	
		AND C.dFecDesCre BETWEEN '2015-01-01' AND '2016-11-30'
		AND C.cCodTipCre IN ('02','13')
--ORDER BY A.CCL, A.CCR -- YEAR(T.dFecUsuApr), MONTH(T.dFecUsuApr)

-- (13,818 row(s) affected) NOV 2016
-- (15,009 row(s) affected) DIC 2016

/*
	
	SELECT * FROM #curTasaEsp
	ORDER BY FechaDesembolso


	DROP TABLE #curTasaEsp

	SELECT  cCodTipCre	, cDesTipCre
	FROM KPYTSUBTIPCRE
	WHERE lEstado = 1 AND cCodTipCre IN ('02','13')
	GROUP BY cCodTipCre	, cDesTipCre
	ORDER BY cCodTipCre	, cDesTipCre


*/

----------------------------------------------------------------------------

--	SELECT * FROM KPYTTipTasInt WHERE lConEstado = 1

/*
	
	SELECT nTasIntCom, nTasIntApr
	FROM KPYDSolTasEsp T
	WHERE nTasIntCom != nTasIntApr

*/

-- 02

-- SELECT * FROM #curTasaEsp

SELECT  CodigoCredito = A.cCodCtaCre, CodigoCliente = A.cCodCliente, A.CodigoSolicitud , A.TasaTarifario , 
		A.CodTasaTarifario , A.DetalleTasaTarifario	, A.AprobacionTasaEspecial	, A.dFecUsuApr	, A.TasaEspecial , 
		A.CodTasaEspecial , A.DetalleTasaEspecial , A.MontoOtorgado	, A.Moneda , A.FechaDesembolso ,
		TipoCredito = P.cDesTipCre ,  SubTipoCredito = P.cDesSubTip ,		
		ProductoCrediticio = P.cDesProCre , SubProductoCrediticio = P.cDesSubcRE , A.Sustento			
INTO curTasaEsp01
FROM #curTasaEsp A
	INNER JOIN HYO00431.SOFCMACHYO_201612.DBO.[KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
		AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'
ORDER BY A.FechaDesembolso


--03

SELECT * FROM curTasaEsp01
ORDER BY FechaDesembolso

/*
	
	DROP TABLE curTasaEsp01
	DROP TABLE #curTasaEsp 

*/


/*
-----------------
SELECT	CCR, CCL, CodigoSolicitud, Fecha = LEFT(CAST(dFecUsuApr AS DATE),10), MontoOtorgado
INTO #curDolares		-- DROP TABLE #curDolares
FROM #curTasaEsp
WHERE Moneda = 'DOLARES'

-- SELECT * FROM #curDolares

SELECT Fecha = LEFT(CAST(dFecTipCam AS DATE),10), nTipCamFij 
INTO #curTipo	-- DROP TABLE #curTipo
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) IN (SELECT Fecha FROM #curDolares)


SELECT  A.CCR, A.CCL, A.CodigoSolicitud, A.Fecha, A.MontoOtorgado, B.nTipCamFij, 
		MontoOtorgadoSoles = A.MontoOtorgado * B.nTipCamFij
INTO #curDolares01		-- drop table #curDolares01
FROM #curDolares A
	LEFT JOIN #curTipo B
		ON B.Fecha = A.Fecha
ORDER BY B.Fecha
		
SELECT * FROM #curDolares01


SELECT  CCR, CCL, CodigoSolicitud, TasaTarifario, CodTasaTarifario, DetalleTasaTarifario, AprobacionTasaEspecial, 
		dFecUsuApr, TasaEspecial, CodTasaEspecial, DetalleTasaEspecial, MontoOtorgado, Moneda, 
		MontoOtorgadoSoles = MontoOtorgado, Sustento
FROM #curTasaEsp	-- drop table #curTasaEsp
WHERE Moneda != 'DOLARES'

UNION ALL

SELECT  A.CCR, A.CCL, A.CodigoSolicitud, A.AprobacionTasaEspecial, 
		A.TasaEspecial, A.CodTasaEspecial, A.DetalleTasaEspecial, A.MontoOtorgado, A.Moneda, 
		B.MontoOtorgadoSoles , Sustento
FROM #curTasaEsp A  -- drop table #curTasaEsp
	INNER JOIN #curDolares01 B 
		ON B.CCR = A.CCR
WHERE Moneda = 'DOLARES'
ORDER BY A.CCR

*/


/*
	SELECT * 
	FROM KPYMSolicitud
	WHERE cCodSolCre = '0570004823'
*/

-----------------------------------------------------------------------------------


--SET LANGUAGE spanish;

--SELECT  Anio = YEAR(dFecUsuApr) , Mes = MONTH(dFecUsuApr), NombreMes = DATENAME(MONTH,dFecUsuApr), Dia = DAY(dFecUsuApr), 
--		cCodUsuApr, cTipTasCom, --cCodOficin, 
--		--Cantidad = COUNT (DISTINCT(cCodSolCre)), 
--		cCodSolCre, MontoAprobadoCredito = nMonAprCre, TasaInteresAprobada = nTasIntApr
--INTO #curTab01
--FROM KPYDSolTasEsp
--WHERE cEstSolTas = 'B'  AND dFecUsuApr >= '20150101' 
--/*
--GROUP BY	cCodUsuApr, cTipTasCom, --cCodOficin, 
--			YEAR(dFecUsuApr), MONTH(dFecUsuApr), DATENAME(MONTH,dFecUsuApr),DAY(dFecUsuApr) , nMonAprCre, nTasIntApr
--*/
--ORDER BY YEAR(dFecUsuApr), MONTH(dFecUsuApr), DAY(dFecUsuApr)

/*
	SELECT *
	FROM KPYDSolTasEsp
	WHERE nTasIntCom != nTasIntApr
*/

/*

	SELECT * FROM #curTab01 

*/
