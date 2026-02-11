
/*
	
	SELECT * FROM KPYDSolTasEsp WHERE cCodSolCre= '0180052858'

*/

SET LANGUAGE SPANISH;

SELECT  
		/*
		Anio= YEAR(T.dFecUsuApr), Mes = MONTH (T.dFecUsuApr), NombreMes = DATENAME(MONTH, T.dFecUsuApr),
		A.CCR, A.CCL, CodigoSolicitud = C.cCodSolCre, 
		TasaTarifario = C.nTasIntCom, CodTasaTarifario = S.cTipTasCom, DetalleTasaTarifario = BB.cDesCorta,  	
		AprobacionTasaEspecial = CONVERT(VARCHAR(12), T.dFecUsuApr,103), T.dFecUsuApr, TasaEspecial = T.nTasIntApr, 
		CodTasaEspecial = T.cTipTasCom, DetalleTasaEspecial = B.cDesCorta, 
		MontoOtorgado =	C.nMonCapDes,									
		Moneda =	CASE C.cCodTipMon
									WHEN '1' THEN 'SOLES'
									WHEN '2' THEN 'DOLARES'
									END,
		*/
		Sustento = LEFT(RTRIM(LTRIM(T.cSusTasEsp)),400)
--INTO #curTasaEsp		-- DROP TABLE #curTasaEsp
FROM DETSBS A
	INNER JOIN KPYMCRECONVEN C
		ON C.cCodCtaCre = A.CCR
	INNER JOIN KPYMSolicitud S
		ON S.cCodSolCre = C.cCodSolCre
	INNER JOIN KPYDSolTasEsp T
		ON T.cCodSolCre = C.cCodSolCre
	INNER JOIN KPYTTipTasInt B
		ON B.cCodTipTas = T.cTipTasCom AND B.lConEstado = 1	
	INNER JOIN KPYTTipTasInt BB
		ON BB.cCodTipTas = S.cTipTasCom AND B.lConEstado = 1
WHERE T.cEstSolTas = 'B' AND S.cTipTasCom != 'TT'
		-- AND C.nTasIntCom != T.nTasIntApr	-- 70
		AND C.nTasIntCom = T.nTasIntApr	
		AND YEAR(T.dFecUsuApr) = 2016
ORDER BY A.CCL, A.CCR -- YEAR(T.dFecUsuApr), MONTH(T.dFecUsuApr)


SELECT * FROM #curTasaEsp
-- (5,338 row(s) affected)


SELECT	--Anio, Mes, NombreMes, CCR, CCL, CodigoSolicitud, TasaTarifario, CodTasaTarifario, DetalleTasaTarifario, 
		--AprobacionTasaEspecial, dFecUsuApr, TasaEspecial, CodTasaEspecial, DetalleTasaEspecial, MontoOtorgado, Moneda,	
		--CodTasaEspecial, DetalleTasaEspecial, MontoOtorgado, Moneda,
		Sustento		
FROM #curTasaEsp
GROUP BY --CodTasaEspecial, DetalleTasaEspecial, MontoOtorgado, Moneda,
Sustento

-- 5311

----------------------------------------------------------------------------

--	SELECT * FROM KPYTTipTasInt WHERE lConEstado = 1

/*
	
	SELECT nTasIntCom, nTasIntApr
	FROM KPYDSolTasEsp T
	WHERE nTasIntCom != nTasIntApr

*/


SELECT	CCR, CCL, CodigoSolicitud, Fecha = LEFT(CAST(dFecUsuApr AS DATE),10), MontoOtorgado
INTO #curDolares		-- DROP TABLE #curDolares
FROM #curTasaEsp
WHERE Moneda = 'DOLARES'

SELECT * FROM #curDolares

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
