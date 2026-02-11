

/*

Informacion de Monto Otorgado de Agosto 2015 a Agosto 2016 de manera mensual

*/

SET LANGUAGE spanish;
	
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
					SELECT nTipCamFij
					FROM GENTTipCambio
					WHERE left(cast(dFecTipCam as date),10) ='2016-11-01')					
	
SELECT 
	CodigoCredito=FIA.CCODCTACRE, NumeroCartaFianza = CNROCARFIA , ValorCartaFianza = NVALCARFIA , 
	MonedaCartaFianza = MON.CDESTIPMON , TipoCambio= @nTipCambio , FIA.CCODTIPMON ,
	ValorEnSoles = 
					CASE FIA.CCODTIPMON
						WHEN '1' THEN NVALCARFIA
						WHEN '2' THEN @nTipCambio * NVALCARFIA
					END ,					
	FechaSolicitud = LEFT(CAST(FIA.dFecSolFia AS DATE),10) , FechaInicioCarta = LEFT(CAST(FIA.DFECINIFIA AS DATE),10) ,
	EstadoCartaFianza = EC.cDesEstCar ,
	STC.cDesTipCre AS 'TipoCredito' , STC.cDesSubTip AS 'SubTipoCredito' , STC.cDesProCre AS 'ProductoCrediticio' , 				 
	STC.cDesSubcRE AS 'SubProductoCrediticio' , Oficina = O.cDesOficin , Zona = ZON.cAbrZona , GEN.cCodLinCre

INTO #tab01			-- DROP TABLE #tab01
FROM KPYMCRECARFIA FIA (NOLOCK)				 		
	LEFT JOIN GENTMONEDA MON (NOLOCK) 
		ON(MON.CCODTIPMON  = FIA.CCODTIPMON)
	LEFT JOIN KPYTEstCarFia EC
		ON EC.cEstCarFia = FIA.CESTCARFIA 		
	LEFT JOIN KPYMSolicitud S
		ON FIA.cCodSolCre = S.cCodSolCre 
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON S.cCodTipCre = STC.cCodTipCre AND S.cCodProduc = STC.cCodProduc 
			AND S.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'																				
	INNER JOIN GENTOficinas O
		ON O.cCodOficin = S.cCodOficin
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN GENMCRECLI GEN 
		ON (FIA.CCODCTACRE = GEN.CCODCTACRE)			

WHERE FIA.CESTCARFIA = 'K'
								
-- 281
	
CREATE NONCLUSTERED INDEX #tab01_CodigoCredito_IXN ON #tab01(CodigoCredito)

/*
	SELECT * FROM KPYMCRECARFIA
	SELECT * FROM #tab01
*/

-- PASO 02

SELECT  A.* ,
		nMonPagGas = ISNULL(B.nMonPagGas,0),
		MonPagGasSoles = CASE A.CCODTIPMON 
							WHEN 1 THEN ISNULL(B.nMonPagGas,0)
							WHEN 2 THEN ISNULL(B.nMonPagGas,0) * A.TipoCambio
						  END,
		B.dFecPagGas
INTO #tab02  -- DROP TABLE #tab02
FROM #tab01 A
	INNER JOIN KPYDGasGenFia B
		ON B.cCodCtaCre = A.CodigoCredito
WHERE B.cCodTipGas = '11' AND B.cCondicPag = 'N' AND B.cCodEstGas = 'P'
ORDER BY A.CodigoCredito, B.dFecPagGas

-- 481 

-- PASO 03


SELECT TOP 1 * 
INTO #tab03
FROM #tab02 
WHERE CodigoCredito = '107002101005472166'
	AND dFecPagGas IN ( SELECT MAX(dFecPagGas)  FROM #tab02 
						WHERE CodigoCredito = '107002101005472166')


-- SELECT * FROM #tab03
DELETE FROM #tab03
-- DROP TABLE #tab03

----------------------------cursor comision-----------------------

DECLARE @cCodCred CHAR(18) , @monpaggas MONEY, @fechapag DATE							
				
DECLARE cGarantiasUnion CURSOR FOR

	SELECT DISTINCT CodigoCredito FROM #tab02

OPEN cGarantiasUnion
FETCH cGarantiasUnion into @cCodCred
WHILE (@@FETCH_STATUS=0)
BEGIN							
			
	INSERT INTO #tab03	
	SELECT *
	FROM #tab02 
	WHERE CodigoCredito = @cCodCred
		AND dFecPagGas IN ( SELECT MAX(dFecPagGas)  FROM #tab02 
						WHERE CodigoCredito = @cCodCred)

FETCH cGarantiasUnion INTO @cCodCred
END
CLOSE cGarantiasUnion
DEALLOCATE cGarantiasUnion
-------------------------------------------------------------------

/*
	SELECT * FROM #tab03
	-- 281
*/

-- PASO 04

/*
	
	Fecha de Otorgamiento 	Monto Otorgado	Comisión cobrada	Tipo de Crédito	Garantía	Agencia

*/

SELECT	
		A.CodigoCredito ,		
		NPDCF = CASE WHEN G.cCodTipGar = 'NPDCF' THEN COUNT(cCodGarCli) ELSE 0 END ,
		RPDCF = CASE WHEN G.cCodTipGar = 'RPDCF' THEN COUNT(cCodGarCli) ELSE 0 END ,
		RPDPF = CASE WHEN G.cCodTipGar = 'RPDPF' THEN COUNT(cCodGarCli) ELSE 0 END ,
		NPDPF = CASE WHEN G.cCodTipGar = 'NPDPF' THEN COUNT(cCodGarCli) ELSE 0 END ,
		RPHIP = CASE WHEN G.cCodTipGar = 'RPHIP' THEN COUNT(cCodGarCli) ELSE 0 END 
INTO #curGarantia00		-- DROP TABLE #curGarantia00
FROM #tab03 A
	LEFT JOIN KPYDGarLinCre G	
		ON G.cCodLinCre = A.cCodLinCre AND G.cCodEstGar = 'A' 
	INNER JOIN GENDGarantia GG
		ON GG.ccodgarant = G.cCodTipGar AND GG.lconestado = 1
GROUP BY A.CodigoCredito , G.cCodTipGar
ORDER BY A.CodigoCredito


-- PASO 05

SELECT 
		CodigoCredito, NPDCF =  SUM(NPDCF) , RPDCF =  SUM(RPDCF) , RPDPF =  SUM(RPDPF) , NPDPF =  SUM(NPDPF) , RPHIP =  SUM(RPHIP)
INTO #curGarantia01
FROM #curGarantia00
GROUP BY CodigoCredito


-- PASO 06

SELECT 
		A.* ,
		B.*
FROM #tab03 A
	INNER JOIN #curGarantia01 B
		ON B.CodigoCredito = A.CodigoCredito
ORDER BY A.CodigoCredito






/*
	
	DROP TABLE #tab01
	DROP TABLE #tab02
	DROP TABLE #tab03
	DROP TABLE #curGarantia00
	DROP TABLE #curGarantia01
	
	SELECT G.* FROM KPYDGarLinCre G	
	WHERE G.cCodEstGar = 'A' 

*/