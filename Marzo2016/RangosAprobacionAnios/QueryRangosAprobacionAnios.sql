
SET LANGUAGE spanish;	
	
DECLARE		@lnTipCambio NUMERIC(14,4)					
	
SET @lnTipCambio = 
(SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam as date),10) ='2016-04-01')
					

SELECT Anio= YEAR(A.DFECDESCRE), Mes = MONTH (A.DFECDESCRE),
	   NombreMes = DATENAME(MONTH, A.DFECDESCRE),	
	   A.cCodCtaCre, A.cCodSolCre ,B.cCodCliente, A.cEstCreCon, 
	   nSaldoCapi = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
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
		A.cCodTipCre, A.cCodProduc, A.cCodSubPro, 
		MontoDesembolsado = 				
			CASE A.cCodTipMon
				WHEN '1' THEN A.nMonCapDes  
				WHEN '2' THEN A.nMonCapDes * @lnTipCambio
			END,
		A.cCodOficin, Oficina = O.cDesOficin,	
		FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10)
INTO #curLisSalPro00
FROM	KPYMCREconven A 
	INNER JOIN GENMCreCli B 
		ON A.cCodCtaCre = B.cCodCtaCre		
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'					
WHERE A.CESTCRECON IN ('F','H','I','G')	
	AND LEFT(CAST(A.dFecDesCre AS DATE),10) >= '2011-01-01'
	AND LEFT(CAST(A.dFecDesCre AS DATE),10) <= '2016-03-31'									
		
/*

SELECT COUNT( cCodCtaCre)  
FROM #curLisSalPro00
WHERE Anio = 2015  
-- 2015 : 253,907

ORDER BY Anio, Mes
*/

-- (1,079,157 row(s) affected)


/*
	SELECT *
	FROM #curLisSalPro00
	ORDER BY Anio, Mes	

*/


/*

DROP TABLE #curLisSalPro00

SELECT * FROM #curLisSalPro00 A
-- (249,996 row(s) affected)

SELECT * FROM KPYTTipActa

SELECT cCodTipAct, cDesTipAct, lConEstado
FROM KPYTTipActa
WHERE lConEstado = 1
GROUP BY cCodTipAct, cDesTipAct, lConEstado

*/

SELECT  A.Anio,	A.Mes,	A.NombreMes, A.FechaDesembolso,
		A.cCodCtaCre, A.cCodSolCre, A.cCodCliente, A.cEstCreCon, A.nSaldoCapi, A.nSaldoVen,
		A.nSaldoJud, A.cCodTipCre, A.cCodProduc, A.cCodSubPro, A.MontoDesembolsado, 
		A.cCodOficin, A.Oficina, 
		TipoActa = ISNULL(N.cCodTipAct,'SN'), 
		DetalleTipoActa = ISNULL(N.cDesTipAct,'SIN NIVEL'), 
		DesCorta = ISNULL(N.cDesCorta, 'SIN NIVEL')
INTO #curLisSalPro01
FROM #curLisSalPro00 A
	INNER JOIN KPYMSolicitud S
		ON S.cCodSolCre = A.cCodSolCre
	LEFT JOIN KPYTTipActa N
		ON N.cCodTipAct = S.cCodTipAct 
		AND N.cCodOficin = A.cCodOficin
		AND N.lConEstado = 1
ORDER BY A.Anio, A.Mes


/*
	
	SELECT COUNT(cCodCtaCre)
	FROM #curLisSalPro01
	WHERE Anio = 2015

*/

/*
	DROP TABLE #curLisSalPro01
	
	SELECT * FROM #curLisSalPro01

	SELECT * FROM KPYTTipActa
	WHERE lConEstado = 1

*/

SELECT	Anio, Mes, NombreMes, cCodOficin, Oficina,
		TipoActa, DetalleTipoActa, DesCorta,
		MontoDesembolsado		= ISNULL(MontoDesembolsado,0),
		SaldoCarteraVigente		= ISNULL(nSaldoCapi,0),																
		SaldoCarteraAtrasada	= ISNULL(nSaldoVen + nSaldoJud,0),
		CodigCredito = cCodCtaCre		
--INTO #curLisSalPro02
FROM #curLisSalPro01
ORDER BY TipoActa ASC


/*
	
	SELECT COUNT(CodigCredito)
	FROM #curLisSalPro02
	WHERE Anio = 2015

*/

-------------------------------------------------------------------------------------------------

-- SELECT * FROM #curLisSalPro02


SELECT   Anio,TipoActa, DetalleTipoActa, DesCorta,
		 MontoDesembolsado = SUM(MontoDesembolsado), SaldoCarteraVigente = SUM(SaldoCarteraVigente),	
		 SaldoCarteraAtrasada = SUM(SaldoCarteraAtrasada), 
		 --RatioMora = SUM(SaldoCarteraAtrasada) / SUM(SaldoCarteraVigente),
		 CantidadCreditos = COUNT(CodigCredito)
INTO #curLisSalPro03
FROM #curLisSalPro02
--WHERE Anio IN ('2011','2012')
GROUP BY Anio,TipoActa, DetalleTipoActa, DesCorta 
ORDER BY Anio


/*

	SELECT SUM(CantidadCreditos)
	FROM #curLisSalPro03
	WHERE Anio = 2015


	SELECT * FROM #curLisSalPro03
	WHERE --TipoActa = 'N01'
			Anio = '2015'  
	ORDER BY Anio, TipoActa

*/

-------------------------------------------------------------------------------------------------


SELECT TipoActa, DetalleTipoActa, DesCorta, [2016], [2015], [2014], [2013], [2012], [2011]
--INTO #curEstSitFin0111
--FROM (SELECT cCodSolCre,nNumEvaMes,Codigo,nMonSubCta1 FROM #curEstSitFin011 ) AS SourceTable
FROM ( SELECT  TipoActa, DetalleTipoActa, DesCorta, Anio,
		MontoDesembolsado  
		--SaldoCarteraVigente
		--SaldoCarteraAtrasada
		--CantidadCreditos
	   FROM #curLisSalPro03 ) AS SourceTable
PIVOT ( 
AVG(MontoDesembolsado)
--AVG(SaldoCarteraVigente)
--AVG(SaldoCarteraAtrasada)
--AVG(CantidadCreditos)
FOR Anio IN ([2016],[2015],[2014],[2013],[2012],[2011])) AS PivotTable
ORDER BY TipoActa

------------------------------------------------------------------------------------------------

/*
	
	DROP TABLE #curLisSalPro00
	DROP TABLE #curLisSalPro01
	DROP TABLE #curLisSalPro02
	DROP TABLE #curLisSalPro03	

*/
