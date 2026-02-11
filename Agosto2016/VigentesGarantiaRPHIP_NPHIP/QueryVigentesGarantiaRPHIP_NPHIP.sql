

/*
	
	POR FAVOR SOLICITO LA RELACIÓN DE TODOS LOS CRÉDITOS VIGENTES 
	CON GARANTÍA REAL: - RPHIP - NPHIP CON LOS CAMPOS: 
	N° DE CUENTA TIPO DE CRÉDITO MONTO PLAZO AGENCIA ASESOR FECHA DE DESEMBOLSO 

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
		A.cCodUsuAna , A.cCodOficin	, B.cCondicCon , B.cCodLinCre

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
	A.cCodUsuKpr , A.cCodOficin	, B.cCondicCon , B.cCodLinCre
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


/*

	LA RELACIÓN DE TODOS LOS CRÉDITOS VIGENTES CON GARANTÍA REAL: - RPHIP - NPHIP CON LOS CAMPOS: 
	N° DE CUENTA, NOMBRE DE CLIENTE, TIPO DE CRÉDITO, MONTO, PLAZO, AGENCIA, ZONA, ESTADO, CALIFICACIÓN, 
	ASESOR, FECHA DE DESEMBOLSO

*/

SELECT  
	A.Anio, A.NombreMes, A.cCodCtaCre, A.cCodCliente, C.cNomCliente , CodSBSCliente = C.cCodSbs , 
	A.nSaldoCapi, A.nSaldoVig, A.nSaldoVen, A.nSaldoJud,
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
	A.cCodUsuAna, AsesorNegocios = SP.cNomPerson, A.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona	
	, A.cCodLinCre , G.cCodGarCli, 	G.cCodTipGar , 
	CodGarante = B.cCodCliente , NombreGarante = BB.cNomCliente , CodSBSGarante = BB.cCodSbs

INTO #curCredDes02
FROM #curCredDes01 A
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = A.cCodCliente		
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
		
	INNER JOIN KPYDGarLinCre G     
		ON G.cCodLinCre = A.cCodLinCre
	INNER JOIN CMACHYOCLI..CLIMGARCLIENTE B			   
		ON G.CCODCLIENTE = B.CCODCLIENTE    
			AND G.CCODGARCLI = B.CCODGARCLI 	
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMCLIENTES] BB 
		ON BB.cCodCliente = B.cCodCliente	 		

WHERE G.cCodEstGar = 'A'
	AND G.cCodTipGar IN ('RPHIP', 'NPHIP')
ORDER BY A.FechaDesembolso

-- (5,801 row(s) affected)

-- CALIFICACION SBS

SELECT  *
FROM #curCredDes02



SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		-- DROP TABLE #curSBS00		
FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curCredDes02 B
		ON B.CodSBSCliente = A.CCODSBS
--WHERE --A.NCANENT >= 7
	--A.CCODSBS = '0031846692'
ORDER BY A.CCODSBS 


CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)


SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		
FROM #curSBS00 A
-- 5,032

CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)


SELECT *
FROM #curSBS01


SELECT  A.CCODSBS, A.CMESPRO, NumEnt = A.NCANENT, A.CCLAFIN, 
		Calif = CASE A.CCLAFIN 
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END 											 	
		
INTO #curSBS04	
FROM #curSBS01 A
	INNER JOIN #curSBS01 B
		ON B.CCODSBS = A.CCODSBS
ORDER BY A.CCODSBS , A.NCANENT 

-- FINAL

-- SELECT * FROM #curSBS04

SELECT  
		A.Anio, A.NombreMes, A.cCodCtaCre, A.cCodCliente, A.cNomCliente, A.CodSBSCliente,
		NumEntidades = B.NumEnt , CalificacionSBS = B.Calif ,
		A.nSaldoCapi, A.nSaldoVig, A.nSaldoVen, A.nSaldoJud, A.nSaldoRef, A.TipoCredito, A.ProductoCredito, A.SubProductoCredito,
		A.TasaInteres, A.InteresProgramado, A.InteresFechA, A.InteresPagado, A.DesembolsoSoles, A.FechaDesembolso, 
		A.PlazoCuotaEnDias, A.CuotasAprobadas, A.DiasGracia, A.PlazoTotalEnDias, A.DiasdeMora, A.EstadoCredito, A.cCodUsuAna,
		A.AsesorNegocios, A.cCodOficin, A.Oficina, A.Zona, A.cCodLinCre, A.cCodGarCli, A.cCodTipGar, A.CodGarante, 
		A.NombreGarante -- A.CodSBSGarante

FROM #curCredDes02 A
	LEFT JOIN #curSBS04 B
		ON B.CCODSBS = A.CodSBSCliente
ORDER BY A.FechaDesembolso




DROP TABLE #curCredDes00
DROP TABLE #curCredDes01