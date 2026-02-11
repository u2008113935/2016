

/*
	Buen día se solicita por favor información (DATA) de los CREDITOS de los meses de ENERO A 30 DE JUNIO. 
	1.Cantidad de Créditos Nuevo 
	2.Monto promedio de desembolso 
	3.Monto Promedio de Cuota 
	4. Plazo Promedio de los Créditos
	5.Monto Máximo de Desembolso 
	6.Plazo Máximo 
	7.Cuota Máxima 
	8.Edad Promedio de la Cartera y Composición de cartera por rangos de edad 
	9.Edad máxima de ingreso y permanencia

*/


SET LANGUAGE SPANISH;

DECLARE @nTipCambio MONEY				
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01')

SELECT  Anio= YEAR(A.DFECDESCRE), Mes = MONTH (A.DFECDESCRE), NombreMes = DATENAME(MONTH, A.DFECDESCRE),
		A.cCodCtaCre, FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10),
		SaldoCapital = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @nTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),				
		A.cCodTipCre , A.cCodProduc , A.cCodSubPro , A.cCodSolCre ,
		MontoDesembolsadoSoles =	CASE A.cCodTipMon
									WHEN '1' THEN A.nMonCapDes
									WHEN '2' THEN @nTipCambio * A.nMonCapDes
									END,
		CuotasAprobadas	= A.nNumCuoApr
INTO #curTab01		-- DROP TABLE #curTab01
FROM KPYMCRECONVEN A
WHERE 	A.cEstCreCon IN ('F','H')
	--AND LEFT(CAST(A.dFecDesCre AS DATE),10) >= '2016-01-01'
ORDER BY YEAR(A.DFECDESCRE), MONTH (A.DFECDESCRE), A.cCodCtaCre

/*
	SELECT * FROM #curTab01
	SELECT * FROM #curTab02

*/

SELECT  Anio, Mes, NombreMes, cCodCtaCre, FechaDesembolso, SaldoCapital, cCodTipCre, cCodProduc , cCodSubPro , cCodSolCre ,
		MontoDesembolsadoSoles , CuotasAprobadas		
INTO #curTab02	-- DROP TABLE #curTab02
FROM #curTab01
WHERE SaldoCapital > 0


-- AGREGANDO MAS COLUMNAS

SELECT  A.Anio, A.Mes, A.NombreMes, A.cCodCtaCre, A.FechaDesembolso, A.SaldoCapital, A.cCodTipCre, A.cCodSolCre,		
		ModalidadCredito = ISNULL(M.cDesModCre,'NO REGISTRA'), OperacionSolicitada = ISNULL(N.cDesMotSol,'NO REGISTRA'),
		TipoCredito = P.cDesTipCre , A.MontoDesembolsadoSoles , A.CuotasAprobadas
INTO #curTab03	-- DROP TABLE #curTab03
FROM #curTab02 A	
	INNER JOIN KPYMSOLICITUD So
		ON So.cCodSolCre = A.cCodSolCre
	LEFT JOIN KPYTModCredit M
		ON M.cCodModCre = So.cCodModCre AND M.lConEstado = 1
	LEFT JOIN KPYTMotSolici N
		ON N.cCodMotSol = So.cCodMotSol AND N.lConEstado = 1
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'	

WHERE A.Anio = 2016
	--N.cCodMotSol = 8	
ORDER BY A.Mes

/*
	
	SELECT * FROM #curTab03

	SELECT * FROM KPYTMotSolici
	WHERE lConEstado = 1

	SELECT * FROM KPYTModCredit
	WHERE lConEstado = 1

*/

-- 01

-- 01.Cantidad de Créditos Nuevo 

SELECT Anio, NombreMes, cCodTipCre ,TipoCredito, CreditosNuevos = COUNT(DISTINCT (cCodCtaCre))
FROM #curTab03
GROUP BY Anio, NombreMes, Mes, cCodTipCre,TipoCredito
ORDER BY Mes, cCodTipCre

-- 02

-- 2.Monto promedio de desembolso 

SELECT  Anio, NombreMes, cCodTipCre ,TipoCredito, PromedioDesembolsoSoles = AVG(MontoDesembolsadoSoles)		
FROM #curTab03
GROUP BY Anio, NombreMes, Mes, cCodTipCre,TipoCredito
ORDER BY Mes, cCodTipCre

-- 03

-- 03.Monto Promedio de Cuota 

-- DROP TABLE #curTab03

SELECT  Anio= YEAR(B.dFecVenPag), Mes = MONTH (B.dFecVenPag), NombreMes = DATENAME(MONTH, B.dFecVenPag),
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
		DIA =	CASE WHEN C.cCodJudici = 'S' THEN 
												CASE WHEN B.cNumCuoPla = '001' THEN ISNULL(D.nDiaAtrIni,0) + ISNULL(D.nNumDiaAtr,0)
												ELSE B.nDiaVenCuo 
												END 
				ELSE B.nDiaVenCuo  
				END,
		T.cCodTipCre , T.TipoCredito
	
INTO #curTab04	-- DROP TABLE #curTab04
FROM GENMCRECLI  A  
	INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
		AND A.CCODULTPLA = B.CCODPLAPAG   
	INNER JOIN KPYMCRECONVEN C  
		ON A.CCODCTACRE = C.CCODCTACRE    
	LEFT JOIN KJUMCREJUDICI D  
		ON C.CCODCTACRE = D.CCODCTACRE    	

	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.cCodCliente

	INNER JOIN #curTab03 T
		ON T.cCodCtaCre = A.CCODCTACRE

WHERE 
	--C.CCODCTACRE = '107002101010342031'--@ccodcred		
	B.cCodEstPla <> 'X'
	AND B.cCodEstCuo = 'P'
	AND B.cCodClaCuo = 'NO'
	AND C.cEstCreCon IN ('F','H')
	AND LEFT(CAST(B.dFecVenPag AS DATE),7) >= '2016-01'
	AND LEFT(CAST(B.dFecVenPag AS DATE),7) <= '2016-06'
	AND LEFT(CAST(C.dFecDesCre AS DATE),10) >= '2016-01-01'

ORDER BY A.cCodCtaCre, B.cCodPlaPag , B.cNumCuoPla

-- (268,955 row(s) affected)

SELECT  Anio, NombreMes, cCodTipCre ,TipoCredito , MontoPromedioCuota = AVG(Cuotas)		
FROM #curTab04
GROUP BY Anio, NombreMes, Mes, cCodTipCre,TipoCredito
ORDER BY Mes, cCodTipCre


-- 04

-- 04. Plazo Promedio de los Créditos 

/*
	SELECT * FROM #curTab03
*/

SELECT Anio, NombreMes, cCodTipCre ,TipoCredito, PlazoPromedioCreditos = AVG(CuotasAprobadas)
FROM #curTab03
GROUP BY Anio, NombreMes, Mes, cCodTipCre,TipoCredito
ORDER BY Mes, cCodTipCre


-- 05

-- 05.Monto Máximo de Desembolso 
	
SELECT * FROM #curTab03

SELECT Anio, NombreMes, cCodTipCre ,TipoCredito, MontoMaximoDesembolsoSoles = MAX(MontoDesembolsadoSoles)
FROM #curTab03
GROUP BY Anio, NombreMes, Mes, cCodTipCre,TipoCredito
ORDER BY Mes, cCodTipCre


-- 06.Plazo Máximo 

SELECT Anio, NombreMes, cCodTipCre ,TipoCredito, PlazoMaximo = MAX(CuotasAprobadas)
FROM #curTab03
GROUP BY Anio, NombreMes, Mes, cCodTipCre,TipoCredito
ORDER BY Mes, cCodTipCre

-- 07.Cuota Máxima 

SELECT  Anio, NombreMes, cCodTipCre ,TipoCredito , CuotaMaxima = MAX(Cuotas)		
FROM #curTab04
GROUP BY Anio, NombreMes, Mes, cCodTipCre,TipoCredito
ORDER BY Mes, cCodTipCre


/*
	
	DROP TABLE #curTab01
	DROP TABLE #curTab02
	DROP TABLE #curTab03
	DROP TABLE #curTab04
		
*/