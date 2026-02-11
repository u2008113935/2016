
SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij FROM GENTTipCambio WHERE left(cast(dFecTipCam as date),10) ='2016-03-01')		
	
	
SELECT  A.cCodCtaCre, B.cCodCliente, B.cCodLinCre ,A.cEstCreCon, A.cCodRefina, B.cCondicCon
		,MontoDesembolsoenSoles = 
						case A.cCodTipMon
						WHEN '1' THEN A.nMonCapDes
						WHEN '2' THEN @nTipCambio * A.nMonCapDes
						END,	
		SaldoCapital = (CASE WHEN A.cEstCreCon IN ('F', 'H')
									THEN (A.nMonCapDes - A.nMonCapPag) * CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),		
		SaldoVencido = (CASE WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0
									THEN A.nMonSalVen * CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END),
		SaldoJudicial = (CASE WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * CASE WHEN A.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),
		SaldoRefinanciado = (CASE WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 AND A.cCodRefina = 'S'
									THEN A.nMonSalNor	* CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)					
		,A.cCodTipCre, A.cCodSubPro, Producto = C.cDesTipCre, SubProducto = C.cDesSubCre
		,FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10) ,PlazoCuotaEnDias = A.nNumDiaApr
		,CuotasAprobadas = A.nNumCuoApr, DiasGracia = A.nNumDiaGra
		,PlazoTotalEnDias = ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra) 
		,EstadoCredito =  CASE A.cEstCreCon
						  WHEN 'G' THEN 'CANCELADO' 
						  ELSE D.cDesConCre
		                  END
		,A.cCodOficin						
INTO #curCreConven
FROM KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre	
	INNER JOIN [KPYTSUBTIPCRE] C
		ON A.cCodTipCre = C.cCodTipCre AND A.cCodProduc = C.cCodProduc 
			AND A.cCodSubPro = C.cCodSubPro AND C.lEstado = '1'	
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon		
WHERE A.CESTCRECON IN ('F','H') AND C.cDesSubCre LIKE '%CREDI%RUEDAS%'


-- SELECT * FROM #curCreConven

CREATE NONCLUSTERED INDEX #curCreConven_cCodCtaCre_IXN ON #curCreConven(cCodCtaCre)	
CREATE NONCLUSTERED INDEX #curCreConven_cCodCliente_IXN ON #curCreConven(cCodCliente)	
CREATE NONCLUSTERED INDEX #curCreConven_cCodLinCre_IXN ON #curCreConven(cCodLinCre)


-- DROP TABLE #curCreConven

-- SELECT * FROM #curCreConven


SELECT  B.cCodCtaCre, B.cCodCliente, B.cCodLinCre, B.SaldoCapital, 
		CodigoGarantia = A.CCODGARCLI, CodCliente = A.CCODCLIENTE, 
		TipoGarantia = A.CCODTIPGAR, C.cdestipgar,
		B.cCodOficin , B.cCodTipCre	
INTO #curListGarant		
FROM KPYDGARLINCRE A
	INNER JOIN #curCreConven B
		ON B.cCodLinCre =	A.cCodLinCre
	INNER JOIN GENDGARANTIA C
		ON C.CCODgarant = A.CCODTIPGAR
WHERE A.cCodEstGar = 'A' AND B.SaldoCapital > 0 AND C.lconestado = '1'
ORDER BY B.cCodLinCre				

-- (4,353 row(s) affected)

-- DROP TABLE #curListGarant		

/*
SELECT TOP 5 * FROM #curCreConven
SELECT TOP 5 * FROM #curListGarant
*/

SELECT  A.cCodCtaCre, CodigoCliente = A.cCodCliente, A.cCodLinCre, A.cEstCreCon, A.cCodRefina, A.cCondicCon, 
		A.MontoDesembolsoenSoles, A.SaldoCapital, A.SaldoVencido, A.SaldoJudicial, A.SaldoRefinanciado, A.cCodTipCre, 
		A.cCodSubPro, A.Producto, A.SubProducto, A.FechaDesembolso, A.PlazoCuotaEnDias, A.CuotasAprobadas, A.DiasGracia, 
		A.PlazoTotalEnDias, A.EstadoCredito, A.cCodOficin,
		B.CodigoGarantia, TitularGarantia = B.CodCliente, B.TipoGarantia, B.cdestipgar
INTO #curCredGarant
FROM #curCreConven A
	INNER JOIN #curListGarant B
		ON B.cCodCtaCre = A.cCodCtaCre
WHERE A.SaldoCapital > 0
ORDER BY A.cCodCliente


/*
	SELECT * FROM #curCredGarant
*/

SELECT  cCodTipCre, Producto,  TipoGarantia, cdestipgar, SaldoCarteraColocaciones =  SUM(SaldoCapital), 
		SaldoCarteraAtrasada =  SUM(SaldoVencido + SaldoJudicial),
		RatioMora = SUM(SaldoVencido + SaldoJudicial) / SUM(SaldoCapital),
		NumeroCuentas = COUNT(cCodCtaCre), NumeroClientes = COUNT( DISTINCT CodigoCliente)
FROM #curCredGarant
GROUP BY cCodTipCre, Producto,  TipoGarantia, cdestipgar


SELECT  SaldoCarteraColocaciones =  SUM(SaldoCapital), SaldoCarteraAtrasada =  SUM(SaldoVencido + SaldoJudicial),
		RatioMora = SUM(SaldoVencido + SaldoJudicial) / SUM(SaldoCapital), 
		NumeroCuentas = COUNT(cCodCtaCre), NumeroClientes = COUNT( DISTINCT cCodCliente)
FROM #curCreConven
WHERE SaldoCapital > 0



/*
	DROP TABLE #curCreConven
	DROP TABLE #curListGarant
	DROP TABLE #curCredGarant

SELECT *
FROM KPYTSUBTIPCRE
WHERE lEstado = '1' AND cDesSubCre LIKE '%CREDI%RUEDAS%'
*/