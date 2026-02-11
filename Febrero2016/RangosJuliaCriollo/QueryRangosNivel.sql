
SET LANGUAGE spanish;	
	
DECLARE		@lnTipCambio NUMERIC(14,4)					
	
SELECT @lnTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij 						

SELECT Anio= YEAR(A.DFECDESCRE), Mes = MONTH (A.DFECDESCRE),
	   NombreMes = DATENAME(MONTH, A.DFECDESCRE),	
	   A.cCodCtaCre, A.cCodSolCre ,B.cCodCliente, A.cEstCreCon, 
	   nSaldoCapi = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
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
		A.cCodTipCre, A.cCodProduc, A.cCodSubPro, 
		MontoDesembolsado = 				
			CASE A.cCodTipMon
				WHEN '1' THEN A.nMonCapDes  
				WHEN '2' THEN A.nMonCapDes * @lnTipCambio
			END,
		A.cCodOficin,
		FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10)
INTO #curLisSalPro00
FROM	KPYMCREconven A WITH(NOLOCK)
			INNER JOIN GENMCreCli B WITH(NOLOCK)
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H','I','G')	
	AND LEFT(CAST(A.dFecDesCre AS DATE),10) >= '2016-01-01'
	AND LEFT(CAST(A.dFecDesCre AS DATE),10) <= '2016-02-29'									
		

/*

DROP TABLE #curLisSalPro00

SELECT * FROM #curLisSalPro00 A
-- (249,996 row(s) affected)

SELECT * FROM KPYTTipActa

SELECT cCodTipAct, cDesTipAct, lConEstado
FROM KPYTTipActa
WHERE lConEstado = 1
GROUP BY cCodTipAct, cDesTipAct, lConEstado

*/

SELECT  A.Anio,	A.Mes,	A.NombreMes, A.FechaDesembolso,
		A.cCodCtaCre, A.cCodSolCre, A.cCodCliente, A.cEstCreCon, A.nSaldoCapi, A.nSaldoVen,
		A.nSaldoJud, A.cCodTipCre, A.cCodProduc, A.cCodSubPro, A.MontoDesembolsado, 
		A.cCodOficin,
		TipoActa = ISNULL(N.cCodTipAct,'SN'), 
		DetalleTipoActa = ISNULL(N.cDesTipAct,'SIN NIVEL'), 
		DesCorta = ISNULL(N.cDesCorta, 'SIN NIVEL')
INTO #curLisSalPro01
FROM #curLisSalPro00 A
	INNER JOIN KPYMSolicitud S
		ON S.cCodSolCre = A.cCodSolCre
	INNER JOIN KPYTTipActa N
		ON N.cCodTipAct = S.cCodTipAct 
		AND N.cCodOficin = A.cCodOficin
		AND N.lConEstado = 1


-- (249,990 row(s) affected)

/*
	DROP TABLE #curLisSalPro01
	
	SELECT * FROM #curLisSalPro01

	SELECT * FROM KPYTTipActa
	WHERE lConEstado = 1

*/

SELECT	Anio, Mes, NombreMes,
		TipoActa, DetalleTipoActa, DesCorta,
		MontoDesembolsado		= ISNULL(MontoDesembolsado,0),
		SaldoCarteraVigente		= ISNULL(nSaldoCapi,0),																
		SaldoCarteraAtrasada	= ISNULL(nSaldoVen + nSaldoJud,0),
		CodigCredito = cCodCtaCre		
FROM #curLisSalPro01
WHERE nSaldoCapi > 0 
ORDER BY TipoActa ASC


/*
	DROP TABLE #curLisSalPro01
	DROP TABLE #curLisSalPro00
*/
