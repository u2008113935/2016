

DECLARE		@lnTipCambio NUMERIC(14,4),			@lnTipCambioAnt NUMERIC(14,4),																
			@lnTotalCv NUMERIC(14,4),			@lnTotalCa NUMERIC(14,4),			
			@lnTotalCli NUMERIC(14,4),			@lnTotalCre NUMERIC(14,4),
			@lnRatioMora NUMERIC(14,4),			@lnClientes NUMERIC(14,4),
			@lnTap NUMERIC(14,4),				@lnCredProm NUMERIC(14,4),		
			@lnSalCapTot NUMERIC(14,4),			@lnSalCapMic NUMERIC(14,4),
			@lnSalCapPeq NUMERIC(14,4),			@lnSalCapCon NUMERIC(14,4),
			@lnSalCapMed NUMERIC(14,4),			@lnSalCapHip NUMERIC(14,4),
			@lnSalCapEsf NUMERIC(14,4),			@lnSalCapLea NUMERIC(14,4),
			
			@lnTotalCvA NUMERIC(14,4),			@lnTotalCaA NUMERIC(14,4),			
			@lnTotalCliA NUMERIC(14,4),			@lnTotalCreA NUMERIC(14,4),
			@lnRatioMoraA NUMERIC(14,4),		@lnClientesA NUMERIC(14,4),
			@lnCredPromA NUMERIC(14,4),		    @lnSalCapTotA NUMERIC(14,4),
			@lnSalCapMicA NUMERIC(14,4),		@lnSalCapPeqA NUMERIC(14,4),
			@lnSalCapConA NUMERIC(14,4),		@lnSalCapMedA NUMERIC(14,4),
			@lnSalCapHipA NUMERIC(14,4),		@lnSalCapEsfA NUMERIC(14,4),
			@lnSalCapLeaA NUMERIC(14,4)				
		
--/*
SET @lnTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10)  = '2016-09-01' )	

--*/
--SET @lnTipCambio	= 3.3260 

-- 3.3260 ABR 2016
-- 3.5240 MAR 2016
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
		Cadena = A.cCodTipCre + A.cCodProduc + A.cCodSubPro,
		TasaInteres =	A.nTasintCom,		
		TEA	  	   = CAST( ROUND((POWER((( A.nTasintCom / 100 ) + 1 ), 12)-1) * 100 , 6)	 AS NUMERIC(14,4))									
INTO #curLisSalPro 
--SELECT TOP 5 * 
FROM	KPYMCREconven A
			INNER JOIN GENMCreCli B
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')		
	AND A.cCodUsuAna = 'GAYALA'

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
		TasaInteres =	A.nTasIntCom,  
		TEA	  	   = CAST( ROUND((POWER((( A.nTasIntCom / 100 ) + 1 ), 12)-1) * 100	, 6) AS NUMERIC(14,4))									

FROM KPRMCrePrenda A WITH(NOLOCK)
		INNER JOIN GENMCreCli B WITH(NOLOCK)
			ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')
	AND A.cCodUsuKpr = 'GAYALA'
		
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCtaCre_IXN  ON #curLisSalPro(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCliente_IXN ON #curLisSalPro(cCodCliente)


SELECT 
	lnTotalCv	=	SUM(nSaldoCapi),
	lnTotalCa	=	SUM(nSaldoVen) + SUM(nSaldoJud),
	lnTotalCli	=	COUNT(DISTINCT (cCodCliente)),
	lnTotalCre	=	COUNT(DISTINCT (cCodCtaCre)),
	lnCredProm   =   SUM(nSaldoCapi) / COUNT(DISTINCT (cCodCliente)),
	lnRatioMora	=	(SUM(nSaldoVen) + SUM(nSaldoJud)) / SUM(nSaldoCapi)	   
FROM #curLisSalPro
WHERE nSaldoCapi > 0

