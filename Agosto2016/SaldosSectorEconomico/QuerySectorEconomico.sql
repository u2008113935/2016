
/*
	solicita información historica de los saldos por tipo de producto, subproducto y sector económico
*/


SET LANGUAGE spanish;

-- 01 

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
		A.cCodUsuAna , A.cCodOficin	, B.cCondicCon 

INTO #curCredDes00
--SELECT TOP 10 * 
FROM	[HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYMCREconven A			
			INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENMCreCli B
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')
	--AND A.dFecDesCre >= '20160101' 
--ORDER BY A.cCodCtaCre , YEAR(A.dFecDesCre) , MONTH(A.dFecDesCre)

UNION ALL					
		
SELECT 
	Anio =  YEAR(A.dFecCreKpr) , Mes = MONTH(A.dFecCreKpr) , NombreMes = DATENAME (MONTH , A.dFecCreKpr) , 
	cCodCtaCre = A.cCodCtaKpr, B.cCodCliente, cEstCreCon = A.cCodEstKpr, 
	nSaldoCapi = (A.nMonSalAct * CASE 
										WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
										ELSE 1 
								  END),
	 nSaldoVig = (CASE 
						WHEN A.nDiaAtrCre <= 30 THEN A.nMonSalAct * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
										ELSE 1 
									END
					   ELSE 0
					END),
	nSaldoVen = (CASE 
						WHEN A.nDiaAtrCre > 30 THEN A.nMonSalAct * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1 
									END
						  ELSE 0 
					 END),
	nSaldoJud  = 0, nSaldoRef = 0, cCodModCre = 'KPR', cCodTipCre='03', cCodProduc ='13', cCodSubPro='16',		
	TasaInteres =	A.nTasIntCom,  
	InteresProgramado = A.nTasIntKpr , InteresFechA = A.nTasIntKpr , InteresPagado = 0 ,					
	DesembolsoSoles =	CASE A.cCodTipMon
								WHEN '1' THEN A.nMonCreKpr
								WHEN '2' THEN @lnTipCambio * A.nMonCreKpr
							END,
	FechaDesembolso =  LEFT(CAST(A.dFecCreKpr AS DATE),10) ,
	PlazoCuotaEnDias = A.nDiaPlaKpr , CuotasAprobadas = (A.nDiaPlaKpr / 30) , DiasGracia = 0 ,
	PlazoTotalEnDias = ((A.nDiaPlaKpr * A.nDiaPlaKpr / 30) + 0)	 , DiasdeMora = A.nDiaAtrCre , 													
	A.cCodUsuKpr , A.cCodOficin	, B.cCondicCon 
--SELECT 	TOP 5 A.* 
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPRMCrePrenda A WITH(NOLOCK)
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENMCreCli B WITH(NOLOCK)
		ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')

-- (272,027 row(s) affected)

-- 02 

SELECT *
INTO #curCredDes01
FROM #curCredDes00
WHERE nSaldoCapi > 0

-- (271,278 row(s) affected)

-- 03

/*

SELECT  *
FROM #curCredDes01
-- (271,278 row(s) affected)

SELECT  SaldoCapital = SUM(nSaldoCapi) , SaldoAtrasado =  SUM(nSaldoVen) + SUM(nSaldoJud) , Cuenta =  COUNT(cCodCtaCre)		
FROM #curCredDes01

*/





SELECT  
	A.Anio, A.NombreMes, A.cCodCtaCre, A.cCodCliente, A.nSaldoCapi, A.nSaldoVig, A.nSaldoVen, A.nSaldoJud,
	A.nSaldoRef,  TipoCredito = P.cDesTipCre, ProductoCredito = P.cDesProCre, SubProductoCredito = P.cDesSubCre ,
	A.TasaInteres, A.InteresProgramado, A.InteresFechA, A.InteresPagado, A.DesembolsoSoles, A.FechaDesembolso, 
	PlazoCuotaEnDias = ISNULL(A.PlazoCuotaEnDias,0),
	CuotasAprobadas = ISNULL(A.CuotasAprobadas,0), DiasGracia = ISNULL(A.DiasGracia,0), 
	PlazoTotalEnDias = ISNULL(A.PlazoTotalEnDias,0), DiasdeMora = ISNULL(A.DiasdeMora,0), 
	EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,		
	A.cCodUsuAna, AsesorNegocios = SP.cNomPerson, A.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona	,
	cCodSecEco = ISNULL(CLIM.cCodSecEco,'X') , SectorEconomico = ISNULL(SE.cDesSecEco, 'NO REGISTRA')	    			

INTO #curCredDes02
FROM #curCredDes01 A
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND A.cCodSubPro = P.cCodSubPro AND P.lEstado = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna	
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon	
		
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.cCodCliente
		
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.DBO.gentsececon SE
		ON SE.cCodSecEco = CLIM.cCodSecEco			 		

ORDER BY A.FechaDesembolso

-- (271,278 row(s) affected)


SELECT  TipoCredito,	ProductoCredito, SubProductoCredito , cCodSecEco, SectorEconomico, 
		SaldoCapital = SUM(nSaldoCapi) , SaldoAtrasado =  SUM(nSaldoVen) + SUM(nSaldoJud) , Cuenta =  COUNT(cCodCtaCre)		
FROM #curCredDes02
GROUP BY TipoCredito,	ProductoCredito, SubProductoCredito , cCodSecEco, SectorEconomico






/*
SELECT *
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.DBO.gentsececon SE
*/

DROP TABLE #curCredDes00
DROP TABLE #curCredDes01
DROP TABLE #curCredDes02