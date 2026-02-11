
SET LANGUAGE spanish;
	
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2015-12-01')					
					 
SELECT 
	 CodigoClienteSolicitante = GEN.CCODCLIENTE		
	,CodigoLineaCredito = GEN.CCODLINCRE	
	,CodigoCredito = FIA.CCODCTACRE, NumeroCartaFianza = CNROCARFIA				
	,FIA.CESTCARFIA,EstadoCartaFianza = EC.cDesEstCar								
	,ValorCartaFianza = NVALCARFIA	
	,MonedaCartaFianza = MON.CDESTIPMON			
	,ValorEnSoles = 
		CASE MON.cCodTipMon
			WHEN '1' THEN NVALCARFIA
			WHEN '2' THEN @nTipCambio * NVALCARFIA
		END 				
	,O.cCodOficin
	,Oficina=O.cDesOficin
	,ZON.nCodZona, Zona=ZON.cAbrZona	
INTO #curListCartFiaVig
FROM KPYMCRECARFIA FIA (NOLOCK)				 
	INNER JOIN GENMCRECLI GEN (NOLOCK) 
		ON (FIA.CCODCTACRE = GEN.CCODCTACRE)	
	INNER JOIN GENTMONEDA MON (NOLOCK) 
		ON(MON.CCODTIPMON  = FIA.CCODTIPMON)					
	INNER JOIN KPYMSolicitud S
		ON FIA.cCodSolCre = S.cCodSolCre 
	INNER JOIN GENTOficinas O
		on O.cCodOficin = S.cCodOficin
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona				
	INNER JOIN KPYTEstCarFia EC
		ON EC.cEstCarFia = FIA.CESTCARFIA 					
WHERE FIA.CESTCARFIA = 'G' -- VIGENTES
-- WHERE FIA.CESTCARFIA = 'K' -- VIGENTES
-- WHERE FIA.CESTCARFIA IN ('K','G')							
					
/*
	(31,110 row(s) affected)

SELECT * FROM #curListCartFiaVig	-- 530

SELECT COUNT(DISTINCT (CodigoLineaCredito)) FROM #curListCartFiaVig		-- 530
SELECT COUNT(DISTINCT (CodigoCredito)) FROM #curListCartFiaVig			-- 530
SELECT COUNT(DISTINCT (NumeroCartaFianza)) FROM #curListCartFiaVig		-- 530

SELECT COUNT(DISTINCT (CodigoClienteSolicitante)) FROM #curListCartFiaVig	-- 375

DROP TABLE #curListCartFiaVig

*/

SELECT  Zona,cCodOficin, Oficina, 
		NúmeroCuentas	=	COUNT(DISTINCT (NumeroCartaFianza)),
		ValorCartaFianzaSoles =	SUM(ValorEnSoles), 
		NúmeroClientes =	COUNT( DISTINCT (CodigoClienteSolicitante))
INTO #curListCartFiaVig01
FROM #curListCartFiaVig
GROUP BY Zona,cCodOficin,Oficina
--ORDER BY Zona,cCodOficin,Oficina

CREATE NONCLUSTERED INDEX #curListCartFiaVig_CodigoCredito_IXN ON #curListCartFiaVig(CodigoCredito)

------------------------------------------------------------------------------------------------------
/*
	SELECT A.*
	FROM #curListCartFiaVig A
*/

SELECT  A.CodigoClienteSolicitante, A.CodigoLineaCredito, A.CodigoCredito, 
		A.NumeroCartaFianza, B.cCodLinCre, CodigoGarantia = B.CCODGARCLI, 
		CodCliente = B.CCODCLIENTE, 
		TipoGarantia = B.CCODTIPGAR,
		A.cCodOficin, A.Oficina, A.nCodZona, A.Zona	
INTO #curListCartFiaGarant		
FROM KPYDGARLINCRE B
	INNER JOIN #curListCartFiaVig A
		ON A.CodigoLineaCredito	=	B.cCodLinCre
WHERE B.cCodEstGar = 'A'	
	--AND B.cCodLinCre = '0020103611'
ORDER BY B.cCodLinCre
-- 570

SELECT DISTINCT TipoGarantia,CodigoLineaCredito,cCodOficin, Oficina, nCodZona, Zona	
INTO #curListCartFiaGarant02
FROM #curListCartFiaGarant		
ORDER BY CodigoLineaCredito
-- 538
/*
	SELECT * FROM #curListCartFiaGarant02
*/

SELECT A.TipoGarantia, C.cdestipgar, A.CodigoLineaCredito, A.cCodOficin, A.Oficina, A.nCodZona, A.Zona
INTO #curListCartFiaGarant03
FROM #curListCartFiaGarant02 A
	INNER JOIN GENDGARANTIA C
		ON C.CCODgarant = A.TipoGarantia
WHERE C.lconestado = '1'
-- 538 

/*
 SELECT * FROM #curListCartFiaGarant03
*/

SELECT 	cCodOficin, TipoGarantia,
		GarantiasMobiliarias =	
			CASE  
				WHEN TipoGarantia IN ('RPDCF','RPDPF') THEN COUNT(TipoGarantia)
				ELSE 0
		    END,
		GarantiasMixtas =	
			CASE  
				WHEN TipoGarantia IN ('NPHTE','RPHIP','RPHTE') THEN COUNT(TipoGarantia)
				ELSE 0
		    END
INTO #curListCartFiaGarant04
FROM #curListCartFiaGarant03
--WHERE cCodOficin = '002'
GROUP BY cCodOficin, TipoGarantia

/*
	SELECT * FROM #curListCartFiaGarant04 ORDER BY cCodOficin
*/

SELECT cCodOficin, Mobiliarias = SUM(GarantiasMobiliarias), Mixtas = SUM(GarantiasMixtas)
INTO #curListCartFiaGarant05
FROM #curListCartFiaGarant04
GROUP BY cCodOficin
--ORDER BY cCodOficin

-- SELECT * FROM #curListCartFiaGarant05 B

SELECT A.* , B.Mobiliarias, B.Mixtas
FROM #curListCartFiaVig01 A
	INNER JOIN #curListCartFiaGarant05 B 
		ON A.cCodOficin = B.cCodOficin
ORDER BY Zona, cCodOficin


SELECT  
		NumeroCuentas		= COUNT( DISTINCT (CodigoCredito)),
		TotalCartaFianza	= SUM(ValorEnSoles),
		NumeroClientes		= COUNT( DISTINCT CodigoClienteSolicitante)
FROM #curListCartFiaVig

SELECT  TotalMobiliarias	= SUM(Mobiliarias),
		TotalMixtas			= SUM(Mixtas)
FROM #curListCartFiaGarant05

/*
	DROP TABLE #curListCartFiaVig
	DROP TABLE #curListCartFiaVig01
	DROP TABLE #curListCartFiaGarant
	DROP TABLE #curListCartFiaGarant02
	DROP TABLE #curListCartFiaGarant03
	DROP TABLE #curListCartFiaGarant04
	DROP TABLE #curListCartFiaGarant05

*/

/*
DROP TABLE #curListCartFiaGarant04

SELECT TipoGarantia, cdestipgar
FROM #curListCartFiaGarant03
WHERE cCodOficin = '002'
GROUP BY TipoGarantia, cdestipgar

SELECT TipoGarantia, cdestipgar
FROM #curListCartFiaGarant03
GROUP BY TipoGarantia, cdestipgar
ORDER BY TipoGarantia

SELECT Zona,cCodOficin,Oficina, COUNT(TipoGarantia)

	   /*
	   RA_HIPOTECA_SOBRE_INMUEBLES_SOLO_TERRENOS = 
	   CASE TipoGarantia 
			WHEN 'NPHTE' THEN COUNT(TipoGarantia) ELSE 0 END,
	   GM_SOBRE_DEPOSITO_A_PLAZO_PARA_CARTAS_FIANZA = 
	   CASE TipoGarantia 
			WHEN 'RPDCF' THEN COUNT(TipoGarantia) ELSE 0 END
	   /*
	   GM_SOBRE_DEPOSITO_A_PLAZO_FIJO = COUNT(RPDPF),
	   1RA_HIPOTECA_SOBRE_INMUEBLES = COUNT(RPHIP),  1RA_HIPOTECA_SOBRE_INMUEBLES_SOLO_TERRENOS = COUNT(RPHTE)                           	   
		*/
		*/
FROM #curListCartFiaGarant03
WHERE cCodOficin = '002' --CodigoLineaCredito = '0020107125'
GROUP BY Zona, cCodOficin,Oficina
ORDER BY Zona,cCodOficin


SELECT *
FROM #curListCartFiaGarant03
WHERE CodigoLineaCredito = '0020107125'

SELECT CodigoLineaCredito, COUNT(CodigoLineaCredito)
FROM #curListCartFiaGarant03
GROUP BY CodigoLineaCredito
HAVING COUNT(CodigoLineaCredito) > 1
ORDER BY COUNT(CodigoLineaCredito) DESC

SELECT C.*
FROM GENDGARANTIA C
WHERE C.CCODgarant	IN  ('NPHTE','RPDCF','RPDPF','RPHIP','RPHTE') 
	AND lconestado = 1

--B.CCODTIPGAR

DROP TABLE #curListCartFiaGarant
DROP TABLE #curListCartFiaGarant02
DROP TABLE #curListCartFiaGarant03
*/

/*
SELECT --* 
	DISTINCT TipoGarantia,CodigoLineaCredito
FROM #curListCartFiaGarant		-- 570
WHERE CodigoLineaCredito = '0020107275'
ORDER BY CodigoLineaCredito

SELECT CodigoLineaCredito, COUNT(CodigoLineaCredito)
FROM #curListCartFiaGarant		
GROUP BY CodigoLineaCredito
HAVING COUNT(CodigoLineaCredito) > 1
ORDER BY COUNT(CodigoLineaCredito) DESC

SELECT B.*
FROM KPYDGARLINCRE B	
WHERE B.cCodLinCre = '0020103611'	AND B.cCodEstGar = 'A'

*/	

