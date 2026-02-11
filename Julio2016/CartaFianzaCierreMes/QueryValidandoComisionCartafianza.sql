
SET LANGUAGE spanish;
	
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE left(cast(dFecTipCam as date),10) ='2016-07-01')					

	
SELECT 
				CodigoCredito=FIA.CCODCTACRE, NumeroCartaFianza=CNROCARFIA												
				,ValorCartaFianza = NVALCARFIA
				,MonedaCartaFianza = MON.CDESTIPMON			
				,TipoCambio= @nTipCambio
				,FIA.CCODTIPMON
				,ValorEnSoles = 
					CASE FIA.CCODTIPMON
						WHEN '1' THEN NVALCARFIA
						WHEN '2' THEN @nTipCambio * NVALCARFIA
					END 					
								
INTO #tab01			-- DROP TABLE #tab01
FROM KPYMCRECARFIA FIA (NOLOCK)				 		
	LEFT JOIN GENTMONEDA MON (NOLOCK) 
		ON(MON.CCODTIPMON  = FIA.CCODTIPMON)																					
WHERE FIA.CESTCARFIA = 'K'
								
	
CREATE NONCLUSTERED INDEX #tab01_CodigoCredito_IXN ON #tab01(CodigoCredito)
			
			
-- SELECT * FROM #tab01


SELECT  A.CodigoCredito, A.CCODTIPMON, nMonPagGas = ISNULL(B.nMonPagGas,0),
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


/*
SELECT * FROM #tab02 

SELECT * FROM #tab02 WHERE CodigoCredito = '107002101005472166'

*/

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


SELECT MonPagGasSoles = SUM(MonPagGasSoles)
FROM #tab03
WHERE YEAR(dFecPagGas) = '2016' AND  MONTH (dFecPagGas) = '06'


SELECT  CodigoCredito, MonPagGasSoles, dFecPagGas, Anio = YEAR(dFecPagGas), Mes = MONTH (dFecPagGas)		
FROM #tab03
WHERE YEAR(dFecPagGas) = '2016' AND  MONTH (dFecPagGas) = '06'
ORDER BY CodigoCredito


-------------------------------------------------------------------

SELECT CCODTIPKAR
FROM GENMKARDEX
WHERE CCODCUENTA = '107002101008395711'
GROUP BY CCODTIPKAR


SELECT  CCODTIPOPE,NMONTOTKAR, * --cCodKardex, dFecKardex, cCodCuenta
FROM GENMKARDEX
WHERE CCODTIPKAR = 'FIA'
	AND CCODCUENTA = '107002101008395711'
	AND cCodEstTrx = 'N'
	AND CCODTIPOPE IN ('1021','1023')
ORDER BY dFecKardex


SELECT *
FROM GENTTIPOPERAC
WHERE	CCODTIPOPE IN ('1022','1021','1023')