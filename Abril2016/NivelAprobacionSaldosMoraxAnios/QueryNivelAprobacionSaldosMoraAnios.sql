
SELECT Anio = YEAR(A.DFECPROCES), A.ccodctacre,  B.cCodLinCre, A.cCodOficin,
	   SaldoCapital = ((CASE 
							WHEN A.cEstCreCon IN ('F', 'H') THEN A.nmonsalcap * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN A.nTipCamFij
								ELSE 1 
								END
							ELSE 0 
							END)),
		SaldoVencido = ((CASE 
							WHEN A.CESTCRECON = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN A.nTipCamFij 
								ElSE 1
								END
							ELSE 0 
						END)),
		SaldoJudicial = ((CASE 
							WHEN A.CESTCRECON = 'H' THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN A.nTipCamFij 
								ELSE 1
								END
							ELSE 0 
						END)),		
	   TipoActa = ISNULL(N.cCodTipAct,'SN'), DetalleTipoActa = ISNULL(N.cDesTipAct,'SIN NIVEL'), DesCorta = ISNULL(N.cDesCorta, 'SIN NIVEL')
INTO #curSal00
FROM KPYHSALCARTOT A
	INNER JOIN GENMCRECLI B
		ON A.CCODCTACRE = B.CCODCTACRE		
	LEFT JOIN KPYMSolicitud S
		ON S.cCodLinCre = B.cCodLinCre
	LEFT JOIN KPYTTipActa N
		ON N.cCodTipAct = S.cCodTipAct  AND N.cCodOficin = A.cCodOficin AND N.lConEstado = 1	
WHERE A.DFECPROCES = '20131231' AND A.CESTCRECON IN ('F','H')
ORDER BY YEAR(A.DFECPROCES)


/*
SELECT CarteraColocaciones = SUM(SaldoCapital), CarteraAtrasada = SUM(SaldoVencido + SaldoJudicial)
FROM #curSal00

SELECT * FROM #curSal00
*/

/*
	
	SELECT TOP 10 * FROM KPYMSolicitud
	SELECT TOP 10 * FROM KPYHSALCARTOT 

*/


SELECT  TipoActa = ISNULL(TipoActa,'TT'), DetalleTipoActa =  ISNULL(DetalleTipoActa,'INSTITUCIONAL'), DesCorta =  ISNULL(DesCorta,'TT'), 
		SaldoCarteraColocaciones = SUM(SaldoCapital), SaldoCarteraAtrasada =  SUM(SaldoVencido + SaldoJudicial), 
		RatioMora = (SUM(SaldoVencido + SaldoJudicial) / SUM(SaldoCapital)) 
FROM #curSal00
GROUP BY GROUPING SETS  ((TipoActa, DetalleTipoActa, DesCorta),())
ORDER BY TipoActa --, DetalleTipoActa, DesCorta

/*
	DROP TABLE #curSal00	
*/