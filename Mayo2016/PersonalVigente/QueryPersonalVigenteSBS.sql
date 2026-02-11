

SELECT * FROM TablaPersonalVigente	--  (1,268 row(s) affected)

SELECT cCodPerson, cNumDocIde
INTO #curUsuario
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] 
WHERE cNumDocIde COLLATE SQL_Latin1_General_CP1_CI_AS IN (SELECT DNI FROM TablaPersonalVigente)


CREATE NONCLUSTERED INDEX #curUsuario_cCodPerson_IXN ON #curUsuario(cCodPerson)

-- SELECT * FROM #curUsuario

-- DROP TABLE #curUsuario
--------------------------------------------------------------------------------------------
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM [HYO00409\HISTORICO].SOFCMACHYO_201604.DBO.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-04-01')	


SELECT 	CRE.cCodUsuAna, U.cNumDocIde
		,NroDeudoresCartera = COUNT(DISTINCT cCodCliente)						
		,SaldoCapital = SUM((CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END))
		,SaldoVigente = SUM((CASE 
						WHEN CRE.cEstCreCon = 'F' AND CRE.cCodRefina = 'N' THEN CRE.nMonSalNor * 
								CASE 
									WHEN CRE.cCodTipMon = '2' THEN @nTipCambio 
									ELSE 1 
								END
						ELSE 0 
					END))				
		,SaldoVencido = SUM((CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END))
		,SaldoJudicial = SUM((CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END))
		,SaldoRefinanciado = SUM((CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
										AND CRE.cCodRefina = 'S'
									THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END))
INTO #curTab02
FROM [HYO00409\HISTORICO].SOFCMACHYO_201603.DBO.[KPYMCRECONVEN] CRE 		
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201603.DBO.[GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre		
	LEFT JOIN #curUsuario U
		ON U.cCodPerson = CRE.cCodUsuAna	
WHERE CRE.cCodUsuAna COLLATE SQL_Latin1_General_CP1_CI_AS IN  (SELECT cCodPerson FROM #curUsuario)
GROUP BY CRE.cCodUsuAna, U.cNumDocIde



SELECT TOP 2 * FROM TablaPersonalVigente

SELECT TOP 2 * FROM #curTab02


SELECT  A.DNI, A.[APELLIDOS Y NOMBRES], A.[F# INGRESO], A.AREA, A.CARGO,
		NroDeudoresCartera =  ISNULL(B.NroDeudoresCartera,0), SaldoVigente = ISNULL(B.SaldoVigente,0), 
		SaldoRefinanciado = ISNULL(B.SaldoRefinanciado,0), SaldoVencido = ISNULL(B.SaldoVencido,0), 
		SaldoJudicial = ISNULL(B.SaldoJudicial,0), SaldoCapital = ISNULL(B.SaldoCapital,0),
		A.OFICINA
FROM TablaPersonalVigente A
	LEFT JOIN #curTab02 B
		ON B.cNumDocIde COLLATE SQL_Latin1_General_CP1_CI_AS = A.DNI
ORDER BY A.[APELLIDOS Y NOMBRES]



/*
	
	DROP TABLE #curTab02
	DROP TABLE #curUsuario

*/