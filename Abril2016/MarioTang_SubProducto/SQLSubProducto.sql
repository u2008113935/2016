DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio	= 3.3260 

SELECT A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, A.cCodRefina,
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
		Cadena = A.cCodTipCre + A.cCodProduc + A.cCodSubPro		
INTO #curLisSalPro 
FROM	[HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.KPYMCREconven A
			INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.GENMCreCli B
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')		
UNION ALL							
SELECT cCodCtaCre = A.cCodCtaKpr, B.cCodCliente, cEstCreCon = A.cCodEstKpr, cCodRefina ='',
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
		Cadena = '031316'
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.KPRMCrePrenda A WITH(NOLOCK)
		INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.GENMCreCli B WITH(NOLOCK)
			ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')
		

CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCtaCre_IXN  ON #curLisSalPro(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCliente_IXN ON #curLisSalPro(cCodCliente)


SELECT *
FROM #curLisSalPro

SELECT	cCodTipCre = ISNULL(cCodTipCre,'CO'), cCodProduc = ISNULL(cCodProduc,'CO'), cCodSubPro = ISNULL(cCodSubPro,'CO'),				
		CartCol		= ISNULL(SUM(nSaldoCapi),0),																
		CartAtr		= ISNULL(SUM(nSaldoVen) + SUM(nSaldoJud),0),								
		NumCli		= ISNULL(COUNT (DISTINCT (cCodCliente)),0),								
		NumCre		= ISNULL(COUNT (DISTINCT (cCodCtaCre)),0)		
INTO #curLisSalPro00
FROM #curLisSalPro
WHERE nSaldoCapi > 0	
GROUP BY GROUPING SETS((cCodTipCre,cCodProduc, cCodSubPro),())	
ORDER BY cCodTipCre, cCodProduc, cCodSubPro	

--DROP TABLE #curLisSalPro00

SELECT  TipoCredito = STC.cDesTipCre ,SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre, 
		SubProductoCrediticio = STC.cDesSubcRE, A.CartCol, A.CartAtr, A.NumCli, A.NumCre, RatioMora = A.CartAtr / A.CartCol
FROM #curLisSalPro00 A
	LEFT JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc AND A.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
ORDER BY A.cCodTipCre, A.cCodProduc, A.cCodSubPro	

