		
-- Drop table #TmpSGN01
SET LANGUAGE spanish;

DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (SELECT nTipCambio = nTipCamFij
					FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.GENTTipCambio
					WHERE left(cast(dFecTipCam as date),10) ='2016-03-01')	

		
SELECT 
	Anio=DATENAME(year, left(cast(CRE.dFecDesCre as date),10))
	,Mes =DATENAME(month, left(cast(CRE.dFecDesCre as date),10))
	--Datos del Cliente	
	,ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri) as 'NroDocumento'
	,CLI.cCodCliente AS 'CodigoCliente'
	,CLIM.cNomCliente AS 'NombreCliente'	
	,CRE.cCodCtaCre AS 'CodigoCredito'
	,CRE.nMonCapDes as 'MontoDesembolso' 
	,CRE.nTasIntCom as 'TasaInteres'
	,CRE.nCosEfeAct as 'TasaCostoEfectivoAnual'
	,case CRE.cCodTipMon 
	 When '1' then 'SOLES'
	 WHEN '2' THEN 'DOLARES'
	 END as 'MONEDA'
	,CRE.nMonintPro as 'MontoInteresAprobado'
	,CRE.nMonintFec as 'MontoInteresAlaFecha'
	,CRE.nMonintPag as 'MontoInteresPagado'
	,SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) * CASE WHEN CRE.cCodTipMon = '2' 
						THEN @nTipCambio ELSE 1 END
						ELSE 0 END)		
	,SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
						THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
						THEN @nTipCambio ElSE 1 END
						ELSE 0 END)
	,SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2'
						THEN @nTipCambio ELSE 1 END
						ELSE 0 END)
	,EC.cDescriEst AS 'EstadoCredito'
	,left(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso'
	,ISNULL(left(cast(CRE.dFecCulCre as date),10),'') as 'FechaCulminacion'
	,CRE.nNumCuoApr as 'NroCuotasAprobadas'				
	,MontoDesembEnSoles = 
	case cre.cCodTipMon
	WHEN '1' THEN CRE.nMonCapDes
	WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
	END										
	,SaldoCapEnSoles = 
	case cre.cCodTipMon
	WHEN '1' THEN (CRE.nMonCapDes - CRE.nMonCapPag)
	WHEN '2' THEN @nTipCambio * (CRE.nMonCapDes - CRE.nMonCapPag)
	END							
	,case CRE.cCodPlazo				
	 when '1' then 'CORTO PLAZO'
	 when '2' then 'LARGO PLAZO'
	 END as 'Plazo'
	,CRE.cCodTipCre
	,STC.cDesTipCre AS 'TipoCredito'
	,STC.cDesSubTip AS 'SubTipoCredito'
	,CRE.cCodProduc
	,STC.cDesProCre AS 'ProductoCrediticio' 
	,CRE.cCodSubPro	
	,STC.cDesSubcRE AS 'SubProductoCrediticio'		
	,CRE.cCodOficin, O.cDesOficin AS 'NombreAgencia' , ZON.cAbrZona
	,CRE.cCodUsuAna AS 'CodigoAnalista' 
	,SP.cNomPerson AS 'NombreAnalista'
INTO #TmpSGN01
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYMCRECONVEN] CRE (NOLOCK)		
				INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GENMCRECLI] CLI 
						ON CLI.cCodCtaCre = CRE.cCodCtaCre
				INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
						ON CLIM.cCodCliente = CLI.cCodCliente
				INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYTEstCreCon] EC 
						ON EC.cEstCreCon = CRE.cEstCreCon
				inner JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[sipmpersonal] SP 
						ON SP.cCodPerson = CRE.cCodUsuAna
				INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GENTOficinas] O 
						ON O.cCodOficin = CRE.cCodOficin
				INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYTSUBTIPCRE] STC
						ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
						AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'	
				INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[Gentofizonas] GOZ
						ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
				INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GentZonas] ZON
						ON ZON.nCodZona = GOZ.nCodZona			
WHERE LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2016-02-01'
				--and left(cast(CRE.dFecDesCre as date),10) <= '2015-11-14'
		AND (CLI.cCodCliente  COLLATE SQL_Latin1_General_CP1_CI_AS						
					IN (SELECT CodCliente FROM RptCliDesertores))
			

/*

DROP TABLE #TmpSGN01

SELECT * FROM #TmpSGN01

SELECT * FROM RptCliDesertores

--------------------------------------------------

SELECT TOP 2 * FROM #TmpSGN01

SELECT TOP 2 * FROM RptCliDesertores

*/
-----------------------------------------

SELECT  cAbrZona, cCodOficin, NombreAgencia, 
		cCodTipCre, TipoCredito, 
		SaldoCarteraColocaciones =  SUM(SaldoCapital), SaldoCarteraAtrasada = SUM(SaldoVencido + SaldoJudicial),
		RatioMora = SUM(SaldoVencido + SaldoJudicial) / SUM(SaldoCapital),
		CantidadCreditos = COUNT(CodigoCredito),
		NumeroClientes =  COUNT (DISTINCT CodigoCliente),
		MontoDesembolsoSoles = SUM(MontoDesembEnSoles),
		MontoInteresAprobado =  SUM(MontoInteresAprobado), MontoInteresAlaFecha =  SUM(MontoInteresAlaFecha),
		MontoInteresPagado =  SUM(MontoInteresPagado)
INTO #TmpSGN02
FROM #TmpSGN01
GROUP BY cAbrZona, cCodOficin, NombreAgencia,
		 cCodTipCre, TipoCredito
ORDER BY cAbrZona, cCodOficin, TipoCredito

/*
	DROP TABLE #TmpSGN02
*/
----------------------------------------

/*

SELECT * --TOP 2 * 
FROM RptCliDesertores

-- (3,084 row(s) affected)

*/

SELECT 	Z.cAbrZona, B.cCodOficin, O.cDesOficin, A.Zona, A.Agencia,
		A.CodCliente, A.Cuenta, C.cCodTipCre, C.cDesTipCre 
INTO #curRptCliDesertores01
FROM RptCliDesertores A
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYMCRECONVEN] B
		ON B.cCodCtaCre COLLATE SQL_Latin1_General_CP1_CI_AS = A.Cuenta
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYTSUBTIPCRE] C				
		ON B.cCodTipCre = C.cCodTipCre AND B.cCodProduc = C.cCodProduc 
			AND B.cCodSubPro = C.cCodSubPro and C.lEstado = '1'	
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GENTOficinas] O 
		ON O.cCodOficin = B.cCodOficin			
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[Gentofizonas] G
		ON G.cCodOficin = O.cCodOficin and G.lEstZonOfi = '1'
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GentZonas] Z
		ON Z.nCodZona = G.nCodZona		
ORDER BY Z.cAbrZona, B.cCodOficin, O.cDesOficin	


/*
	SELECT * FROM #curRptCliDesertores01
*/

SELECT  cAbrZona, cCodOficin, cDesOficin, cCodTipCre, cDesTipCre,	
		NumeroClientes = COUNT(DISTINCT CodCliente), CantidadCreditos =  COUNT(Cuenta)
INTO #curRptCliDesertores02
FROM #curRptCliDesertores01 
GROUP BY cAbrZona, cCodOficin, cDesOficin, cCodTipCre, cDesTipCre
ORDER BY cAbrZona, cCodOficin, cDesOficin, cCodTipCre


---------------------------------------

/*

SELECT A.* 
FROM #TmpSGN02 A
WHERE A.cCodOficin IN (SELECT cCodOficin FROM #curRptCliDesertores02)

SELECT * FROM #curRptCliDesertores02

*/

SELECT  A.cAbrZona, --A.cCodOficin, 
		A.NombreAgencia, --A.cCodTipCre, 
		A.TipoCredito, NumeroClientesRe = A.NumeroClientes, CantidadCreditosRe =  A.CantidadCreditos, 
		--B.cAbrZona, B.cCodOficin, B.cDesOficin, B.cCodTipCre, B.cDesTipCre, 
		NumeroClientesPo = B.NumeroClientes, CantidadCreditosPo = B.CantidadCreditos	
FROM #TmpSGN02 A
	LEFT JOIN #curRptCliDesertores02 B
		ON B.cCodOficin = A.cCodOficin AND B.cCodTipCre =  A.cCodTipCre
ORDER BY A.cAbrZona, A.cCodOficin, A.NombreAgencia, A.cCodTipCre, A.TipoCredito


--------------------------------------------------------------------------------------------

--AGRUPADOS POR ZONA
SELECT  A.cAbrZona, --A.cCodOficin, 
		--A.NombreAgencia, --A.cCodTipCre, 
		A.TipoCredito, NumeroClientesRe = SUM(A.NumeroClientes), CantidadCreditosRe =  SUM(A.CantidadCreditos), 
		--B.cAbrZona, B.cCodOficin, B.cDesOficin, B.cCodTipCre, B.cDesTipCre, 
		NumeroClientesPo = SUM(B.NumeroClientes), CantidadCreditosPo = SUM(B.CantidadCreditos)	
FROM #TmpSGN02 A
	LEFT JOIN #curRptCliDesertores02 B
		ON B.cCodOficin = A.cCodOficin AND B.cCodTipCre =  A.cCodTipCre
GROUP BY A.cAbrZona, A.TipoCredito
ORDER BY A.cAbrZona, --A.cCodOficin, --A.NombreAgencia, 
		 A.TipoCredito
 
--------------------------------------------------------------------------------------------------------------------

--INSTITUCIONAL

SELECT  --A.cAbrZona, --A.cCodOficin, 
		--A.NombreAgencia, --A.cCodTipCre, 
		A.TipoCredito, NumeroClientesRe = SUM(A.NumeroClientes), CantidadCreditosRe =  SUM(A.CantidadCreditos), 
		--B.cAbrZona, B.cCodOficin, B.cDesOficin, B.cCodTipCre, B.cDesTipCre, 
		NumeroClientesPo = SUM(B.NumeroClientes), CantidadCreditosPo = SUM(B.CantidadCreditos)	
FROM #TmpSGN02 A
	LEFT JOIN #curRptCliDesertores02 B
		ON B.cCodOficin = A.cCodOficin AND B.cCodTipCre =  A.cCodTipCre
GROUP BY A.TipoCredito
ORDER BY A.TipoCredito


/*
	DROP TABLE #TmpSGN01
	DROP TABLE #TmpSGN02
	DROP TABLE #curRptCliDesertores01
	DROP TABLE #curRptCliDesertores02

*/

--------------------------------------------------------------------------------------------------------------------
