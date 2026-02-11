
/*
	
	Información historica de los saldos por tipo de producto, subproducto y sector económico

*/

--01 CREDITOS DESEMBOLSADOS 2016 ENERO A JULIO


SET LANGUAGE spanish;

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij --, LEFT(CAST(dFecTipCam AS DATE),10)
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-08' -- LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij )


SELECT Anio =  YEAR(A.dFecDesCre) , Mes = MONTH(A.dFecDesCre) , NombreMes = DATENAME (MONTH , A.dFecDesCre) , 
	   A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, 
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
		TasaInteres =	A.nTasintCom,	
		InteresProgramado = A.nMonIntPro , InteresFechA = A.nMonIntFec , InteresPagado = A.nMonIntPag ,					
		DesembolsoSoles =	CASE A.cCodTipMon
								WHEN '1' THEN A.nMonCapDes
								WHEN '2' THEN @lnTipCambio * A.nMonCapDes
							END,
		FechaDesembolso =  LEFT(CAST(A.dFecDesCre AS DATE),10) ,
		PlazoCuotaEnDias = A.nNumDiaApr , CuotasAprobadas = A.nNumCuoApr , DiasGracia = A.nNumDiaGra ,
		PlazoTotalEnDias = ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra)	 , DiasdeMora = A.nDiaAtrCre , 													
		A.cCodUsuAna , A.cCodOficin	, B.cCondicCon , B.cCodLinCre , A.cCodSolCre

INTO #curCredDes00

FROM	[HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYMCREconven A			
			INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENMCreCli B
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')
	
ORDER BY A.cCodCtaCre , YEAR(A.dFecDesCre) , MONTH(A.dFecDesCre)


-- 02  CUADRANDO EL CIERRE

SELECT TOP 5 *
FROM #curCredDes00
WHERE nSaldoCapi > 0


SELECT	SaldoCapital = SUM(nSaldoCapi) , SaldoAtrasado =  SUM(nSaldoVen) + SUM(nSaldoJud)
FROM #curCredDes00
WHERE nSaldoCapi > 0

