
DECLARE		@lnTipCambio NUMERIC(14,4)					
	
SELECT @lnTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij 						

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
		Cadena = A.cCodTipCre + A.cCodProduc + A.cCodSubPro, TasaInteres =	A.nTasintCom,
		TEA	  	   = CAST( ROUND((POWER((( A.nTasintCom / 100 ) + 1 ), 12)-1) * 100 , 6)	 AS NUMERIC(14,4)),
		MontoDesembolsado = 				
			CASE A.cCodTipMon
				WHEN '1' THEN A.nMonCapDes  
				WHEN '2' THEN A.nMonCapDes * @lnTipCambio
			END
INTO #curLisSalPro 
FROM	KPYMCREconven A WITH(NOLOCK)
			INNER JOIN GENMCreCli B WITH(NOLOCK)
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
		nSaldoJud = 0, nSaldoRef = 0, cCodModCre = 'KPR', cCodTipCre='03', cCodProduc='13', cCodSubPro='16',
		Cadena = '031316',	TasaInteres =	A.nTasIntCom,  
		TEA	  	   = CAST( ROUND((POWER((( A.nTasIntCom / 100 ) + 1 ), 12)-1) * 100	, 6) AS NUMERIC(14,4)),									
		MontoDesembolsado = 
			CASE A.cCodTipMon
				WHEN '1' THEN A.nMonCreKpr
				WHEN '2' THEN @lnTipCambio * A.nMonCreKpr
			END	
FROM KPRMCrePrenda A WITH(NOLOCK)
		INNER JOIN GENMCreCli B WITH(NOLOCK)
			ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')
		
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCtaCre_IXN  ON #curLisSalPro(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCliente_IXN ON #curLisSalPro(cCodCliente)

-------------------------------------------------------------------


SELECT * FROM #curLisSalPro

SELECT	cCodTipCre, 
		MontoDesembolsado		= ISNULL(MontoDesembolsado,0),
		SaldoCarteraVigente		= ISNULL(nSaldoCapi,0),																
		SaldoCarteraAtrasada	= ISNULL(nSaldoVen + nSaldoJud,0)										
FROM #curLisSalPro
WHERE nSaldoCapi > 0 
ORDER BY MontoDesembolsado ASC

/*
	DROP TABLE #curLisSalPro
*/
