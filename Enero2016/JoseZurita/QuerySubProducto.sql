
/*

Se requiere saldos de los siguientes sub productos

- Prestamito
- Credigas
- Solidario
- Credi Mujer

Los datos solicitado son: 

- Cod Cliente
- Cliente 
- Cuenta de crédito
- Saldo de crédito
- Días de mora
- Agencia
- Asesor 

al final :

Saldo de colaciones
saldod e mora
% mora

*/

DECLARE		@lnTipCambio NUMERIC(14,4)															
			
SET @lnTipCambio = 3.4110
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
		Codigo =  A.cCodTipCre + A.cCodProduc + A.cCodSubPro,
		A.nDiaAtrCre,  
		A.cCodUsuAna, A.cCodOficin									
INTO #curLisSalPro 
FROM	KPYMCREconven A
			INNER JOIN GENMCreCli B
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')		
		
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCtaCre_IXN  ON #curLisSalPro(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCliente_IXN ON #curLisSalPro(cCodCliente)

DROP TABLE #curLisSalPro



SELECT A.*, B.cDesTipCre, B.cDesSubTip, B.cDesProCre, B.cDesSubCre
INTO #curLisSalPro02
FROM #curLisSalPro A	
	INNER JOIN [KPYTSUBTIPCRE] B
		ON B.cCodTipCre = A.cCodTipCre AND B.cCodProduc = A.cCodProduc 
		AND B.cCodSubPro = A.cCodSubPro and B.lEstado = '1'		
WHERE nSaldoCapi > 0
		AND (B.cDesSubCre LIKE '%Prestamito%'
		OR B.cDesSubCre LIKE '%Credigas%'
		OR B.cDesSubCre LIKE '%Solidario%'
		OR B.cDesSubCre LIKE '%CREDImujer%')

-- (659 row(s) affected)

SELECT *
FROM #curLisSalPro02


SELECT  Codigo, TipoCredito = ISNULL(cDesTipCre,'INSTITUCIONAL'), 
		Producto = ISNULL(cDesProCre,'INSTITUCIONAL'), SubProducto = ISNULL(cDesSubCre,'INSTITUCIONAL'),
		SaldoColocaciones = SUM(nSaldoCapi),
		SaldoAtrasado    = SUM(nSaldoVen) + SUM(nSaldoJud),
		RatioMoraT = (SUM(nSaldoVen) + SUM(nSaldoJud)) / SUM(nSaldoCapi), 		
		Cuentas = COUNT(DISTINCT cCodCtaCre), Clientes = COUNT(DISTINCT (cCodCliente)) 
FROM #curLisSalPro02
GROUP BY GROUPING SETS((Codigo, cDesTipCre,	cDesProCre,	cDesSubCre),())	
ORDER BY Codigo


/*

SELECT STC.*
FROM [KPYTSUBTIPCRE] STC
WHERE STC.lEstado = '1'
	AND (cDesSubCre LIKE '%Prestamito%'
	OR cDesSubCre LIKE '%Credigas%'
	OR cDesSubCre LIKE '%Solidario%'
	OR cDesSubCre LIKE '%CREDImujer%')


DROP TABLE #curLisSalPro
DROP TABLE #curLisSalPro02

*/

