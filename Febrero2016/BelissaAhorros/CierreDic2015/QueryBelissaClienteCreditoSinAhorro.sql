DECLARE		@lnTipCambio NUMERIC(14,4)																	
			
SET @lnTipCambio = 3.411
-- 3.4110 ENE 2016
-- 3.411  DIC 2015
-- 3.374  NOV 2015 
-- 3.2850 OCT 2015
-- 3.222  SET 2015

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
		A.cCodOficin		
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
		A.cCodOficin		
FROM [HYO00409\HISTORICO].SOFCMACHYO_201512.dbo.KPRMCrePrenda A WITH(NOLOCK)
		INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.dbo.GENMCreCli B WITH(NOLOCK)
			ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')
		

CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCtaCre_IXN  ON #curLisSalPro(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCliente_IXN ON #curLisSalPro(cCodCliente)


SELECT  A.cCodTipPro, ProductoAhorro = B.cDesTipPro, 		
		Cuenta = A.cCodCuenta, CodigoCliente = A.cCodCliente, A.cCodEstCta, 		
		FechaApertura = LEFT(CAST(A.dFecApeCta AS DATE),10), 
		FechaCancelac = ISNULL(LEFT(CAST(A.dFecCanCta AS DATE),10),''), A.cCodOficin, 
		Oficina = O.cDesOficin
INTO #curListPasiva
FROM AHOMCUENTA A
	INNER JOIN AHOTTipProduc B
		ON A.cCodTipPro = B.cCodTipPro	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin 	
WHERE	A.cCodEstCta IN ('A','B','C','R') 
ORDER BY A.dFecApeCta, A.cCodCliente

-- (1,365,139 row(s) affected)

/*

SELECT A.*
FROM #curLisSalPro A
-- (245,174 row(s) affected)

SELECT * FROM #curListPasiva

*/

SELECT A.*
INTO #curLisSalPro01
FROM #curLisSalPro A
WHERE A.cCodCliente NOT IN (SELECT CodigoCliente FROM #curListPasiva) 		 

-- (123,928 row(s) affected)


SELECT A.cCodCliente, A.cCodOficin, Oficina = O.cDesOficin, Zona = G.cDesZona
INTO #curLisSalPro02
FROM #curLisSalPro01 A
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin 
	INNER JOIN [Gentofizonas] F
		ON F.cCodOficin = A.cCodOficin and F.lEstZonOfi = '1'
	INNER JOIN [GentZonas] G
		ON G.nCodZona = F.nCodZona
		

SELECT  Zona = ISNULL(Zona,'CO'), CodOficina = ISNULL(cCodOficin,'CO'), Oficina = ISNULL(Oficina,'CO'), 
		ClientesCreditosVigentesSinAhorro   = COUNT(DISTINCT (cCodCliente))
FROM #curLisSalPro02
GROUP BY GROUPING SETS((Zona, cCodOficin, Oficina),())
ORDER BY Zona, cCodOficin, Oficina


/*
	DROP TABLE #curLisSalPro
	DROP TABLE #curLisSalPro01
	DROP TABLE #curListPasiva

*/
