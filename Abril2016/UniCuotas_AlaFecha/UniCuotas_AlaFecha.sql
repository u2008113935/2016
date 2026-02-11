	/*
		CREDITOS UNICUOTA

		Se solicita data de los créditos unicuota con los siguientes campos:  
		POR PRODUCTOS SALDO VIGENTE SALDO VENCIDO RATIO DE MORA así  como 
		la PARTICIPACIÓN DEL SALDO DE CRÉDITOS UNICUOTA SOBRE LA CARTERA 
		TOTAL A LA FECHA


	*/
	

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij FROM GENTTipCambio WHERE left(cast(dFecTipCam as date),10) ='2016-03-01')		
	
	
SELECT A.cCodCtaCre, B.cCodCliente,A.cEstCreCon,A.cCodRefina, B.cCondicCon
					,MontoDesembolsoenSoles = 
						case A.cCodTipMon
						WHEN '1' THEN A.nMonCapDes
						WHEN '2' THEN @nTipCambio * A.nMonCapDes
						END,	
					nSaldoCapi = (CASE WHEN A.cEstCreCon IN ('F', 'H')
									THEN (A.nMonCapDes - A.nMonCapPag) * 
																	CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),
					nSaldoVig = (CASE WHEN A.cEstCreCon = 'F' AND A.cCodRefina = 'N'
									THEN A.nMonSalNor * CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),
					nSaldoVen = (CASE WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0
									THEN A.nMonSalVen * CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END),
					nSaldoJud = (CASE WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * 
																	CASE WHEN A.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),
					nSaldoRef = (CASE WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 
																	AND A.cCodRefina = 'S'
									THEN A.nMonSalNor	* CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)					
					,A.cCodTipCre, A.cCodProduc, A.cCodSubPro
					,FechaDesembolso = left(cast(A.dFecDesCre as date),10) 
					,PlazoCuotaEnDias = A.nNumDiaApr
					,CuotasAprobadas = A.nNumCuoApr
					,DiasGracia = A.nNumDiaGra
					,PlazoTotalEnDias = ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra)	
INTO #curCreConven
FROM KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')	AND A.nNumCuoApr = 1 AND cCodRefina = 'S'

CREATE NONCLUSTERED INDEX #curCreConven_cCodCtaCre_IXN ON #curCreConven(cCodCtaCre)	
CREATE NONCLUSTERED INDEX #curCreConven_cCodCliente_IXN ON #curCreConven(cCodCliente)	

/*

SELECT * FROM #curCreConven

DROP TABLE #curCreConven

*/


SELECT  CodigoCredito = A.cCodCtaCre, CodigoCliente = A.cCodCliente, NombreCliente = CLIM.cNomCliente,	
		EstadoCredito =  CASE A.cEstCreCon
		 WHEN 'G' THEN 'CANCELADO' 
		 ELSE D.cDesConCre
		 END,
		--A.cCodRefina, 
		A.MontoDesembolsoenSoles, SaldoCapital = A.nSaldoCapi, SaldoAtrasado = A.nSaldoVen + A.nSaldoJud,
		SaldoRefinanciado = A.nSaldoRef, RatioMora = ((A.nSaldoVen + A.nSaldoJud) / A.nSaldoCapi) ,
		--A.cCodTipCre, A.cCodSubPro, 
		Producto = B.cDesTipCre, SubProducto = B.cDesSubCre,
		A.FechaDesembolso, A.PlazoCuotaEnDias, A.CuotasAprobadas, A.DiasGracia, A.PlazoTotalEnDias
FROM #curCreConven A
	INNER JOIN [KPYTSUBTIPCRE] B
		ON A.cCodTipCre = B.cCodTipCre AND A.cCodProduc = B.cCodProduc 
			AND A.cCodSubPro = B.cCodSubPro and B.lEstado = '1'		
	INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.cCodCliente		
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon
WHERE A.nSaldoCapi > 0


----------------------------------------------------------------------------------------------------------------------

/*

SELECT	SaldoCapi =	SUM(nSaldoCapi), SaldoVig = SUM(nSaldoVig), SaldoVen = SUM(nSaldoVen), SaldoJud = SUM(nSaldoJud), 
		SaldoRef = SUM(nSaldoRef)
FROM #curCreConven A	 
WHERE A.nSaldoCapi > 0

		
Select
	A.cCodTipCre 
	, Producto = B.cDesTipCre
	, SaldoVigente = sum(A.nSaldoVig)
	, SaldoVencido = sum(A.nSaldoVen)
	, RatioMora = ((sum(A.nSaldoVen) + sum(A.nSaldoJud)) / sum(A.nSaldoCapi)) * 100
From #KPYMCreConven	A
	INNER JOIN [KPYTSUBTIPCRE] B
		ON A.cCodTipCre = B.cCodTipCre AND A.cCodProduc = B.cCodProduc 
			AND A.cCodSubPro = B.cCodSubPro and B.lEstado = '1'			
Where A.nSaldoCapi > 0
Group By  A.cCodTipCre,B.cDesTipCre


SELECT		SaldoCapi =	SUM(nSaldoCapi), SaldoVig = SUM(nSaldoVig), SaldoVen = SUM(nSaldoVen),
			SaldoJud = SUM(nSaldoJud), SaldoRef = SUM(nSaldoRef),
			RatioMora = ((sum(nSaldoVen) + sum(nSaldoJud)) / sum(nSaldoCapi)) * 100
FROM #KPYMCreConven01
WHERE nSaldoCapi > 0
GROUP BY GROUPING SETS((cCodTipCre),())	

*/