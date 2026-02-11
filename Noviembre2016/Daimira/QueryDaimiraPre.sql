

SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
				nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE left(cast(dFecTipCam as date),10) ='2016-11-01'				
				)

SELECT 	Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE),
		NombreMes =DATENAME(month, CRE.DFECDESCRE),											
		CRE.cCodCtaCre, CLI.cCodCliente AS 'CodigoCliente', CRE.cCodSolCre, CRE.cCodTipCre, CRE.cCodProduc,
		CRE.cCodSubPro,
		CASE cre.cCodTipMon
			WHEN '1' THEN 'SOLES'
			WHEN '2' THEN 'DOLARES'
			END AS 'Moneda',
		TipoCambio = @nTipCambio,
		MontoDesembolsoenSoles = 
			CASE cre.cCodTipMon
				WHEN '1' THEN CRE.nMonCapDes
				WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
			END,						
		nSaldoCapi = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
								THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
									* CASE WHEN CRE.cCodTipMon = '2' 
								THEN @nTipCambio ELSE 1 END
								ELSE 0 END),
		nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
								THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
								THEN @nTipCambio ElSE 1 END
								ELSE 0 END),
		nSaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
								* CASE WHEN CRE.cCodTipMon = '2'
								THEN @nTipCambio ELSE 1 END
								ELSE 0 END),	
		Interes =  CASE cre.cCodTipMon
								WHEN '1' THEN CRE.nMonIntPro
								WHEN '2' THEN CRE.nMonIntPro * @nTipCambio
					END, 				
		TEM = CRE.nTasintCom, PlazoCuotaEnDias = CRE.nNumDiaApr, CuotasAprobadas = CRE.nNumCuoApr,
		DiasGracia = CRE.nNumDiaGra, PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra),					
		CRE.cEstCreCon, DiasdeMora = CRE.nDiaAtrCre, LEFT(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso',										
		CRE.cCodUsuAna AS 'CodAsesorActual', CRE.cCodDesCre , CRE.cCodOficin			
INTO #curTab01		-- DROP TABLE #curTab01						
FROM [KPYMCRECONVEN] CRE (NOLOCK)
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre											
WHERE CRE.cCodCtaCre IN (

'107095101000113543',
'107018101005316900',
'107078101000587464',
'107055101001097626',
'107055101001096825',
'107066101000729328',
'107077101000244829',
'107102101000044276',
'107102101000048284',
'107102101000048082',
'107102101000054257',
'107063101000398648',
'107055101001128130',
'107066101000761736',
'107102101000055074',
'107102101000058245',
'107102101000056196',
'107102101000059676',
'107102101000060404',
'107102101000062468',
'107102101000062165',
'107102101000062367',
'107102101000064541',
'107102101000064440',
'107063101000409037',
'107077101000254810',
'107077101000277249',
'107077101000267006',
'107077101000269199',
'107077101000269503',
'107102101000068509',
'107102101000069556',
'107102101000070809',
'107102101000072813',
'107102101000073969',
'107102101000074219',
'107102101000074421',
'107102101000074118',
'107102101000074926',
'107066101000786864',
'107063101000418172',
'107063101000413167',
'107098101000060399',
'107098101000061330',
'107098101000071957',
'107016101003191163',
'107059101001466478',
'107098101000082244',
'107059101001288315',
'107010101005499932',
'107010101005504503',
'107010101005499730',
'107010101005483555',
'107030101000127002',
'107015101002278953',
'107015101002294765',
'107015101002303774',
'107010101005563754',
'107004101006993888',
'107004101007016564',
'107004101006995884',
'107004101006993686',
'107080101000241014',
'107090101000107759',
'107085101000147600',
'107085101000160017',
'107085101000149915',
'107085101000155091',
'107086101000057550',
'107086101000060330',
'107086101000061260',
'107086101000061462',
'107085101000174034',
'107085101000184722',
'107085101000183038',
'107087101000119813',
'107087101000125737',
'107087101000138989',
'107087101000130258',
'107087101000131229',
'107085101000192004'

) 		
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)


SELECT * 
INTO #curTab02		-- DROP TABLE #curTab02
FROM #curTab01
ORDER BY Anio , Mes


-- 02 

SELECT 	CRE.Anio , CRE.Mes 
		,CRE.NombreMes 	,CRE.CodigoCliente 	
		,CRE.cCodSolCre	 ,CRE.cCodCtaCre AS 'CodigoCredito'					
		,CRE.Moneda ,CRE.TipoCambio 	,CRE.MontoDesembolsoenSoles 						
		,CRE.nSaldoCapi  ,CRE.nSaldoVen  ,CRE.nSaldoJud  , CRE.Interes , CRE.TEM 
		,CRE.PlazoCuotaEnDias ,CRE.CuotasAprobadas
		,CRE.DiasGracia  ,CRE.PlazoTotalEnDias   		
		,CRE.DiasdeMora   ,CRE.FechaDesembolso, CRE.CodAsesorActual		
INTO #curTab03		-- DROP TABLE #curTab03
FROM #curTab02 CRE 				
ORDER BY CRE.Anio , CRE.Mes 


-- 03

SELECT  Anio = YEAR(B.dFecVenPag), Mes = MONTH (B.dFecVenPag), NombreMes = DATENAME(MONTH, B.dFecVenPag),
		A.cCodCtaCre, CodigoCliente = A.cCodCliente, NombreCliente = CLIM.cNomCliente, 
		cCodPlaPag, cNumCuoPla,  
		nDiaAtrCuo = CASE WHEN C.cEstCreCon = 'F' THEN  B.nDiaAtrCuo   
						  ELSE D.nDiaAtrIni + D.nNumDiaAtr   
					 END,  
		CapitalPagado = B.nMonCapPag, 
		InteresPagado = B.nMonIntPag, 
		MoraPagada = B.nMonMorPag, 
		GastoPagado = B.nMonGasPag,

		Cuotas = (B.nMonCapPag + B.nMonIntPag + B.nMonMorPag + B.nMonGasPag) ,
			
		cCodEstCuo,  dFecVenPag,  dFecPagCuo,  cEstCreCon,  
		DiasAtrasoPagos =	CASE WHEN C.cCodJudici = 'S' THEN 
												CASE WHEN B.cNumCuoPla = '001' THEN ISNULL(D.nDiaAtrIni,0) + ISNULL(D.nNumDiaAtr,0)
												ELSE B.nDiaVenCuo 
												END 
				ELSE B.nDiaVenCuo  
				END,
		T.CodigoCredito 
	
INTO #curPlanPagos00	-- DROP TABLE #curPlanPagos00
FROM GENMCRECLI  A  
	INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
		AND A.CCODULTPLA = B.CCODPLAPAG   	
	INNER JOIN KPYMCRECONVEN C  
		ON A.CCODCTACRE = C.CCODCTACRE    	
	LEFT JOIN KJUMCREJUDICI D  
		ON C.CCODCTACRE = D.CCODCTACRE   	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.cCodCliente
	INNER JOIN #curTab03 T
		ON T.CodigoCredito = A.CCODCTACRE

WHERE 
	--A.CCODCTACRE = '107051101001013856' AND	
	B.cCodEstPla <> 'X'
	AND B.cCodEstCuo = 'P'
	AND B.cCodClaCuo = 'NO'
	--AND C.cEstCreCon IN ('F','H')

ORDER BY A.cCodCtaCre, B.cCodPlaPag , B.cNumCuoPla


-- 04

-- SELECT * FROM #curPlanPagos00

SELECT  cCodCtaCre, CuotasPagadas = MAX(CAST(cNumCuoPla AS NUMERIC(14,0))) , 
		PromedioCuotaPagada =  CAST( AVG (Cuotas) AS NUMERIC(14,2)) , 
		CapitalPagado = SUM(CapitalPagado) ,  InteresPagado = SUM(InteresPagado) , MoraPagada = SUM(MoraPagada) , 
		GastoPagado = SUM(GastoPagado) ,
		PromDiasAtraso = AVG(CASE WHEN DiasAtrasoPagos < 0 THEN 0 ELSE DiasAtrasoPagos END) , 
		MaxDiaAtraso =  MAX(DiasAtrasoPagos) 

INTO #curPlanPagos01	-- DROP TABLE #curPlanPagos01
FROM #curPlanPagos00
GROUP BY cCodCtaCre


-- 05 PLAN PAGOS PENDIENTES

SELECT  Anio = YEAR(B.dFecVenPag), Mes = MONTH (B.dFecVenPag), NombreMes = DATENAME(MONTH, B.dFecVenPag),
		A.cCodCtaCre, CodigoCliente = A.cCodCliente, NombreCliente = CLIM.cNomCliente, 
		cCodPlaPag, cNumCuoPla,  
		nDiaAtrCuo = CASE WHEN C.cEstCreCon = 'F' THEN  B.nDiaAtrCuo   
						  ELSE D.nDiaAtrIni + D.nNumDiaAtr   
					 END,  
		CapitalAPagar = B.nMonCapPro, 
		InteresAPagar = B.nMonIntPro, 
		MoraAPagar = B.nMonMorPro, 
		GastoAPagar = B.nMonGasPro,

		Cuotas = (B.nMonCapPro + B.nMonIntFec + B.nMonMorPro + B.nMonGasPro) ,
			
		cCodEstCuo,  dFecVenPag,  dFecPagCuo,  cEstCreCon,  
		DiasAtrasoPagos =	CASE WHEN C.cCodJudici = 'S' THEN 
												CASE WHEN B.cNumCuoPla = '001' THEN ISNULL(D.nDiaAtrIni,0) + ISNULL(D.nNumDiaAtr,0)
												ELSE B.nDiaVenCuo 
												END 
				ELSE B.nDiaVenCuo  
				END,
		T.CodigoCredito 
	
INTO #curPlanPagosPend00	-- DROP TABLE #curPlanPagosPend00
FROM GENMCRECLI  A  
	INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
		AND A.CCODULTPLA = B.CCODPLAPAG   	
	INNER JOIN KPYMCRECONVEN C  
		ON A.CCODCTACRE = C.CCODCTACRE    	
	LEFT JOIN KJUMCREJUDICI D  
		ON C.CCODCTACRE = D.CCODCTACRE   	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.cCodCliente
	INNER JOIN #curTab03 T
		ON T.CodigoCredito = A.CCODCTACRE

WHERE 
	--A.CCODCTACRE = '107051101001013856' AND	
	B.cCodEstPla <> 'X'
	AND B.cCodEstCuo = 'E'
	AND B.cCodClaCuo = 'NO'
	--AND C.cEstCreCon IN ('F','H')

ORDER BY A.cCodCtaCre, B.cCodPlaPag , B.cNumCuoPla


SELECT  TOP 1
		cCodCtaCre, 
		NombreCliente,
		CuotaProxima = 	MIN(CAST(cNumCuoPla AS NUMERIC(14,0))) ,
		FechaProxima = MIN(LEFT(CAST(dFecVenPag AS DATE),10)) ,	
		CapitalAPagar = SUM(CapitalAPagar) ,  InteresAPagar = SUM(InteresAPagar) , MoraAPagar = SUM(MoraAPagar) , 
		GastoAPagar = SUM(GastoAPagar) ,
		DiasAtraso = (CASE WHEN DiasAtrasoPagos < 0 THEN 0 ELSE DiasAtrasoPagos END) 
	
INTO #curPlanPagosPend01	-- DROP TABLE #curPlanPagosPend01
FROM #curPlanPagosPend00
WHERE cNumCuoPla IN (SELECT MIN(CAST(cNumCuoPla AS NUMERIC(14,0))) FROM #curPlanPagosPend00)
GROUP BY cCodCtaCre , NombreCliente, DiasAtrasoPagos
ORDER BY cCodCtaCre

DELETE FROM #curPlanPagosPend01


--07  CURSOR

DECLARE @cCodCtaCre CHAR(18)			  		
			
DECLARE cCursor69 CURSOR FOR	
		
	SELECT DISTINCT cCodCtaCre FROM #curPlanPagosPend00 ORDER BY cCodCtaCre

OPEN cCursor69
FETCH cCursor69 INTO @cCodCtaCre
WHILE (@@FETCH_STATUS=0)
BEGIN	
	
	INSERT INTO #curPlanPagosPend01
	
	SELECT  
		cCodCtaCre, 
		NombreCliente,
		CuotaProxima = 	MIN(CAST(cNumCuoPla AS NUMERIC(14,0))) ,
		FechaProxima = MIN(LEFT(CAST(dFecVenPag AS DATE),10)) ,	
		CapitalAPagar = SUM(CapitalAPagar) ,  InteresAPagar = SUM(InteresAPagar) , MoraAPagar = SUM(MoraAPagar) , 
		GastoAPagar = SUM(GastoAPagar) ,
		DiasAtraso = (CASE WHEN DiasAtrasoPagos < 0 THEN 0 ELSE DiasAtrasoPagos END) 	
	FROM #curPlanPagosPend00
	WHERE cCodCtaCre = @cCodCtaCre
		AND cNumCuoPla IN (SELECT MIN(CAST(cNumCuoPla AS NUMERIC(14,0))) FROM #curPlanPagosPend00 WHERE cCodCtaCre = @cCodCtaCre )
	GROUP BY cCodCtaCre , NombreCliente, DiasAtrasoPagos
	ORDER BY cCodCtaCre
														

FETCH cCursor69 INTO @cCodCtaCre
END
CLOSE cCursor69
DEALLOCATE cCursor69


SELECT CodigoCredito, Cuentas = COUNT(CodigoCredito)
INTO #curCuentas	-- DROP TABLE #curCuentas
FROM #curTab03
GROUP BY CodigoCredito


SELECT  A.* ,
		B.Cuentas ,
		CuotasPagadas = ISNULL(C.CuotasPagadas,0), PromedioCuotaPagada = ISNULL(C.PromedioCuotaPagada,0), 
		CapitalPagado = ISNULL(C.CapitalPagado,0), InteresPagado = ISNULL(C.InteresPagado,0), 
		MoraPagada = ISNULL(C.MoraPagada,0), 
		GastoPagado = ISNULL(C.GastoPagado,0), PromDiasAtraso = ISNULL(C.PromDiasAtraso,0),
		MaxDiaAtraso = ISNULL(C.MaxDiaAtraso,0),
		CuotaProxima = ISNULL(D.CuotaProxima,0) , FechaProxima = ISNULL(D.FechaProxima,'') , 
		CapitalAPagar = ISNULL(D.CapitalAPagar,0) , InteresAPagar = ISNULL(D.InteresAPagar,0) , 
		MoraAPagar = ISNULL(D.MoraAPagar,0) , GastoAPagar = ISNULL(D.GastoAPagar,0) , 
		DiasAtraso = ISNULL(D.DiasAtraso,0) , D.NombreCliente
INTO #curTab04
FROM #curTab03 A
	LEFT JOIN #curCuentas B
		ON B.CodigoCredito = A.CodigoCredito
	LEFT JOIN #curPlanPagos01 C
		ON C.cCodCtaCre = A.CodigoCredito
	LEFT JOIN #curPlanPagosPend01 D
		ON D.cCodCtaCre = A.CodigoCredito
ORDER BY A.Anio	, A.Mes


-- SELECT * FROM #curTab04


SELECT  A.CodigoCliente, C.cCodSbs
INTO #curTab05		-- DROP TABLE #curTab05
FROM #curTab04 A	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = A.CodigoCliente

-- SELECT * FROM #curTab05

SELECT *
INTO #curCodigoSBS00
FROM #curTab05


DROP TABLE #curTab05
DROP TABLE #curTab01
DROP TABLE #curTab02
DROP TABLE #curTab03
DROP TABLE #curTab04
DROP TABLE #curCuentas
DROP TABLE #curPlanPagos01
DROP TABLE #curPlanPagosPend01	
DROP TABLE #curPlanPagos00
DROP TABLE #curPlanPagosPend00
DROP TABLE #curCodigoSBS00



-- SELECT * FROM #curCodigoSBS00

CREATE NONCLUSTERED INDEX #curCodigoSBS00_CCODSBS_IXN ON #curCodigoSBS00 (CCODSBS)

--SELECT TOP 5 * FROM HYO00401.CRICMACHYO.dbo.urirccmae
--SELECT TOP 5 * FROM HYO00401.CRICMACHYO.dbo.urirccsal


SELECT  -- B.CNUDOCI, 
		A.CCODSBS, A.CMESPRO, A.NCANENT, 
		A.CCLAFIN , B.CodigoCliente
INTO #curSBS00		-- DROP TABLE #curSBS00 
FROM HYO00401.CRICMACHYO.dbo.urirccmae A
	INNER JOIN #curCodigoSBS00 B
		ON B.cCodSbs COLLATE SQL_Latin1_General_CP1_CI_AS = A.CCODSBS
ORDER BY A.CCODSBS 

-- 1125

CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)

-- SELECT * FROM #curSBS00

SELECT DISTINCT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN, A.CodigoCliente
INTO #curSBS01		-- DROP TABLE #curSBS01
FROM #curSBS00 A


CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)


-- SELECT * FROM #curSBS01


SELECT  A.CodigoCliente, A.CCODSBS, A.CMESPRO, NumEnt = A.NCANENT, A.CCLAFIN, 
		Calif = CASE A.CCLAFIN 
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END												
INTO #curSBS04		-- DROP TABLE #curSBS04
FROM #curSBS01 A	
ORDER BY A.CCODSBS


SELECT  A.CodigoCredito, A.CodigoCliente, A.cCodSolCre, 
		NombreCliente = ISNULL(A.NombreCliente,C.cNomCliente),
		A.Moneda, A.TipoCambio, 
		A.MontoDesembolsoenSoles, A.nSaldoCapi, A.nSaldoVen, A.nSaldoJud, A.Interes, A.TEM, A.PlazoCuotaEnDias,
		A.CuotasAprobadas, A.DiasGracia, A.PlazoTotalEnDias, A.DiasdeMora, A.FechaDesembolso, A.CodAsesorActual,
		A.Cuentas, A.CuotasPagadas, A.PromedioCuotaPagada, A.CapitalPagado, A.InteresPagado, A.MoraPagada,
		A.GastoPagado, A.PromDiasAtraso, A.MaxDiaAtraso, A.CuotaProxima, A.FechaProxima, A.CapitalAPagar,
		A.InteresAPagar, A.MoraAPagar, A.GastoAPagar, A.DiasAtraso,
		B.CodigoCliente, B.CCODSBS, B.CMESPRO, B.NumEnt, B.CCLAFIN, Calif = ISNULL(B.Calif,'NO REGISTRA')
FROM #curTab04 A
	LEFT JOIN #curSBS04 B
		ON B.CodigoCliente =  A.CodigoCliente
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = A.CodigoCliente
--WHERE A.CodigoCliente = '107012653273'

/*
	
	107012653273
	107016023238

*/
-- SELECT * FROM #curSBS04


DROP TABLE #curCodigoSBS00
DROP TABLE #curSBS00
DROP TABLE #curSBS01
DROP TABLE #curSBS02
DROP TABLE #curSBS03
DROP TABLE #curSBS04

DROP TABLE #curSBSMesesAnteriores
DROP TABLE #curSBSMesesAnteriores01
DROP TABLE #curSBSMesesAnteriores02

