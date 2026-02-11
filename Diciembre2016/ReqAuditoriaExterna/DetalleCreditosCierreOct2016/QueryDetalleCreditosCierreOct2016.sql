
SET LANGUAGE spanish;
		
DECLARE @lnTipCambio NUMERIC(14,4)

SET @lnTipCambio = (
					SELECT nTipCamFij
					FROM GENTTipCambio
					WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-11-01')	


SELECT A.cCodCtaCre, C.cCodSbs,
	   CodigoCliente = B.cCodCliente, NombreCliente = C.cNomCliente, PC.CdesCorta ,A.cEstCreCon, 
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
		TasaInteres =	A.nTasintCom , A.cCodTipMon,
		MontoDesembolso = A.nMonCapDes,
		Moneda = CASE A.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				  END, 				
		MontoDesembolsoSoles = 
					case A.cCodTipMon
					WHEN '1' THEN A.nMonCapDes
					WHEN '2' THEN @lnTipCambio * A.nMonCapDes
					END,		
		CuotasAprobadas = A.nNumCuoApr , DiasAtraso = A.nDiaAtrCre ,
		EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END

INTO #curLisSalPro		-- DROP TABLE #curLisSalPro

FROM	KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre	
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon	
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente
	LEFT JOIN GENTClaPersona PC
		ON PC.cCodClaPer = C.cCodClaPer AND PC.lConEstado = 1
WHERE A.CESTCRECON IN ('F','H')		

-- SELECT * FROM GENTClaPersona

UNION ALL							

SELECT  cCodCtaCre = A.cCodCtaKpr, 		
	   C.cCodSbs,
	   CodigoCliente = B.cCodCliente, NombreCliente = C.cNomCliente, PC.CdesCorta ,
	   cEstCreCon = A.cCodEstKpr, 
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
		TasaInteres =	A.nTasIntCom , A.cCodTipMon ,
		
		MontoDesembolso = A.nMonCreKpr,
		Moneda = CASE A.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				  END, 				
		MontoDesembolsoSoles = 
					case A.cCodTipMon
					WHEN '1' THEN A.nMonCreKpr
					WHEN '2' THEN @lnTipCambio * A.nMonCreKpr
					END,		
		CuotasAprobadas = A.nNumRenKpr , DiasAtraso = A.nDiaAtrCre ,
		EstadoCredito =
			 CASE A.cCodEstKpr
				WHEN 'G' THEN 'CANCELADO' 
				ELSE D.cDesEstKpr
			 END

FROM KPRMCrePrenda A WITH(NOLOCK)
	INNER JOIN GENMCreCli B WITH(NOLOCK)
		ON A.cCodCtaKpr = B.cCodCtaCre
	INNER JOIN KPRTEstCredito D
		ON D.cCodEstKpr = A.cCodEstKpr
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente
	LEFT JOIN GENTClaPersona PC
		ON PC.cCodClaPer = C.cCodClaPer AND PC.lConEstado = 1
WHERE A.cCodEstKpr IN ('A','D','G','H','R')


-- DROP TABLE #curLisSalPro

-- SELECT * FROM KPRTEstCredito


/*
SELECT  
		SaldoCapi    = SUM(nSaldoCapi) , 
		SaldoVencido = SUM(nSaldoVen) + SUM(nSaldoJud)
FROM #curLisSalPro
WHERE nSaldoCapi > 0
*/

CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCtaCre_IXN  ON #curLisSalPro(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro_CodigoCliente_IXN ON #curLisSalPro(CodigoCliente)
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodSbs_IXN ON #curLisSalPro(cCodSbs)


SELECT * FROM #curLisSalPro

--------------------------------------------------

/*
SELECT  cCodTipCre	, cDesTipCre		
FROM [KPYTSUBTIPCRE] 
WHERE lEstado = 1
GROUP BY cCodTipCre	, cDesTipCre		
*/

-- UNIENDO

SELECT  TOP 500 * 

INTO #curLisSalPro01

FROM #curLisSalPro
WHERE cCodTipCre = '02'

UNION ALL

SELECT  TOP 300 * 
FROM #curLisSalPro
WHERE cCodTipCre = '13'

UNION ALL

SELECT  TOP 300 * 
FROM #curLisSalPro
WHERE cCodTipCre = '03'

UNION ALL

SELECT  TOP 100 * 
FROM #curLisSalPro
WHERE cCodTipCre = '04'

UNION ALL

SELECT  TOP 50 * 
FROM #curLisSalPro
WHERE cCodTipCre = '12'

UNION ALL

SELECT  TOP 5 * 
FROM #curLisSalPro
WHERE cCodTipCre IN ('09','10','05','06','07','08','11')

--------------------------------------------------------------

-- SELECT * FROM #curLisSalPro01

CREATE NONCLUSTERED INDEX #curLisSalPro01_cCodCtaCre_IXN  ON #curLisSalPro01(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro01_CodigoCliente_IXN ON #curLisSalPro01(CodigoCliente)
CREATE NONCLUSTERED INDEX #curLisSalPro01_cCodSbs_IXN ON #curLisSalPro01(cCodSbs)

--------------------------------------------------------------

SELECT   A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		-- DROP TABLE #curSBS00 
FROM HYO00401.CRICMACHYO.dbo.urirccmae A
	INNER JOIN #curLisSalPro01 B
		ON B.cCodSbs = A.CCODSBS	
ORDER BY A.CCODSBS 


CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)


SELECT DISTINCT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		-- DROP TABLE #curSBS01
FROM #curSBS00 A

CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)

-- SELECT * FROM #curSBS01

SELECT  CodSBSCliente = A.CCODSBS, A.CMESPRO, NumEntCliente = A.NCANENT, CalifC = A.CCLAFIN, 
		CalifCliente = CASE A.CCLAFIN 
						WHEN 0 THEN 'NORMAL'					
						WHEN 1 THEN 'CPP'
						WHEN 2 THEN 'DEFICIENTE'
						WHEN 3 THEN 'DUDOSO'
						WHEN 4 THEN 'PERDIDA'
						WHEN 8 THEN 'NORMAL'
						ELSE 'NO REGISTRA' END 											 			
							
INTO #curSBS04		-- DROP TABLE #curSBS04
FROM #curSBS01 A
ORDER BY A.CCODSBS


CREATE NONCLUSTERED INDEX #curSBS04_CodSBSCliente_IXN ON #curSBS04 (CodSBSCliente)

/*
SELECT * FROM #curSBS04
SELECT * FROM #curLisSalPro01
*/

SELECT	
		A.cCodCtaCre, A.cCodSbs, A.CodigoCliente, A.NombreCliente, TipoPersona = A.CdesCorta ,
		A.nSaldoCapi, A.nSaldoVig, A.nSaldoVen, 
		A.nSaldoJud, A.nSaldoRef, STC.cDesTipCre AS 'TipoCredito', STC.cDesSubTip AS 'SubTipoCredito', 
		STC.cDesProCre AS 'ProductoCrediticio', STC.cDesSubcRE AS 'SubProductoCrediticio', 			
		A.TasaInteres, A.MontoDesembolso, A.Moneda , A.MontoDesembolsoSoles , A.CuotasAprobadas	, A.DiasAtraso, 
		A.EstadoCredito , NumEntCliente = ISNULL(B.NumEntCliente,0) , 
		CalifCliente = ISNULL(B.CalifCliente,'NO REGISTRA') 
INTO #curLisSalPro02	-- DROP TABLE #curLisSalPro01
FROM #curLisSalPro01 A
	LEFT JOIN #curSBS04 B
		ON B.CodSBSCliente =  A.cCodSbs
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
		AND A.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
WHERE A.nSaldoCapi > 0


/*
SELECT  
		SaldoCapi    = SUM(nSaldoCapi) , 
		SaldoVencido = SUM(nSaldoVen) + SUM(nSaldoJud)
FROM #curLisSalPro01
*/

-- SELECT * FROM #curLisSalPro01

CREATE NONCLUSTERED INDEX #curLisSalPro02_cCodCtaCre_IXN ON #curLisSalPro02 (cCodCtaCre)


SELECT  A.* , MontoProv = B.nMontoProvF
INTO #curLisSalPro03		-- DROP TABLE #curLisSalPro02
FROM #curLisSalPro02 A
	INNER JOIN HYO00426.SOFCMACHYO_RIESGOS.dbo.URIMDetCartera B
		ON B.cCodCtaCre = A.cCodCtaCre
WHERE B.cCodFecMes = '201610'

-- (285,483 row(s) affected)

CREATE NONCLUSTERED INDEX #curLisSalPro03_cCodCtaCre_IXN ON #curLisSalPro03 (cCodCtaCre)

-- SELECT * FROM #curLisSalPro03

-- 05 PLAN PAGOS PAGADOS

SELECT  Anio = YEAR(B.dFecVenPag), Mes = MONTH (B.dFecVenPag), NombreMes = DATENAME(MONTH, B.dFecVenPag),
		A.cCodCtaCre, cCodPlaPag, cNumCuoPla,  
		nDiaAtrCuo = CASE WHEN C.cEstCreCon = 'F' THEN  B.nDiaAtrCuo   
						  ELSE D.nDiaAtrIni + D.nNumDiaAtr   
					 END,  
		CapitalPagado = B.nMonCapPag, 
		InteresPagado = B.nMonIntPag, 
		MoraPagada = B.nMonMorPag, 
		GastoPagado = B.nMonGasPag,

		Cuotas = (B.nMonCapPag + B.nMonIntPag + B.nMonMorPag + B.nMonGasPag) ,			
		cCodEstCuo,  dFecVenPag,  dFecPagCuo,  cEstCreCon,  
		DiasAtrasoPagos =	CASE WHEN C.cCodJudici = 'S' THEN 
								CASE WHEN B.cNumCuoPla = '001' THEN ISNULL(D.nDiaAtrIni,0) + ISNULL(D.nNumDiaAtr,0)
								ELSE B.nDiaVenCuo 
								END 
				ELSE B.nDiaVenCuo  
				END		
	
INTO #curPlanPagos00	-- DROP TABLE #curPlanPagos00

FROM GENMCRECLI  A  
	INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
		AND A.CCODULTPLA = B.CCODPLAPAG   	
	INNER JOIN KPYMCRECONVEN C  
		ON A.CCODCTACRE = C.CCODCTACRE    	
	LEFT JOIN KJUMCREJUDICI D  
		ON C.CCODCTACRE = D.CCODCTACRE   		
	INNER JOIN #curLisSalPro03 T
		ON T.cCodCtaCre = A.CCODCTACRE

WHERE 	
	B.cCodEstPla <> 'X'
	AND B.cCodEstCuo = 'P'
	AND B.cCodClaCuo = 'NO'
ORDER BY A.cCodCtaCre, B.cCodPlaPag , B.cNumCuoPla

-- SELECT * FROM #curPlanPagos00
-- (1,787,652 row(s) affected)

CREATE NONCLUSTERED INDEX #curPlanPagos00_cCodCtaCre_IXN ON #curPlanPagos00 (cCodCtaCre)


SELECT  cCodCtaCre, CuotasPagadas = MAX(CAST(cNumCuoPla AS NUMERIC(14,0))) , 
		PromedioCuotaPagada =  CAST( AVG (Cuotas) AS NUMERIC(14,2)) , 
		CapitalPagado = SUM(CapitalPagado) ,  InteresPagado = SUM(InteresPagado) , MoraPagada = SUM(MoraPagada) , 
		GastoPagado = SUM(GastoPagado) ,
		PromDiasAtraso = AVG(CASE WHEN DiasAtrasoPagos < 0 THEN 0 ELSE DiasAtrasoPagos END) , 
		MaxDiaAtraso =  MAX(DiasAtrasoPagos) 

INTO #curPlanPagos01	-- DROP TABLE #curPlanPagos01
FROM #curPlanPagos00
GROUP BY cCodCtaCre

-- SELECT * FROM #curPlanPagos01
-- (240,505 row(s) affected)

CREATE NONCLUSTERED INDEX #curPlanPagos01_cCodCtaCre_IXN ON #curPlanPagos01 (cCodCtaCre)


-- PLAN DE PAGOS CON CONSOLIDADO

SELECT  		
		A.CodigoCliente, A.cCodCtaCre, A.cCodSbs , A.NombreCliente , A.TipoPersona , A.nSaldoCapi , A.nSaldoVig ,
		A.nSaldoVen	, A.nSaldoJud , A.nSaldoRef	, A.TipoCredito	, A.SubTipoCredito	, A.ProductoCrediticio ,
		A.SubProductoCrediticio	, A.TasaInteres	, A.MontoDesembolso	, A.Moneda	, A.MontoDesembolsoSoles , 
		A.CuotasAprobadas , A.DiasAtraso , A.EstadoCredito , CalificacionSBS = A.CalifCliente ,
		MontoProvision = A.MontoProv , CuotasPagadas = ISNULL(B.CuotasPagadas,0), 
		PromedioCuotaPagada = ISNULL(B.PromedioCuotaPagada,0)
FROM #curLisSalPro03 A
	LEFT JOIN #curPlanPagos01 B
		ON B.cCodCtaCre = A.cCodCtaCre



/*
SELECT cCodCtaCre, cCodCliente, nMontoProvF, cCodTipMon
FROM HYO00426.SOFCMACHYO_RIESGOS.dbo.URIMDetCartera
WHERE cCodFecMes = '201610'
*/