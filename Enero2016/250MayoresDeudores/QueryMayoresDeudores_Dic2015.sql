
/*
BUENAS NOCHES,
POR FAVOR SOLICITO LA DATA DE LOS 250 MAYORES DEUDORES DE LA CMAC HYO  AL 31.12.2015 CON LOS SIGUIENTES DATOS:
- NOMBRE DE CLIENTE - CÓDIGO - TIPO DE CRÉDITO - N° DE CRÉDITO - MONEDA - FECHA DE DESEMBOLSO 
- N° DE CUOTAS DEL CRÉDITO - CALIFICACIÓN INICIAL - CALIFICACIÓN DE RIESGOS  - CLAFICACIÓN FINAL ALINEADA
- N° DE CUOTAS PAGADAS - SALDO CAPITAL S/. - SALDO CAPITAL $ - TOTAL CAPITAL S/. 
- AGENCIA  - ANALISTA
*/

DECLARE		@lnTipCambio NUMERIC(14,4)																	
					
SET @lnTipCambio = 3.411
-- 3.411  DIC
-- 3.374  NOV 
-- 3.2850 OCT
-- 3.222  SET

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
		Cadena = A.cCodTipCre + A.cCodProduc + A.cCodSubPro	, A.cCodOficin, A.cCodTipMon, A.nNumCuoApr, 
		A.dFecDesCre , B.cCondicCon , A.cCodUsuAna	
INTO #curLisSalPro 
FROM	[HYO00409\HISTORICO].SOFCMACHYO_201512.dbo.KPYMCREconven A
			INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.dbo.GENMCreCli B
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
		Cadena = '031316' , A.cCodOficin, A.cCodTipMon, A.nNumRenKpr, A.dFecCreKpr, B.cCondicCon, A.cCodUsuKpr
FROM [HYO00409\HISTORICO].SOFCMACHYO_201512.dbo.KPRMCrePrenda A WITH(NOLOCK)
		INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.dbo.GENMCreCli B WITH(NOLOCK)
			ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')		

CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCtaCre_IXN  ON #curLisSalPro(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCliente_IXN ON #curLisSalPro(cCodCliente)

/*
	SELECT *
	FROM #curLisSalPro A
		
	DROP TABLE #curLisSalPro

*/

SELECT  TOP 250 
		A.cCodCliente, NombreCliente = C.cNomCliente, 
		A.cCodTipCre, TipoCredito = D.cDesTipCre, A.cCodCtaCre, 
		Moneda	=	
			CASE A.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
			END,
		FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10), NumeroCuotas =	A.nNumCuoApr, 				        
		CalificacionInicial = U.cdesquecari,
		CalificacionAlineada = U.cdesquecarf,
		CalificacionSBSRiesgos = U.cDesQueURI,
		CalificacionFinal = U.cdesquecarf,
		A.cCondicCon,
		EstadoCredito =
			CASE A.cEstCreCon
				WHEN 'G' THEN 'CANCELADO' 
				 ELSE F.cDesConCre
			END,
		SaldoCapitalSoles = A.nSaldoCapi,					
		SaldoCapitalDolares =
		CASE A.cCodTipMon
				WHEN '1' THEN A.nSaldoCapi / @lnTipCambio
				WHEN '2' THEN A.nSaldoCapi 
			END,
		A.cCodOficin, Oficina = O.cDesOficin, A.cCodUsuAna, NombreAsesor = P.cNomPerson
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
	INNER JOIN [HYO00410].SOFCMACHYO_RIESGOS.dbo.URIMDetCartera U
		ON U.cCodCtaCre = A.cCodCtaCre					
WHERE A.nSaldoCapi > 0  AND U.cCodFecMes = '201512'
ORDER BY  A.nSaldoCapi DESC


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
