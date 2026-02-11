
/*
	
	CLIENTES RECURRENTES QUE TENGAN CALIFICACION NORMAL EN EL SISTEMA LOS 6 ULTIMOS MESES Y 
	SEAN EXCLUSIVOS DE LA CAJA TITULAR Y CONYUGUE , POR FAVOR ES URGENTE , UNOS 10 CLIENTES NADA MAS 

*/

/*
	SELECT TOP 5 * FROM  CRICMACHYO.dbo.urirccmae
	SELECT TOP 5 * FROM  CRICMACHYO.dbo.urirccmae_1 
*/

-- 01

SET LANGUAGE spanish;

-- 01 

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij --, LEFT(CAST(dFecTipCam AS DATE),10)
FROM dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-08' -- LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij )


SELECT Anio =  YEAR(A.dFecDesCre) , Mes = MONTH(A.dFecDesCre) , NombreMes = DATENAME (MONTH , A.dFecDesCre) , 
	   A.cCodCtaCre, A.cEstCreCon, 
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
		
		/*
		IntCastigado = CASE A.cCodTipMon WHEN '1' THEN J.nMonSalInt WHEN '2' THEN J.nMonSalInt * @lnTipCambio END , 
		MoraCastigado = CASE A.cCodTipMon WHEN '1' THEN J.nMonSalMor WHEN '2' THEN J.nMonSalMor * @lnTipCambio END , 
		GastoCastigado = CASE A.cCodTipMon WHEN '1' THEN J.nMonSalGas WHEN '2' THEN J.nMonSalGas * @lnTipCambio END , 		
		*/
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
		A.cCodUsuAna , A.cCodOficin	, B.cCondicCon ,
		-- CLIENTE
		B.cCodCliente, CodSBSCli = C.cCodSbs , NroDocCli = C.cNroDocIde , C.cNomCliente ,
		-- CONYUGUE
		CodConyugue = B.cCodCliente, CodSBSCony = CC.cCodSbs , NroDocCony = CC.cNroDocIde , Conyugue = CC.cNomCliente

INTO #curCredDes00
--SELECT TOP 10 * 
FROM	KPYMCREconven A			
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre	
	
	INNER JOIN CMACHYOCLI.DBO.[CLIMCLIENTES] C
		ON C.cCodCliente = B.cCodCliente

	INNER JOIN CMACHYOCLI.dbo.CLIMPERNAT P					
		ON P.cCodCliente = C.cCodCliente
		AND P.cCodConyug IS NOT NULL	

	INNER JOIN CMACHYOCLI.DBO.[CLIMCLIENTES] CC
		ON CC.cCodCliente = P.cCodConyug
	
WHERE A.CESTCRECON IN ('F','H')
	AND CC.cCodSbs = '' OR CC.cCodSbs IS NULL

-- (80,326 row(s) affected)

/*

	SELECT  TOP 5 *
	FROM CMACHYOCLI.dbo.CLIMPERNAT P	
	WHERE 	P.cCodConyug IS NOT NULL		

*/

-- SELECT * FROM #curCredDes00

-- 02 SBS CLIENTES 

SELECT  TOP 100000
		A.CCODSBS , 
		CalSBSJulio2016 =  CASE A.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 		
		CalSBSJunio2016 = CASE B.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSMayo2016 = CASE C.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSAbril2016 = CASE D.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSMarzo2016 = CASE E.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSFebrero2016 = CASE F.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END 
 
INTO #curSBSCli		-- DROP TABLE #curSBSCli
FROM CRICMACHYO.dbo.urirccmae A		
	
	INNER JOIN CRICMACHYO.dbo.urirccmae_1 B
		ON B.CCODSBS = A.cCodSBS
	INNER JOIN CRICMACHYO.dbo.urirccmae_2 C
		ON C.CCODSBS = A.cCodSBS
	INNER JOIN CRICMACHYO.dbo.urirccmae_3 D
		ON D.CCODSBS = A.cCodSBS
	INNER JOIN CRICMACHYO.dbo.urirccmae_4 E
		ON E.CCODSBS = A.cCodSBS
	INNER JOIN CRICMACHYO.dbo.urirccmae_5 F
		ON F.CCODSBS = A.cCodSBS
	INNER JOIN #curCredDes00 T
		ON T.CodSBSCli =  A.cCodSBS

WHERE A.CCLAFIN = 0	 AND B.CCLAFIN = 0 AND C.CCLAFIN = 0 AND D.CCLAFIN = 0 AND E.CCLAFIN = 0 AND F.CCLAFIN = 0 
ORDER BY A.cCodSBS



-- 03 SBS CONYUGUES

SELECT  TOP 100000 
		A.CCODSBS , 
		CalSBSJulio2016 =  CASE A.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 		
		CalSBSJunio2016 = CASE B.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSMayo2016 = CASE C.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSAbril2016 = CASE D.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSMarzo2016 = CASE E.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSFebrero2016 = CASE F.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END 
 
INTO #curSBSCony
FROM CRICMACHYO.dbo.urirccmae A		
	
	INNER JOIN CRICMACHYO.dbo.urirccmae_1 B
		ON B.CCODSBS = A.cCodSBS
	INNER JOIN CRICMACHYO.dbo.urirccmae_2 C
		ON C.CCODSBS = A.cCodSBS
	INNER JOIN CRICMACHYO.dbo.urirccmae_3 D
		ON D.CCODSBS = A.cCodSBS
	INNER JOIN CRICMACHYO.dbo.urirccmae_4 E
		ON E.CCODSBS = A.cCodSBS
	INNER JOIN CRICMACHYO.dbo.urirccmae_5 F
		ON F.CCODSBS = A.cCodSBS
	INNER JOIN  #curCredDes00 T
		ON T.CodSBSCony =  A.cCodSBS
	INNER JOIN #curSBSCli CC
		ON CC.CCODSBS = A.CCODSBS

WHERE A.CCLAFIN = 0	 AND B.CCLAFIN = 0 AND C.CCLAFIN = 0 AND D.CCLAFIN = 0 AND E.CCLAFIN = 0 AND F.CCLAFIN = 0 
ORDER BY A.cCodSBS


-- 04

/*

SELECT * FROM #curSBSCli

SELECT * FROM #curSBSCony

*/

-- CLIENTES EXCLUSIVOS

SELECT  A.CCODSBS, A.CCODEMP, C.cNomIFI				
INTO #curClientes00
FROM CRICMACHYO.DBO.urirccsal A
	 INNER JOIN #curSBSCli B
		ON B.CCODSBS = A.CCODSBS
	INNER JOIN CRICMACHYO.DBO.URIRCCMIFI C
		ON C.cCodIFI = A.CCODEMP
WHERE LEFT(A.CCTACON,4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426','7215','7225')
	AND A.CCODEMP = '00107'
GROUP BY A.CCODSBS, A.CCODEMP,  C.cNomIFI				
ORDER BY A.CCODSBS


-- SELECT * FROM #curClientes00


SELECT  A.CCODSBS, A.CCODEMP, C.cNomIFI				
INTO #curCompartidos
FROM CRICMACHYO.DBO.urirccsal A
	 INNER JOIN #curClientes00 B
		ON B.CCODSBS = A.CCODSBS
	INNER JOIN CRICMACHYO.DBO.URIRCCMIFI C
		ON C.cCodIFI = A.CCODEMP
WHERE LEFT(A.CCTACON,4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426','7215','7225')
	AND A.CCODEMP != '00107'
GROUP BY A.CCODSBS, A.CCODEMP,  C.cNomIFI				
ORDER BY A.CCODSBS


-- CLIENTES EXCLUSIVOS

SELECT  A.CCODSBS , A.CCODEMP , A.cNomIFI
INTO #curExclCli
FROM #curClientes00 A
WHERE A.CCODSBS NOT IN (SELECT CCODSBS FROM #curCompartidos )
ORDER BY A.CCODSBS
		
 
 -- CONYUGUES 

SELECT  A.CCODSBS, A.CCODEMP, C.cNomIFI				
INTO #curConyugue00		-- DROP TABLE #curConyugue00
FROM CRICMACHYO.DBO.urirccsal A
	 INNER JOIN #curSBSCony B
		ON B.CCODSBS = A.CCODSBS
	INNER JOIN CRICMACHYO.DBO.URIRCCMIFI C
		ON C.cCodIFI = A.CCODEMP
WHERE LEFT(A.CCTACON,4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426','7215','7225')
	-- AND A.CCODEMP = '00107'
GROUP BY A.CCODSBS, A.CCODEMP,  C.cNomIFI				
ORDER BY A.CCODSBS


-- SELECT * FROM #curConyugue00


SELECT  A.CCODSBS, A.CCODEMP, C.cNomIFI				
INTO #curComConyugue	-- DROP TABLE #curComConyugue
FROM CRICMACHYO.DBO.urirccsal A
	 INNER JOIN #curConyugue00 B
		ON B.CCODSBS = A.CCODSBS
	INNER JOIN CRICMACHYO.DBO.URIRCCMIFI C
		ON C.cCodIFI = A.CCODEMP
WHERE LEFT(A.CCTACON,4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426','7215','7225')
	--AND A.CCODEMP != '00107'
GROUP BY A.CCODSBS, A.CCODEMP,  C.cNomIFI				
ORDER BY A.CCODSBS


-- CONYUGUES EXCLUSIVOS

SELECT  A.CCODSBS , A.CCODEMP , A.cNomIFI
INTO #curExclCony		-- DROP TABLE #curExclCony
FROM #curConyugue00 A
--WHERE A.CCODSBS NOT IN (SELECT CCODSBS FROM #curComConyugue )
ORDER BY A.CCODSBS


-- FINAL

SELECT  TOP 15
		A.cCodCliente, A.CodSBSCli, A.NroDocCli, A.cNomCliente, A.CodConyugue, A.CodSBSCony, A.NroDocCony, A.Conyugue
		--CodSBSCliente = C.CCODSBS, 
		--CodSBSConyugue = CO.CCODSBS
FROM #curCredDes00 A	
	LEFT JOIN #curExclCony CO
		ON CO.CCODSBS = A.CodSBSCony
	INNER JOIN #curExclCli C
		ON C.CCODSBS = A.CodSBSCli

GROUP BY A.cCodCliente, A.CodSBSCli, A.NroDocCli, A.cNomCliente, A.CodConyugue, A.CodSBSCony, A.NroDocCony, A.Conyugue
ORDER BY A.cCodCliente
	


/*

DROP TABLE #curCredDes00

DROP TABLE #curSBSCli
DROP TABLE #curSBSCony

DROP TABLE #curClientes00
DROP TABLE #curCompartidos

DROP TABLE #curExclCli

DROP TABLE #curConyugue00
DROP TABLE #curComConyugue

DROP TABLE #curExclCony

*/