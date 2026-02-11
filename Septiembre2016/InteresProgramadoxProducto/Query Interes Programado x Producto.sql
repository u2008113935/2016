

DECLARE		@lnTipCambio NUMERIC(14,4)					
		
SET @lnTipCambio = 
(SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10)  = '2016-08-01')						

--SET @lnTipCambio	= 3.3260 

SELECT A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, 
	   SaldoCap = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag)  								
						ELSE 0 
					 END),		
		SaldoVen = (CASE 
						WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen  								
						ELSE 0 
					END),
		SaldoJud = (CASE 
						WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen 								
						ELSE 0 
					END),	
	   InteresProgramado = A.nMonIntPro , InteresPagado = A.nMonIntPag ,
	   Moneda = CASE A.cCodTipMon 
					WHEN 1 THEN 'SOLES'
					WHEN 2 THEN 'DOLARES'
				END,	   
	   SaldoCapSoles = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),		
		SaldoVenSoles = (CASE 
						WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ElSE 1
								END
						ELSE 0 
					END),
		SaldoJudSoles = (CASE 
						WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1
								END
						ELSE 0 
					END),		
		cCodModCre = 'KPY', A.cCodTipCre, A.cCodProduc, A.cCodSubPro, 		
		TasaInteres =	A.nTasintCom,		
		InteresProgramadoSoles = CASE A.cCodTipMon 
									WHEN 1 THEN A.nMonIntPro 
									WHEN 2 THEN A.nMonIntPro * @lnTipCambio 
								 END ,		 
		InteresPagadoSoles = CASE A.cCodTipMon 
									WHEN 1 THEN A.nMonIntPag 
									WHEN 2 THEN A.nMonIntPag * @lnTipCambio 
								 END 	 				
INTO #curLisSalPro 
-- SELECT *
FROM	KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')		

UNION ALL							

SELECT cCodCtaCre = A.cCodCtaKpr, B.cCodCliente, cEstCreCon = A.cCodEstKpr, 
	   SaldoCap = (A.nMonSalAct * 1),	   
	   SaldoVen = (CASE 
						WHEN A.nDiaAtrCre > 30 THEN A.nMonSalAct * 1									
						  ELSE 0 
					 END),
	   SaldoJud  = 0 ,
	   InteresProgramado = A.nMonIntPro , InteresPagado = A.nMonIntPag ,
	   Moneda = CASE A.cCodTipMon 
					WHEN 1 THEN 'SOLES'
					WHEN 2 THEN 'DOLARES'
				END,	   
	   SaldoCapSoles = (A.nMonSalAct * CASE 
										WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
										ELSE 1 
								  END),	   
		SaldoVenSoles = (CASE 
						WHEN A.nDiaAtrCre > 30 THEN A.nMonSalAct * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1 
									END
						  ELSE 0 
					 END),
		SaldoJudSoles  = 0, cCodModCre = 'KPR', cCodTipCre='03', cCodProduc ='13', cCodSubPro='16',		
		TasaInteres =	A.nTasIntCom ,		
		InteresProgramadoSoles = CASE A.cCodTipMon 
									WHEN 1 THEN A.nMonIntPro 
									WHEN 2 THEN A.nMonIntPro * @lnTipCambio 
								 END ,		 
		InteresPagadoSoles = CASE A.cCodTipMon 
									WHEN 1 THEN A.nMonIntPag 
									WHEN 2 THEN A.nMonIntPag * @lnTipCambio 
								 END 	
--SELECT TOP 10 *	
FROM KPRMCrePrenda A 
	INNER JOIN GENMCreCli B 
		ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')


/*

SELECT * FROM #curLisSalPro
-- (277,178 row(s) affected)

	DROP TABLE #curLisSalPro
	DROP TABLE #curLisSalPro01

*/


/*
SELECT * 
FROM #curLisSalPro
WHERE SaldoCap > 0
-- (276,417 row(s) affected)
*/

SELECT 
		A.cCodTipCre, A.cCodProduc, A.cCodSubPro , 		
		SaldoCap = SUM(A.SaldoCap), SaldoVen = SUM(A.SaldoVen) , SaldoJud = SUM(A.SaldoJud),
		InteresProgramado = SUM(A.InteresProgramado) , InteresPagado = SUM(A.InteresPagado),
		A.Moneda, 
		SaldoCapSoles = SUM(A.SaldoCapSoles) , SaldoVenSoles =  SUM(A.SaldoVenSoles) , SaldoJudSoles = SUM(A.SaldoJudSoles) ,
		InteresProgramadoSoles = SUM(A.InteresProgramadoSoles) , InteresPagadoSoles = SUM(A.InteresPagadoSoles)
INTO #curLisSalPro01
FROM #curLisSalPro A	
WHERE A.SaldoCap > 0
GROUP BY A.cCodTipCre, A.cCodProduc, A.cCodSubPro, A.Moneda
ORDER BY A.cCodTipCre, A.cCodProduc, A.cCodSubPro, A.Moneda

-- (66 row(s) affected)


SELECT 
		P.cDesTipCre AS 'TipoCredito' , P.cDesSubTip AS 'SubTipoCredito' , P.cDesProCre AS 'ProductoCrediticio' , 			 
		P.cDesSubcRE AS 'SubProductoCrediticio' ,
		A.*
FROM #curLisSalPro01 A
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'
ORDER BY A.cCodTipCre, A.cCodProduc, A.cCodSubPro, A.Moneda
