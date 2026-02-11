
/*

*/

DECLARE	@lnTipCambio NUMERIC(14,4)																	
					
SET @lnTipCambio = 3.3720

SELECT  A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, A.cCodTipMon, MontoOtorgado = A.nMonCapDes,
		Moneda = CASE A.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END, 
		TipoCambio = @lnTipCambio,
		MontoOtorgadoSoles =	CASE A.cCodTipMon
									WHEN '1' THEN A.nMonCapDes
									WHEN '2' THEN @lnTipCambio * A.nMonCapDes
								END,			    
	    SaldoCapital = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),
		SaldoVigente = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.cCodRefina = 'N' THEN A.nMonSalNor * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					END),
		SaldoVencido = (CASE 
						WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ElSE 1
								END
						ELSE 0 
					END),
		SaldoJudicial = (CASE 
						WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1
								END
						ELSE 0 
					END),
		SaldoRefinanciado = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 AND A.cCodRefina = 'S' THEN A.nMonSalNor	* 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1
									END
						ELSE 0 
					 END),
		A.cCodTipCre, A.cCodProduc, A.cCodSubPro,  A.nNumCuoApr, DiasdeMora = A.nDiaAtrCre, 
		FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10), B.cCondicCon, A.cCodUsuAna, A.cCodOficin	
INTO #curLisSalPro		-- DROP TABLE #curLisSalPro
FROM KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')		


-- (265,977 row(s) affected)

CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCtaCre_IXN  ON #curLisSalPro(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCliente_IXN ON #curLisSalPro(cCodCliente)

/*

	SELECT * FROM #curLisSalPro
		
	DROP TABLE #curLisSalPro

*/

SELECT  TOP 50 
		A.cCodCliente, NombreCliente = C.cNomCliente, TipoCredito = D.cDesTipCre, SubTipoCredito = D.cDesSubTip, 
		ProductoCrediticio = D.cDesProCre, SubProductoCrediticio = D.cDesSubcRE,  														
		A.cCodCtaCre, A.cCodTipMon,
		A.MontoOtorgado, A.Moneda, A.TipoCambio, A.MontoOtorgadoSoles, A.SaldoCapital, A.SaldoVigente, A.SaldoVencido, 
		A.SaldoJudicial, A.SaldoRefinanciado, A.FechaDesembolso, CuotasAprobadas = A.nNumCuoApr, A.DiasdeMora,
		EstadoCredito =
			CASE A.cEstCreCon
				WHEN 'G' THEN 'CANCELADO' 
				 ELSE F.cDesConCre
			END,	
		S.cCodSecEco, ActividadEconomica = ISNULL(S.cDesSecEco,'No Registra'),	
		A.cCodUsuAna, NombreAsesor = P.cNomPerson, A.cCodOficin, Oficina = O.cDesOficin, 
		CalificInicial = U.cdesquecari, CalificAlineada = U.cdesquecarf, CalificSBSRiesgos = U.cDesQueURI, 
		CalificFinal = U.cdesquecarf, CodigoSBS = R.CCODSBS, CantEnt = R.NCANENT, 
		UltimaCalificSBS = CASE R.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'							
							ELSE 'NO REGISTRA' END 
FROM #curLisSalPro A	
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = A.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] D
		ON D.cCodTipCre = A.cCodTipCre AND D.cCodProduc = A.cCodProduc 
			AND D.cCodSubPro = A.cCodSubPro and D.lEstado = '1'
	LEFT JOIN KPYTEstCreCon E 
		ON E.cEstCreCon = A.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'	
	LEFT JOIN [KPYTConCredit] F
		ON F.cCondicCon = A.cCondicCon	
	INNER JOIN sipmpersonal P 
		ON P.cCodPerson = A.cCodUsuAna
	LEFT JOIN [HYO00410].SOFCMACHYO_RIESGOS.dbo.URIMDetCartera U
		ON U.cCodCtaCre = A.cCodCtaCre	
	LEFT JOIN HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae R
		ON R.cCodSbs = C.CCODSBS	
	LEFT JOIN gentsececon S
		ON S.cCodSecEco = C.cCodSecEco	
WHERE A.SaldoCapital > 0  AND U.cCodFecMes = '201605'
ORDER BY  A.SaldoCapital DESC


/*

SELECT --top 100
             cCodCtaCre,
             cdesquecari AS [calificacion inicial],
             cdesquecarf AS [calificacion alineada],
             cdesquecarf AS [calificacion final]
			 ,*
FROM [HYO00410].SOFCMACHYO_RIESGOS.dbo.URIMDetCartera
WHERE cCodFecMes = '201512'		AND  cCodCliente = '107020079441'

*/
