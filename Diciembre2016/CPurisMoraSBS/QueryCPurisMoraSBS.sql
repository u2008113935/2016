
/*
	
	Maximo días de atraso en todas sus cuotas
	Promedio de días de atraso de todas sus cuotas
	Moda de días de atraso
	N° de cuota en la que cayó en mora contable el crédito
	Monto del crédito cuando cayó en mora contable
	Código de crédito
	Asesor
	Categoría de asesor
	Agencia
	Tipo de crédito (consumo, microempresa y pequeña empresa)
	Sub producto
	Crédito vigentes y cancelados desde jun15 hasta jun16
 
	La mora contable, se calcula teniendo en cuanta lo siguiente:

*/


SET LANGUAGE spanish;
		
DECLARE @lnTipCambio NUMERIC(14,4)

SET @lnTipCambio = (
					SELECT nTipCamFij
					FROM GENTTipCambio
					WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-12-01')	

SELECT  
		CodigoCliente = CLIM.cCodCliente, NombreCliente = CLIM.cNomCliente ,
		CodigoCredito = CRE.ccodctacre, CodAsesor =  CRE.cCodUsuAna , NombreAsesorActual = SP.cNomPerson , 
		CategoriaAsesor = ISNULL(N.cDesClaSub,BB.cDesCarPer),
		MontoDesemb = CRE.nMonCapDes,
		Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				END,
		MontoDesembSoles = 
				CASE cre.cCodTipMon
					WHEN '1' THEN CRE.nMonCapDes
					WHEN '2' THEN CRE.nMonCapDes * @lnTipCambio
				END,					
		TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip , ProductoCrediticio = STC.cDesProCre,		
		SubProductoCrediticio = STC.cDesSubcRE, TEM = CRE.nTasintCom ,	PlazoCuotaEnDias = CRE.nNumDiaApr, 
		DiasGracia = CRE.nNumDiaGra , PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra),					
		CuotasAprobadas = CRE.nNumCuoApr , 	FechaDesemb =  LEFT(CAST(CRE.dFecDesCre AS DATE),10) , 	
		EstadoCredito =
				 CASE CRE.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
		CRE.cCodOficin , Oficina = O.cDesOficin	 ,Zona = ZON.cAbrZona

INTO #curDatos01		-- DROP TABLE #curDatos01

FROM [KPYMCRECONVEN] CRE
	INNER JOIN GENMCRECLI B
		ON B.CCODCTACRE = CRE.CCODCTACRE	
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'	
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna	
	INNER JOIN CMACHYOCLI_TARDE.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = B.cCodCliente	
	LEFT JOIN [SIPDIncAsiPon] P 
		ON P.cCodPerson = CRE.cCodUsuAna	AND P.cCodPeriodo = '2016/10' 
			AND P.cCodSituac = 'A'		
	LEFT JOIN [SIPTClaSubNiv] N	          
		ON	N.cCodNivel = P.cCodNivel AND N.cCodSubNiv = P.cCodSubNiv 
			AND N.cCodClaSub = P.cCodClaSub AND N.lConEstado = 1 
			AND N.nCodPAPApr = 9		
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = SP.cCodAreaCmac AND R.lConEstado = 1
	INNER JOIN SIPTCARGOPER BB
		ON BB.cCodGruPer = SP.cCodGruPer 

WHERE	CRE.CESTCRECON IN ('F','H','G')
		AND CRE.cCodTipCre IN ('02','03','13')
		AND CRE.dFecDesCre BETWEEN '20150601' AND '20160630'
ORDER BY CRE.dFecDesCre

CREATE NONCLUSTERED INDEX #curDatos01_CodigoCredito_IXN ON #curDatos01 (CodigoCredito)

/*
SELECT  * FROM #curDatos01
WHERE CodigoCredito = '107015101002081452'
*/
-- (300,542 row(s) affected)

-------------------------------------------------------------------------------------------

--CUOTAS PAGADAS

SELECT A.cCodCtaCre, A.cCodUltPla 
INTO #curPlanActual			-- DROP TABLE #curPlanActual
FROM GENMCreCli A
	INNER JOIN #curDatos01 B
		ON B.CodigoCredito = A.cCodCtaCre
--WHERE cCodCtaCre = '107015101002081452'

-- SELECT * FROM #curPlanActual

-- (300,542 row(s) affected)

CREATE NONCLUSTERED INDEX #curPlanActual_cCodCtaCre_IXN ON #curPlanActual (cCodCtaCre)

/*
	SELECT * FROM KPYDPLANPAGCRE 
	WHERE cCodCtaCre = '107002101009558733' AND cCodEstCuo = 'P'
	
*/

SELECT  
		Anio = YEAR(A.dFecVenPag), Mes = MONTH(A.dFecVenPag), NombreMes = DATENAME(MONTH,A.dFecVenPag),
		A.cCodCtaCre, A.cCodPlaPag, A.cNumCuoPla, A.nSalCapDes, FecVenPag = LEFT(CAST(A.dFecVenPag AS DATE),10), 
		FecPagCuo = LEFT(CAST(A.dFecPagCuo AS DATE),10), A.cCodEstCuo, A.nDiaVenCuo
INTO #curAmortizaciones			-- DROP TABLE #curAmortizaciones
FROM [KPYDPLANPAGCRE] A
	INNER JOIN #curPlanActual B
		ON B.cCodCtaCre = A.cCodCtaCre AND B.cCodUltPla =  A.cCodPlaPag
WHERE cCodEstCuo = 'P' 
ORDER BY A.cCodCtaCre, YEAR(A.dFecVenPag), MONTH(A.dFecVenPag)

-- SELECT * FROM #curAmortizaciones WHERE cCodCtaCre = '107002101009558733'
-- (3,094,059 row(s) affected)
-- (3,095,628 row(s) affected) 28Dic2016

CREATE NONCLUSTERED INDEX #curAmortizaciones_cCodCtaCre_IXN ON #curAmortizaciones (cCodCtaCre)

-------------------------------------------------------------------------------------------

/*
SELECT * FROM #curAmortizaciones
WHERE cCodCtaCre = '107017101001324128'
*/

/*
	Maximo días de atraso en todas sus cuotas - Promedio de días de atraso de todas sus cuotas 
*/

UPDATE #curAmortizaciones
SET nDiaVenCuo = 0
WHERE nDiaVenCuo < 0


SELECT 
		cCodCtaCre, MaxAtraso = MAX(nDiaVenCuo), Promedio = AVG(nDiaVenCuo) 
INTO #curMaxProm			-- DROP TABLE #curMaxProm
FROM #curAmortizaciones
--WHERE cCodCtaCre = '107017101001324128'
GROUP BY cCodCtaCre
-- (298,085 row(s) affected)

-- SELECT * FROM #curMaxProm

/*
		Moda de días de atraso
*/

/*
SELECT * FROM #curAmortizaciones
WHERE cCodCtaCre = '107002101009561721' --'107002101009568491' --'107017101001324128'


SELECT cCodCtaCre, Repeticiones = COUNT( nDiaVenCuo) , Moda= nDiaVenCuo
FROM #curAmortizaciones
GROUP BY cCodCtaCre, nDiaVenCuo
HAVING cCodCtaCre = '107002101009561721' --'107002101009568491' --'107017101001324128' 
		AND COUNT(nDiaVenCuo) > 1
*/

SELECT cCodCtaCre, Repeticiones = COUNT( nDiaVenCuo) , Moda= nDiaVenCuo
INTO #curModa			-- DROP TABLE #curModa
FROM #curAmortizaciones
GROUP BY cCodCtaCre, nDiaVenCuo
HAVING COUNT(nDiaVenCuo) > 1
-- (390,603 row(s) affected)

-- SELECT * FROM #curModa

--MODA LIMPIA

SELECT  cCodCtaCre, Cantidad = COUNT(cCodCtaCre)  
INTO #curModaLimpia			-- DROP TABLE #curModaLimpia
FROM #curModa
GROUP BY cCodCtaCre 
HAVING COUNT(cCodCtaCre) = 1
ORDER BY COUNT(cCodCtaCre) DESC
-- (194,370 row(s) affected)

SELECT	A.cCodCtaCre, A.Moda
INTO #curModaFinal		-- DROP TABLE #curModaFinal
FROM #curModa A
	INNER JOIN #curModaLimpia B
		ON B.cCodCtaCre = A.cCodCtaCre
-- (194,370 row(s) affected)

-- (390,486 row(s) affected) TOTAL
----------------------

--MODA PROMEDIO
SELECT  cCodCtaCre, Cantidad = COUNT(cCodCtaCre)  
INTO #curModaPromedio			-- DROP TABLE #curModaPromedio
FROM #curModa
GROUP BY cCodCtaCre 
HAVING COUNT(cCodCtaCre) > 1
ORDER BY COUNT(cCodCtaCre) DESC
-- (81,215 row(s) affected)

/*
SELECT * 
FROM #curModaPromedio
WHERE cCodCtaCre = '107080101000122820'
*/

/*
SELECT  
		A.cCodCtaCre, A.Repeticiones, A.Moda
--INTO #curModaPromedio01		-- DROP TABLE #curModaPromedio01
FROM #curModa A
	INNER JOIN #curModaPromedio B
		ON B.cCodCtaCre = A.cCodCtaCre
WHERE A.cCodCtaCre = '107080101000122820' 
*/		

SELECT  
		A.cCodCtaCre, A.Repeticiones, A.Moda
INTO #curModaPromedio01		-- DROP TABLE #curModaPromedio01
FROM #curModa A
	INNER JOIN #curModaPromedio B
		ON B.cCodCtaCre = A.cCodCtaCre
-- (196,233 row(s) affected)
		
-- SELECT * FROM #curModaPromedio01 WHERE cCodCtaCre = '107080101000122820'

SELECT	cCodCtaCre, Repeticiones, Moda
INTO #curModaPromedio02			-- DROP TABLE #curModaPromedio02
FROM #curModaPromedio01
WHERE cCodCtaCre = '107080101000122820'
		AND Repeticiones IN (SELECT MAX(Repeticiones) FROM #curModaPromedio01
							 WHERE cCodCtaCre = '107080101000122820') 

DELETE FROM #curModaPromedio02
-- SELECT * FROM #curModaPromedio02

CREATE NONCLUSTERED INDEX #curModaPromedio01_cCodCtaCre_IXN ON #curModaPromedio01 (cCodCtaCre)
CREATE NONCLUSTERED INDEX #curModaPromedio01_Repeticiones_IXN ON #curModaPromedio01 (Repeticiones)
CREATE NONCLUSTERED INDEX #curModaPromedio02_cCodCtaCre_IXN ON #curModaPromedio02 (cCodCtaCre)

--CURSOR

DECLARE @cCodCredito CHAR(18) 
				
DECLARE cDataCierre CURSOR FOR

	SELECT DISTINCT cCodCtaCre FROM #curModaPromedio01

OPEN cDataCierre
FETCH cDataCierre INTO @cCodCredito
WHILE (@@FETCH_STATUS=0)
BEGIN							
			
	INSERT INTO #curModaPromedio02
	SELECT	cCodCtaCre, Repeticiones, Moda	
	FROM #curModaPromedio01
	WHERE cCodCtaCre = @cCodCredito
			AND Repeticiones IN (SELECT MAX(Repeticiones) FROM #curModaPromedio01
								 WHERE cCodCtaCre = @cCodCredito) 

FETCH cDataCierre INTO @cCodCredito
END
CLOSE cDataCierre
DEALLOCATE cDataCierre

/*
SELECT * FROM #curModaPromedio01	-- (196,233
SELECT * FROM #curModaPromedio02	-- ( 98,794
WHERE cCodCtaCre = '107022101002477445'


SELECT 
		cCodCtaCre, Repeticiones, Moda
FROM #curModaPromedio02	
WHERE cCodCtaCre = '107022101002477445'
*/

SELECT 
		cCodCtaCre, Moda = AVG(Moda)
INTO #curModaPromedio03			-- DROP TABLE #curModaPromedio03
FROM #curModaPromedio02	
--WHERE cCodCtaCre = '107022101002477445'
GROUP BY cCodCtaCre

/*
SELECT  cCodCtaCre , COUNT(cCodCtaCre)
FROM #curModaPromedio03
GROUP BY cCodCtaCre
HAVING COUNT(cCodCtaCre) > 1

SELECT  cCodCtaCre , COUNT(cCodCtaCre)
FROM #curModaFinal
GROUP BY cCodCtaCre
HAVING COUNT(cCodCtaCre) > 1
*/

-- SELECT * FROM #curModaFinal
-- (194,370 row(s) affected)

INSERT INTO #curModaFinal
SELECT * FROM #curModaPromedio03
-- (81,215 row(s) affected)

-- SELECT * FROM #curModaFinal
-- (275,585 row(s) affected

-------------------------------------------------------------------------------------------------------------

/*
SELECT * FROM #curMaxProm
SELECT * FROM #curModaFinal

SELECT  * FROM #curDatos01
-- (300,542 row(s) affected)
*/

SELECT  
		A.* , MaxAtraso = ISNULL(B.MaxAtraso,0) , Promedio = ISNULL(B.Promedio,0) , Moda = ISNULL(C.Moda,0)
INTO #curDatos02		-- DROP TABLE #curDatos02
FROM #curDatos01 A
	LEFT JOIN #curMaxProm B
		ON B.cCodCtaCre = A.CodigoCredito
	LEFT JOIN #curModaFinal C
		ON C.cCodCtaCre = A.CodigoCredito

-- (300,542 row(s) affected)
----------------------------------------------------------------------------------------------

-- SELECT  * FROM #curDatos02
-- (300,542 row(s) affected)

/*
SELECT  TipoCredito 
FROM #curDatos02
GROUP BY TipoCredito


SELECT  * 
FROM #curDatos02
WHERE TipoCredito LIKE '%CONSUMO%'
--(164,181 row(s) affected)

SELECT  * 
FROM #curDatos02
WHERE TipoCredito LIKE '%CRÉDITO%PEQUEÑA%EMPRESAS%'
--(30,765 row(s) affected)

SELECT  * 
FROM #curDatos02
WHERE TipoCredito LIKE '%CRÉDITOS%MICROEMPRESAS%'
--(105,596 row(s) affected)

*/
-------------------------------------------------------------------------------------------------------------

SELECT  CodigoCredito 
INTO #curNoMinorista			-- DROP TABLE #curNoMinorista
FROM #curDatos02
WHERE TipoCredito LIKE '%CRÉDITO%PEQUEÑA%EMPRESAS%' OR TipoCredito LIKE '%CRÉDITOS%MICROEMPRESAS%'
-- (136,361 row(s) affected)

/*
SELECT   *
FROM #curAmortizaciones
WHERE cCodCtaCre = '107022101002477445'
*/

SELECT  A.Anio, A.Mes, A.NombreMes, A.cCodCtaCre, A.cCodPlaPag, A.cNumCuoPla, A.nSalCapDes,
		A.FecVenPag, A.FecPagCuo, A. cCodEstCuo, A.nDiaVenCuo
INTO #curNoMinorista01			-- DROP TABLE #curNoMinorista01
FROM #curAmortizaciones A
	INNER JOIN #curNoMinorista B
		ON B.CodigoCredito = A.cCodCtaCre
WHERE nDiaVenCuo >= 31
ORDER BY A.cCodCtaCre
-- (19,664 row(s) affected)

/*
SELECT  cCodCtaCre, cNumCuoPla, nSalCapDes, nDiaVenCuo
FROM #curNoMinorista01
--WHERE cCodCtaCre = '107002101009564524'
ORDER BY cCodCtaCre
-- (19,664 row(s) affected)
*/
-------------------------------------------------------------------------------------------------------------

SELECT  CodigoCredito
INTO #curConsumo		-- DROP TABLE #curConsumo 
FROM #curDatos02
WHERE TipoCredito LIKE '%CONSUMO%'
--(164,181 row(s) affected)


SELECT  A.Anio, A.Mes, A.NombreMes, A.cCodCtaCre, A.cCodPlaPag, A.cNumCuoPla, A.nSalCapDes,
		A.FecVenPag, A.FecPagCuo, A. cCodEstCuo, A.nDiaVenCuo
INTO #curConsumo01			-- DROP TABLE #curConsumo01
FROM #curAmortizaciones A
	INNER JOIN #curConsumo B
		ON B.CodigoCredito = A.cCodCtaCre
WHERE nDiaVenCuo >= 91
ORDER BY A.cCodCtaCre
--(4,595 row(s) affected)


DROP TABLE #curDatos01
DROP TABLE #curPlanActual
DROP TABLE #curMaxProm
DROP TABLE #curAmortizaciones
DROP TABLE #curModa
DROP TABLE #curModaLimpia
DROP TABLE #curModaPromedio
DROP TABLE #curModaPromedio01
DROP TABLE #curModaPromedio02
DROP TABLE #curModaPromedio03
DROP TABLE #curModaFinal
DROP TABLE #curDatos02
DROP TABLE #curNoMinorista
DROP TABLE #curNoMinorista01
DROP TABLE #curConsumo 
DROP TABLE #curConsumo01

/*
SELECT  cCodCtaCre, cNumCuoPla, nSalCapDes, nDiaVenCuo
FROM #curConsumo01
--WHERE cCodCtaCre = '107002101009564524'
ORDER BY cCodCtaCre
-- (4,595 row(s) affected)
*/
-------------------------------------------------------------------------------------------------------------

-- SELECT  * FROM #curDatos02
-- (300,542 row(s) affected)




-------------------------------------------------------------------------------------------------------------

/*

SELECT  TOP 1
		A.cCodCuenta, A.nNumDiaMor, A.cCodTipOpe, A.cCodTipPag, A.cEstCuenta, A.dFecKardex ,  					
		B.cNumCuoPla, B.cCodPlaPag 				
INTO #curDetKar		-- DROP TABLE #curDetKar
FROM GENMKARDEX A	
	INNER JOIN KPYDKARCREDIT B
		ON B.cCodCtaCre = A.cCodCuenta AND B.cCodTipKar = 'KPY' AND B.cCodKardex = A.CCODKARDEX		
WHERE   A.cCodTipKar = 'KPY'		
		AND B.CCODTIPKAR = 'KPY'     
		AND A.CCODTIPOPE IN  ('1002', '1005', '1033', '1077', '1078', '1007', '1014','1099','1055')  
		AND A.cCodEstTrx = 'N'		
		AND A.cCodCuenta = '107002101009558733'
ORDER BY A.dFecKardex

SELECT * FROM #curDetKar

-- DELETE FROM #curDetKar
-- DROP TABLE #curDetKar

CREATE NONCLUSTERED INDEX #curDetKar_cCodCuenta_IXN ON #curDetKar (cCodCuenta)

---------------------------------------------------------------------

DECLARE @cCodCred CHAR(18) 
				
DECLARE cSBS01 CURSOR FOR

	SELECT DISTINCT cCodCtaCre FROM #curPlanActual

OPEN cSBS01
FETCH cSBS01 into @cCodCred
WHILE (@@FETCH_STATUS=0)
BEGIN							
			
	INSERT INTO #curDetKar
	SELECT  DISTINCT 
		A.cCodCuenta, A.nNumDiaMor, A.cCodTipOpe, A.cCodTipPag, A.cEstCuenta, A.dFecKardex ,  					
		B.cNumCuoPla, B.cCodPlaPag 					
	FROM GENMKARDEX A	
		INNER JOIN KPYDKARCREDIT B
			ON B.cCodCtaCre = A.cCodCuenta AND B.cCodTipKar = 'KPY' AND B.cCodKardex = A.CCODKARDEX		
	WHERE   A.cCodTipKar = 'KPY'		
			AND B.CCODTIPKAR = 'KPY'     
			AND A.CCODTIPOPE IN  ('1002', '1005', '1033', '1077', '1078', '1007', '1014','1099','1055')  
			AND A.cCodEstTrx = 'N'		
			AND A.cCodCuenta = @cCodCred
	ORDER BY A.dFecKardex

FETCH cSBS01 INTO @cCodCred
END
CLOSE cSBS01
DEALLOCATE cSBS01
-------------------------------------------------------------------


SELECT * FROM #curDetKar

--select top 20 cCodTipPag, * from GENTTipoPago

select top 20 cCodTipPag, * from GENTTipoPago

SELECT  A.cCodCtaCre, A.cCodTipKar, A.cCodKardex, A.cNumCuoPla, A.cCodPlaPag , A.cCodTipTrx
FROM KPYDKARCREDIT A
	INNER JOIN #curPlanActual B
		ON B.cCodCtaCre = A.cCodCtaCre AND B.cCodUltPla =  A.cCodPlaPag
WHERE A.cCodTipKar = 'KPY' --AND A.cCodTipTrx = 'I'
--GROUP BY A.cCodCtaCre, A.cCodTipKar, A.cCodKardex, A.cNumCuoPla, A.cCodPlaPag 
ORDER BY A.cNumCuoPla


/*
SELECT  *
FROM GENTTIPOPERAC
WHERE cCodTipKar = 'KPY'
		AND lConEstSpl = '1'
		AND CCODTIPOPE IN  ('1002', '1005', '1033', '1077', '1078', '1007', '1014','1099')   
*/


SELECT  --A.cCodTipOpe, * ,
		A.cCodCuenta, A.cCodTipOpe, A.cEstCuenta ,DiasMora = A.nNumDiaMor, A.cCodTipPag, A.cCodEstTrx
FROM GENMKARDEX A
	--INNER JOIN KPYDKARCREDIT B
		--ON B.cCodCtaCre = A.cCodCuenta
WHERE A.cCodCuenta = '107015101002081452'
		AND A.cCodTipKar = 'KPY'
		AND A.cCodTipOpe = '1002'
		--AND B.cNumCuoPla = '001'

		
SELECT	* 
FROM KPYDKARCREDIT
WHERE cCodCtaCre = '107015101002081452'
		--AND cNumCuoPla = '001'
		AND cCodTipKar = 'KPY'
ORDER BY cNumCuoPla


SELECT *
FROM GENTTIPOPERAC
WHERE CCODTIPOPE IN  ('1002', '1005', '1033', '1077', '1078', '1007', '1014','1099')


SELECT 'KARDEX'='KARDEX - CAPITAL',SUM(NMONTRXKAR), CCODPLAPAG,CNUMCUOPLA
FROM GENMKARDEX 
	INNER JOIN KPYDKARCREDIT
		ON GENMKARDEX.CCODKARDEX = KPYDKARCREDIT.CCODKARDEX
        AND GENMKARDEX.CCODTIPKAR = 'KPY'
        AND KPYDKARCREDIT.CCODTIPKAR = 'KPY'
        AND GENMKARDEX.CCODCUENTA = KPYDKARCREDIT.CCODCTACRE 
        AND CCODTIPOPE IN  ('1002', '1005', '1033', '1077', '1078', '1007', '1014','1099')
        AND CCODESTTRX = 'N'
        --AND DFECKARDEX BETWEEN '2016.01.01' AND '2016.01.31'
        AND CCODCUENTA = '107015101002081452' --@codcredito
        AND CCODCONOPE= 'KP01'
GROUP BY CCODPLAPAG,CNUMCUOPLA
ORDER BY CNUMCUOPLA

-------------------------------------------------------------------------------------------

SELECT  * FROM #curDatos01
WHERE CodigoCredito = '107037101003144899'

SELECT  * 
FROM GENMKardex
WHERE cCodCuenta = '107037101003144899'


SELECT *
FROM KPYDPLANPAGCRE
WHERE CCODCTACRE = '107037101003144899' --@codcredito
       --AND CCODPLAPAG = (SELECT MAX(cCodPlaPag) FROM KPYDPLANPAGCRE WHERE CCODCTACRE = '107037101003144899') -- @codcredito)
ORDER BY cNumCuoPla

*/

--------------------------------------------------------------------------------------------------------


/*
	
	SELECT  cCodTipCre, cDesTipCre
	FROM [KPYTSUBTIPCRE]
	WHERE lEstado = 1
	GROUP BY cCodTipCre, cDesTipCre

*/
