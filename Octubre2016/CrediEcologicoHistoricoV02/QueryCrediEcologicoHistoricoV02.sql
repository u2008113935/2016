

/*

	Data histórica de todos los créditos otorgados del crediecologico  desde el año 2010 en:
	zona, agencia, asesor , cliente, monto desembolsado, saldo capital, tasa de interés, 
	tipo de crédito, estado del crédito, código del crédito, código del cliente, 
	producto, sub producto, etc.

*/

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij 
FROM dbo.GENTTipCambio
WHERE dFecTipCam  = '20181001' 
)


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
FROM	dbo.KPYMCREconven A
	INNER JOIN dbo.GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H','G')	

-- (2,022,763 row(s) affected)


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
--WHERE nSaldoCapi > 0

---- (2,022,763 row(s) affected)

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
INTO #curLisSalPro02		-- DROP TABLE #curLisSalPro02
FROM #curLisSalPro01 A
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
			AND A.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon	
	
	INNER JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = A.cCodDesCre	
			--AND D2.cTipCredit = A.cCodTipCre
			AND D2.lConEstado = 1	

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

--  (1,401,352 row(s) affected)


-- 04

/*
SELECT *
FROM #curLisSalPro02
*/

SELECT  D2.cCodDesCre , D2.cDescriDes , D2.cDesCorta , A.cCodCtaCre , A.cCodCliente , A.cCodSolCre	
INTO #KPYTDesCreCon01		-- DROP TABLE #KPYTDesCreCon01
FROM KPYTDesCreCon D2
	INNER JOIN #curLisSalPro02 A
		ON D2.cCodDesCre = A.cCodDesCre

-- 05


SELECT  --TOP 5 DET.*
		DET.cCodSolCre , DET.cCodTipDes , DET.nMonTipDes ,
		A.cCodDesCre , A.cDescriDes	 , A.cCodCtaCre	, A.cCodCliente	
INTO #KPYDTipDesCre01	-- DROP TABLE #KPYDTipDesCre01 
FROM KPYDTipDesCre DET
	INNER JOIN #KPYTDesCreCon01 A
		ON A.cCodSolCre = DET.cCodSolCre

--SELECT * FROM #KPYDTipDesCre01

-- 06

SELECT 	DD.cCodDesCre , DD.cCodTipDes , DD.cDesTipDes , DD.lEstTipDes ,
		A.cCodSolCre , A.nMonTipDes , A.cDescriDes , A.cCodCtaCre , A.cCodCliente
INTO #KPYTTipDesCre01	-- DROP TABLE #KPYTTipDesCre01
FROM KPYTTipDesCre DD
	INNER JOIN #KPYDTipDesCre01 A
		ON A.cCodTipDes = DD.cCodTipDes
--WHERE (DD.cDesTipDes LIKE '%WATER%'	OR DD.cDesTipDes LIKE '%ECOLOGICO%')
WHERE DD.cDesTipDes LIKE '%ECOLOGICO%'

-- 521

-- 07


/*
SELECT * FROM #curLisSalPro02 A

SELECT  A.cCodCtaCre , A.ccodsolcre , A.cCodDesCre , DET.cCodTipDes, DET.nMonTipDes
INTO #KPYDTipDesCre01  -- DROP TABLE #KPYDTipDesCre01
FROM KPYDTipDesCre DET     
	INNER JOIN #curLisSalPro02 A
		ON A.ccodsolcre = DET.ccodsolcre
--WHERE DET.cCodTipDes IN ('68','69','70','71','72','78','79','80','81','82')

-- (300,964 row(s) affected)
*/

-- 05

--SELECT  A.cCodCtaCre , A.ccodsolcre , A.cCodDesCre , A.cCodTipDes , A.nMonTipDes ,
--		D4.cDesTipDes
--INTO #KPYTTipDesCre01	-- DROP TABLE #KPYTTipDesCre01
--FROM KPYTTipDesCre D4	
--	INNER JOIN #KPYDTipDesCre01 A
--		ON A.cCodDesCre = D4.cCodDesCre		   
--			AND A.cCodTipDes = D4.cCodTipDes
--WHERE D4.lEstTipDes = 1	
--	AND (cDesTipDes LIKE '%ECOLOG%')  --OR cDesTipDes LIKE '%WATER%')
--ORDER BY 1,2
-- 100

/*
	SELECT  cCodCtaCre , ccodsolcre , nMonTipDes	, cDesTipDes
	FROM #KPYTTipDesCre01
*/
-- 270


--SELECT  DISTINCT cCodCtaCre , ccodsolcre , nMonTipDes	, cDesTipDes
--INTO #KPYTTipDesCre02	-- DROP TABLE #KPYTTipDesCre02
--FROM #KPYTTipDesCre01

-- 100
	
-- 06

SELECT  DISTINCT 
		Zona = ZON.cAbrZona , Oficina = O.cDesOficin , CodigoCliente = A.cCodCliente , CogidoCredito = A.cCodCtaCre ,
		A.TipoCredito , A.ProductoCredito , A.SubProductoCredito , Modalidad = ISNULL(M.cDesModCre,'NO REGISTRA') , 
		A.DestinoCredito , SubDestino = B.cDesTipDes , MontoCreEcolWaterCredit = B.nMonTipDes , A.DesembolsoSoles ,
		A.FechaDesembolso , A.Moneda , TEM = A.TasaInteres , A.InteresProgramado , A.InteresFechA , A.InteresPagado ,
		A.PlazoCuotaEnDias , A.CuotasAprobadas , A.DiasGracia , A.PlazoTotalEnDias , 
		Saldo = A.nSaldoCapi , SaldoRefinac = A.nSaldoRef , SaldoVigente = A.nSaldoVig, SaldoVencido = A.nSaldoVen , 
		SaldoJudicial = A.nSaldoJud	, A.EstadoCredito	
		--,A.*
INTO #curLisSalPro03	-- DROP TABLE #curLisSalPro03
FROM #curLisSalPro02 A	
	INNER JOIN #KPYTTipDesCre01 B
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

-- (521 row(s) affected)

-- 08


SET LANGUAGE spanish;

SELECT  Anio = YEAR(FechaDesembolso), Mes = MONTH(FechaDesembolso), Anio = DATENAME(MONTH,FechaDesembolso),
		* 		
FROM #curLisSalPro03
ORDER BY FechaDesembolso


/*

SELECT  * 		
FROM #curLisSalPro03
WHERE CogidoCredito = '107050101001170772'


SELECT  CogidoCredito, Cantidad =  COUNT(CogidoCredito) 		
FROM #curLisSalPro03
GROUP BY CogidoCredito
HAVING COUNT(CogidoCredito) > 1 		

*/

-- 100

	DROP TABLE #curLisSalPro	
	DROP TABLE #curLisSalPro01
	DROP TABLE #curLisSalPro02
	DROP TABLE #curLisSalPro03
	DROP TABLE #KPYTTipDesCre01
	DROP TABLE #KPYDTipDesCre01 
	DROP TABLE #KPYTDesCreCon01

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