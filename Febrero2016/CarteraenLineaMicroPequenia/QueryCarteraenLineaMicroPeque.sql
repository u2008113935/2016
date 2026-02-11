	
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
		TEA	  	   = CAST( ROUND((POWER((( A.nTasintCom / 100 ) + 1 ), 12)-1) * 100 , 6)	 AS NUMERIC(14,4))		
INTO #curLisSalPro00 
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
		TEA	  	   = CAST( ROUND((POWER((( A.nTasIntCom / 100 ) + 1 ), 12)-1) * 100	, 6) AS NUMERIC(14,4))									
FROM KPRMCrePrenda A WITH(NOLOCK)
		INNER JOIN GENMCreCli B WITH(NOLOCK)
			ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')
	
	
CREATE NONCLUSTERED INDEX #curLisSalPro00_cCodCtaCre_IXN  ON #curLisSalPro00(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro00_cCodCliente_IXN ON #curLisSalPro00(cCodCliente)


/*
CREATE TABLE #curDetProd (cCodTipCre CHAR(2), DescripCre CHAR(20), CodCoord CHAR(6), CodAnalista CHAR(6))
INSERT INTO #curDetProd VALUES ('02','MICROEMPRESAS','JCRIOL','FHUAMA')
INSERT INTO #curDetProd VALUES ('03','CONSUMO','JZURIT','')
INSERT INTO #curDetProd VALUES ('04','HIPOTECARIOS','WSANTI','DCERVA')
INSERT INTO #curDetProd VALUES ('09','EMP SIST FINAN','JPOMAP','JQUERE')
INSERT INTO #curDetProd VALUES ('12','MEDIANA EMPRESA','JPOMAP','JQUERE')
INSERT INTO #curDetProd VALUES ('13','PEQUEÑIA EMPRESA','JCRIOL','FHUAMA')
INSERT INTO #curDetProd VALUES ('LE','LEASING','BGUERR','')		
*/

SELECT cCodTipCre		=	ISNULL(A.cCodTipCre,'CO'),
	   cCodSubPro		=   ISNULL(A.cCodSubPro,'XX'),
	   cCodProduc		=   ISNULL(A.cCodProduc,'XY'),
	   nSaldoCv			=	SUM(A.nSaldoCapi),
	   nSaldoCa			=	SUM(A.nSaldoVen)	+	SUM(A.nSaldoJud),								  							
	   cCodCliente		=	COUNT (DISTINCT (A.cCodCliente)),							  
	   cCodCtaCre		=	COUNT (DISTINCT (A.cCodCtaCre))	   	   
INTO #curLisSalPro01
FROM #curLisSalPro00 A
WHERE A.nSaldoCapi > 0 AND A.cCodTipCre IN ('02','13')
GROUP BY GROUPING SETS((A.cCodTipCre, A.cCodProduc, A.cCodSubPro),())

---------------------------------------------------------------------

SELECT  A.cCodTipCre, A.cCodSubPro, A.cCodProduc, 
		D.cDesTipCre, D.cDesSubTip, D.cDesProCre,D.cDesSubCre,
		A.nSaldoCv, A.nSaldoCa, A.cCodCliente,
		A.cCodCtaCre
FROM #curLisSalPro01 A
	LEFT JOIN [KPYTSUBTIPCRE] D
		ON D.cCodTipCre = A.cCodTipCre AND D.cCodProduc = A.cCodProduc 
			AND D.cCodSubPro = A.cCodSubPro AND D.lEstado = '1'

/*
	DROP TABLE #curLisSalPro01
	DROP TABLE #curLisSalPro 
*/