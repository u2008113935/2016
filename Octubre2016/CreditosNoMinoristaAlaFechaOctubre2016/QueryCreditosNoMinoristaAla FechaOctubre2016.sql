

/*

	favor solicito la Data de todos los Créditos Mediana, grande, corporativas e IFIS a nivel institucional de la 
	cartera crediticia de cada uno de los asesores,al cierre de Agosto por agencia y Zona. Con los siguientes campos: 
	- N° de clientes - Saldo capital por cliente - Fecha de vencimiento de cuota por cliente - Monto de cuota a vencer : 
	Saldo de Capital + Interes - Número de créditos desembolsados - Días de atraso de la última cuota a vencer


*/


SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
				nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE left(cast(dFecTipCam as date),10) ='2016-10-01'				
				)

SELECT 	Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
				,NombreMes =DATENAME(month, CRE.DFECDESCRE)											
				--Datos del credito	
				,CRE.cCodCtaCre
				,CLI.cCodCliente AS 'CodigoCliente'		
				,CRE.cCodSolCre		
				,CRE.cCodTipCre , CRE.cCodProduc , CRE.cCodSubPro
				,case cre.cCodTipMon
					when '1' then 'SOLES'
					when '2' then 'DOLARES'
					end AS 'Moneda'
				,TipoCambio = @nTipCambio
				,MontoDesembolsoenSoles = 
					case cre.cCodTipMon
					WHEN '1' THEN CRE.nMonCapDes
					WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
					END						
				,nSaldoCapi = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
									THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
										* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)
				,nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END)
				,nSaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)	
				,Interes =  CASE cre.cCodTipMon
								WHEN '1' THEN CRE.nMonIntPro
								WHEN '2' THEN CRE.nMonIntPro * @nTipCambio
							END 				
				,TEM = CRE.nTasintCom					
				,PlazoCuotaEnDias = CRE.nNumDiaApr
				,CuotasAprobadas = CRE.nNumCuoApr
				,DiasGracia = CRE.nNumDiaGra
				,PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)					
				,CRE.cEstCreCon				
				,DiasdeMora = CRE.nDiaAtrCre 														 
				,LEFT(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso'										
				,CRE.cCodUsuAna AS 'CodAsesorActual'
				,CRE.cCodDesCre , CRE.cCodOficin
			
INTO #curTab01		-- DROP TABLE #curTab01						

FROM [KPYMCRECONVEN] CRE (NOLOCK)
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre											
WHERE CRE.cEstCreCon IN ('F','H') 
		AND CRE.cCodTipCre IN ('05','06','07','08','09','10','11','12')		
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)


/*
	cCodTipCre	cDesTipCre
		02	CRÉDITOS A MICROEMPRESAS
		03	CONSUMO 
		04	HIPOTECARIOS PARA VIVIENDA
		05	BANCO MULTILATERAL DE DESA.
		06	SOBERANOS
		07	ENT. DEL SECTOR PUBLICO
		08	INTERMEDIARIOS DE VALORES
		09	EMP. DEL SISTEMA  FINANCIERO
		10	CORPORATIVO
		11	CRÉDITO A GRANDES EMPRESAS
		12	CRÉDITO A MEDIANAS EMPRESAS
		13	CRÉDITO A PEQUEÑA EMPRESAS

*/


SELECT * 
INTO #curTab02
FROM #curTab01
WHERE nSaldoCapi > 0
ORDER BY Anio , Mes
-- (336 row(s) affected)

/*

SELECT  cCodTipCre , SaldoCapi = SUM(nSaldoCapi) , CartAtrasada = SUM(nSaldoVen) + SUM (nSaldoJud) ,
		Cuenta = COUNT(DISTINCT (cCodCtaCre))		
FROM #curTab01
WHERE nSaldoCapi > 0
GROUP BY cCodTipCre


SELECT  cCodTipCre , SaldoCapi = SUM(nSaldoCapi) , CartAtrasada = SUM(nSaldoVen) + SUM (nSaldoJud) ,
		Cuenta = COUNT(DISTINCT (cCodCtaCre))		
FROM #curTab01
WHERE nSaldoCapi > 0
GROUP BY cCodTipCre

*/

-- 02 

SELECT 	CRE.Anio , CRE.Mes 
		,CRE.NombreMes 	,CRE.CodigoCliente 	,CLIM.cNomCliente AS 'NombreCliente'				
				--Datos del credito	
		,CRE.cCodSolCre	 ,CRE.cCodCtaCre AS 'CodigoCredito'	,STC.cDesTipCre AS 'TipoCredito'
		,STC.cDesSubTip AS 'SubTipoCredito'	,STC.cDesProCre AS 'ProductoCrediticio' 			 
		,STC.cDesSubcRE AS 'SubProductoCrediticio' ,CRE.Moneda ,CRE.TipoCambio 	,CRE.MontoDesembolsoenSoles 						
		,CRE.nSaldoCapi  ,CRE.nSaldoVen  ,CRE.nSaldoJud  , CRE.Interes , CRE.TEM   ,CRE.PlazoCuotaEnDias ,CRE.CuotasAprobadas
		,CRE.DiasGracia  ,CRE.PlazoTotalEnDias   
		,EstadoCredito =
				 Case CRE.cEstCreCon
				 when 'G' then 'CANCELADO' 
				 ELSE D.cDesConCre
				 END
		,CRE.DiasdeMora   ,CRE.FechaDesembolso	,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')				
		,CRE.CodAsesorActual ,SP.cNomPerson AS 'NombreAsesorActual' ,Oficina = O.cDesOficin	 ,Zona = ZON.cDesZona
INTO #curTab03		-- DROP TABLE #curTab03
FROM #curTab02 CRE (NOLOCK)					
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre		
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	LEFT JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.CodAsesorActual	
	--condicion credito 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 		
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre											

ORDER BY CRE.Anio , CRE.Mes 


/*
	
	DROP TABLE #curTab01
	DROP TABLE #curTab02

*/

-- 

/*

SELECT * FROM #curTab03
WHERE CodigoCredito = '107051101001013856'

*/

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
	AND C.cEstCreCon IN ('F','H')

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
	AND C.cEstCreCon IN ('F','H')

ORDER BY A.cCodCtaCre, B.cCodPlaPag , B.cNumCuoPla

-- (10,917 row(s) affected)

/*

	SELECT *
	FROM KPYDPLANPAGCRE
	WHERE CCODCTACRE = '107051101001013856' 
		AND cCodEstPla <> 'X'
		AND cCodEstCuo = 'E'
		AND cCodClaCuo = 'NO'
	
*/


--06

/*

	Fecha de vencimiento de cuota por cliente - Monto de cuota a vencer : 
	Saldo de Capital + Interes - Número de créditos desembolsados - Días de atraso de la última cuota a vencer. 

*/

-- SELECT * FROM #curPlanPagosPend00

SELECT  TOP 1
		cCodCtaCre, CuotaProxima = 	MIN(CAST(cNumCuoPla AS NUMERIC(14,0))) ,
		FechaProxima = MIN(LEFT(CAST(dFecVenPag AS DATE),10)) ,	
		CapitalAPagar = SUM(CapitalAPagar) ,  InteresAPagar = SUM(InteresAPagar) , MoraAPagar = SUM(MoraAPagar) , 
		GastoAPagar = SUM(GastoAPagar) ,
		DiasAtraso = (CASE WHEN DiasAtrasoPagos < 0 THEN 0 ELSE DiasAtrasoPagos END) 
	
INTO #curPlanPagosPend01	-- DROP TABLE #curPlanPagosPend01
FROM #curPlanPagosPend00
WHERE cNumCuoPla IN (SELECT MIN(CAST(cNumCuoPla AS NUMERIC(14,0))) FROM #curPlanPagosPend00)
GROUP BY cCodCtaCre , DiasAtrasoPagos
ORDER BY cCodCtaCre

DELETE FROM #curPlanPagosPend01

-- SELECT * FROM #curPlanPagosPend01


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
		cCodCtaCre, CuotaProxima = 	MIN(CAST(cNumCuoPla AS NUMERIC(14,0))) ,
		FechaProxima = MIN(LEFT(CAST(dFecVenPag AS DATE),10)) ,	
		CapitalAPagar = SUM(CapitalAPagar) ,  InteresAPagar = SUM(InteresAPagar) , MoraAPagar = SUM(MoraAPagar) , 
		GastoAPagar = SUM(GastoAPagar) ,
		DiasAtraso = (CASE WHEN DiasAtrasoPagos < 0 THEN 0 ELSE DiasAtrasoPagos END) 	
	FROM #curPlanPagosPend00
	WHERE cCodCtaCre = @cCodCtaCre
		AND cNumCuoPla IN (SELECT MIN(CAST(cNumCuoPla AS NUMERIC(14,0))) FROM #curPlanPagosPend00 WHERE cCodCtaCre = @cCodCtaCre )
	GROUP BY cCodCtaCre , DiasAtrasoPagos
	ORDER BY cCodCtaCre
														

FETCH cCursor69 INTO @cCodCtaCre
END
CLOSE cCursor69
DEALLOCATE cCursor69


--08

/*

SELECT * FROM #curPlanPagosPend01
ORDER BY cCodCtaCre

SELECT * FROM #curPlanPagos01
ORDER BY cCodCtaCre

*/


SELECT CodigoCredito, Cuentas = COUNT(CodigoCredito)
INTO #curCuentas	-- DROP TABLE #curCuentas
FROM #curTab03
GROUP BY CodigoCredito


SELECT  A.* ,
		B.Cuentas ,
		CuotasPagadas = ISNULL(C.CuotasPagadas,0), PromedioCuotaPagada = ISNULL(C.PromedioCuotaPagada,0), 
		CapitalPagado = ISNULL(C.CapitalPagado,0), InteresPagado = ISNULL(C.InteresPagado,0), MoraPagada = ISNULL(C.MoraPagada,0), 
		GastoPagado = ISNULL(C.GastoPagado,0), PromDiasAtraso = ISNULL(C.PromDiasAtraso,0),
		MaxDiaAtraso = ISNULL(C.MaxDiaAtraso,0),
		D.CuotaProxima , D.FechaProxima , D.CapitalAPagar , D.InteresAPagar , D.MoraAPagar , D.GastoAPagar , D.DiasAtraso

FROM #curTab03 A
	LEFT JOIN #curCuentas B
		ON B.CodigoCredito = A.CodigoCredito
	LEFT JOIN #curPlanPagos01 C
		ON C.cCodCtaCre = A.CodigoCredito
	LEFT JOIN #curPlanPagosPend01 D
		ON D.cCodCtaCre = A.CodigoCredito
ORDER BY A.Anio	, A.Mes


-- 09

DROP TABLE #curTab01
DROP TABLE #curTab02
DROP TABLE #curTab03
DROP TABLE #curCuentas
DROP TABLE #curPlanPagos01
DROP TABLE #curPlanPagosPend01	


/*

SELECT *
FROM KPYDPLANPAGCRE  B  
WHERE B.CCODCTACRE = '107051101001013856'
		AND B.cCodEstPla <> 'X'		
		AND B.cCodEstCuo = 'P'
		AND B.cCodClaCuo = 'NO'

SELECT *
FROM KPYDPLANPAGCRE  B  
WHERE B.CCODCTACRE = '107051101001013856'
		AND B.cCodEstPla <> 'X'		
		AND B.cCodEstCuo = 'E'
		AND B.cCodClaCuo = 'NO'

*/
