

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij --, LEFT(CAST(dFecTipCam AS DATE),10)
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-08' -- LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij )


SELECT A.cCodCtaCre, B.cCodCliente, A.cEstCreCon,
	   Moneda = CASE A.cCodTipMon 
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				END, 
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
		A.cCodTipCre, A.cCodProduc, A.cCodSubPro,  
		DesembolsoSoles =	CASE A.cCodTipMon
								WHEN '1' THEN A.nMonCapDes
								WHEN '2' THEN @lnTipCambio * A.nMonCapDes
							END,							
		TasaInteres =	A.nTasintCom,	
		InteresProgramado = A.nMonIntPro , InteresFechA = A.nMonIntFec , InteresPagado = A.nMonIntPag ,							
		FechaDesembolso =  LEFT(CAST(A.dFecDesCre AS DATE),10) ,
		PlazoCuotaEnDias = A.nNumDiaApr , CuotasAprobadas = A.nNumCuoApr , DiasGracia = A.nNumDiaGra ,
		PlazoTotalEnDias = ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra)	 , DiasdeMora = A.nDiaAtrCre , 		
		A.cCodUsuAna , A.cCodOficin	, B.cCondicCon , A.cCodSolCre , A.cCodDesCre
INTO #curLisSalPro 
FROM	[HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYMCREconven A
			INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENMCreCli B
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')	

-- (1,970,362 row(s) affected)


/*
	SELECT * FROM #curLisSalPro
	WHERE cCodCtaCre = '107050101001170772'

	DROP TABLE #curLisSalPro
	
	DROP TABLE #curLisSalPro02

*/

--02

SELECT *
INTO #curLisSalPro01
FROM #curLisSalPro
WHERE nSaldoCapi > 0

---- (270,048 row(s) affected)

--03

SELECT  A.* ,				
		TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre ,
		EstadoCredito =
		CASE A.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		END	,
		DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA') 
		--Destino = D4.cDesTipDes , 
		--D2.* ,--, D4.* --D3.* --
		--DET.*	
INTO #curLisSalPro02		
FROM #curLisSalPro01 A
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
			AND A.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon	
	
	INNER JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = A.cCodDesCre	
			AND D2.cTipCredit = A.cCodTipCre
			AND D2.lConEstado = 1
	
	--INNER JOIN KPYDSubTipDes D3
	--	ON D3.cCodSolCre = A.cCodSolCre
	--		AND D3.cCodDesCre = A.cCodDesCre
	--		AND D3.lConEstado = 1
		/*	
	INNER JOIN KPYTTipDesCre D4				   
		ON D4.cCodDesCre = A.cCodDesCre --D4.cCodTipDes  =   DET.cCodTipDes 
			AND  D4.lEstTipDes = 1						             				
		*/
	--INNER JOIN KPYDTipDesCre DET 						   
	--	ON DET.ccodsolcre = A.ccodsolcre --DET.cCodTipDes = D4.cCodTipDes
			
--WHERE 	
	--A.cCodCtaCre = '107050101001170772'
	--AND DET.cCodTipDes IN ('68','69','70','71','72','78','79','80','81','82')
ORDER BY A.cCodCtaCre

--  (1,281,686 row(s) affected)

-- 107050101001170772

-- 04

/*
SELECT *
FROM #curLisSalPro02
*/

SELECT  A.cCodCtaCre , A.ccodsolcre , A.cCodDesCre , DET.cCodTipDes, DET.nMonTipDes
INTO #KPYDTipDesCre01  -- DROP TABLE #KPYDTipDesCre01
FROM KPYDTipDesCre DET
	INNER JOIN #curLisSalPro02 A
		ON A.ccodsolcre = DET.ccodsolcre
--WHERE DET.cCodTipDes IN ('68','69','70','71','72','78','79','80','81','82')


-- 05

SELECT  A.cCodCtaCre , A.ccodsolcre , A.cCodDesCre , A.cCodTipDes , A.nMonTipDes ,
		D4.cDesTipDes
INTO #KPYTTipDesCre01	-- DROP TABLE #KPYTTipDesCre01
FROM KPYTTipDesCre D4	
	INNER JOIN #KPYDTipDesCre01 A
		ON A.cCodDesCre = D4.cCodDesCre		   
			AND A.cCodTipDes = D4.cCodTipDes
WHERE D4.lEstTipDes = 1	
	AND (cDesTipDes LIKE '%ECOLO%' OR cDesTipDes LIKE '%WATER%')
ORDER BY 1,2

/*
	SELECT  cCodCtaCre , ccodsolcre , nMonTipDes	, cDesTipDes
	FROM #KPYTTipDesCre01
*/
-- 270


SELECT  DISTINCT cCodCtaCre , ccodsolcre , nMonTipDes	, cDesTipDes
INTO #KPYTTipDesCre02	-- DROP TABLE #KPYTTipDesCre02
FROM #KPYTTipDesCre01

-- 269
	
-- 06

SELECT  Zona = ZON.cAbrZona , Oficina = O.cDesOficin , CodigoCliente = A.cCodCliente , CogidoCredito = A.cCodCtaCre ,
		A.TipoCredito , A.ProductoCredito , A.SubProductoCredito , Modalidad = ISNULL(M.cDesModCre,'NO REGISTRA') , 
		A.DestinoCredito , SubDestino = B.cDesTipDes , MontoCreEcolWaterCredit = B.nMonTipDes , A.DesembolsoSoles ,
		A.FechaDesembolso , A.Moneda , TEM = A.TasaInteres , A.InteresProgramado , A.InteresFechA , A.InteresPagado ,
		A.PlazoCuotaEnDias , A.CuotasAprobadas , A.DiasGracia , A.PlazoTotalEnDias , 
		Saldo = A.nSaldoCapi , SaldoRefinac = A.nSaldoRef , SaldoVigente = A.nSaldoVig, SaldoVencido = A.nSaldoVen , 
		SaldoJudicial = A.nSaldoJud	, A.EstadoCredito	
		--,A.*
FROM #curLisSalPro02 A	
	INNER JOIN #KPYTTipDesCre02 B
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN KPYMSOLICITUD So
		ON So.cCodSolCre = A.cCodSolCre
	LEFT JOIN KPYTModCredit M
		ON M.cCodModCre = So.cCodModCre AND M.lConEstado = 1
	INNER JOIN GENTOficinas O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = 1
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = 1
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
ORDER BY A.FechaDesembolso

-- 269

	DROP TABLE #curLisSalPro	
	DROP TABLE #curLisSalPro02
	DROP TABLE #KPYTTipDesCre02
	DROP TABLE #KPYTTipDesCre01
	DROP TABLE #KPYDTipDesCre01
	DROP TABLE #curLisSalPro01
	

/*

--
SELECT TOP 5 * FROM KPYDSubTipDes
SELECT  * FROM KPYTSolSubTipDes
--

SELECT cCodTipDes, * FROM KPYDSubTipDes
WHERE ccodsolcre = '0500016769'
	AND cCodTipDes = '78'

SELECT * FROM KPYDTipDesCre

SELECT DET.*
FROM KPYDTipDesCre DET 
WHERE DET.ccodsolcre = '0500016769'
	AND cCodTipDes = 78

SELECT cCodTipDes, * FROM KPYDSubTipDes
WHERE ccodsolcre = '0500016769'

--cCodTipDes

SELECT DD.cCodTipDes, DD.* FROM KPYTTipDesCre DD
WHERE (DD.cDesTipDes LIKE '%ECOLO%' OR DD.cDesTipDes LIKE '%WATER%')
	AND DD.lEstTipDes = 1

SELECT *
FROM KPYTDesCreCon D2 
WHERE D2.cCodDesCre IN ('4' , '5' , '14' , '15', '16')
	AND  lConEstado = 1

SELECT *
FROM KPYTTipDesCre DD	

--cCodTipDes

SELECT TOP 50 cCodTipDes, * FROM KPYDPorDesCre
SELECT cCodTipDes, * FROM KPYDProEcolog --NADA
SELECT cCodTipDes, * FROM KPYDSubTipDes --REVISANDO
SELECT cCodTipDes, * FROM KPYDTipDesCre --OK
SELECT cCodTipDes, * FROM KPYTTipDesCre --OK

--

SELECT cCodTipDes, * FROM KPYDSubTipDes
WHERE ccodsolcre = '0500016769'

SELECT *
FROM KPYDTipDesCre DET 						   
WHERE DET.ccodsolcre = '0500016769'

SELECT *
FROM KPYTTipDesCre DD				   
WHERE DD.cCodTipDes  IN ('19','19','14','14','78','78')   --DET.cCodTipDes 
	AND  DD.lEstTipDes = 1
	--AND cCodDesCre = '4'
	AND (DD.cDesTipDes LIKE '%ECOLO%' OR DD.cDesTipDes LIKE '%WATER%')
--ON DD.cCodTipDes  =   DET.cCodTipDes AND  DD.lEstTipDes = 1

SELECT * FROM KPYTTipDesCre DD				   
WHERE  DD.cDesTipDes LIKE '%ECOLO%'	
	AND lEstTipDes = 1

SELECT * FROM KPYDSubTipDes
WHERE cCodSolCre = '0020111386'

SELECT * FROM KPYTSolSubTipDes

*/