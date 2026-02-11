

DECLARE @lnTipCambio NUMERIC(14,4)

SET @lnTipCambio = 
	(SELECT nTipCamFij
	 FROM GENTTipCambio
	 WHERE LEFT(CAST(dFecTipCam AS DATE),10)  = '2016-09-01') 						

	 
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
		Cadena = A.cCodTipCre + A.cCodProduc + A.cCodSubPro,
		TasaInteres =	A.nTasintCom
		
INTO #curLisSalPro 
FROM KPYMCREconven A
	INNER JOIN GENMCreCli B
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
		Cadena = '031316',
		TasaInteres =	A.nTasIntCom
		
FROM KPRMCrePrenda A WITH(NOLOCK)
	INNER JOIN GENMCreCli B WITH(NOLOCK)
		ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')

-- (277,178 row(s) affected)

-- 02

SELECT  *
FROM #curLisSalPro
WHERE nSaldoCapi > 0

-- (276,417 row(s) affected)

DROP TABLE #curLisSalPro