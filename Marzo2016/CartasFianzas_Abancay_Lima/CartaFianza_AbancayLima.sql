/*
	
	Data de cartas fianzas ejecutadas hasta las fecha con sus respectivas garantías y 
	la fecha de ejecución de carta fianzas y fecha de cancelación de los plazos fijos 
	y ejecución de las garantías inmobiliarias según sea el caso.

*/

SET LANGUAGE SPANISH;
	
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-03-01')					
					 
SELECT 
	 Anio = YEAR(FIA.dFecCanFia),
	 Mes  = MONTH(FIA.dFecCanFia),
	 NombreMes =	DATENAME(month, FIA.dFecCanFia),	
	 CodigoClienteSolicitante = GEN.CCODCLIENTE		
	,CodigoLineaCredito = GEN.CCODLINCRE	
	,CodigoCredito = FIA.CCODCTACRE, NumeroCartaFianza = CNROCARFIA				
	,FIA.CESTCARFIA,EstadoCartaFianza = EC.cDesEstCar
	,CodMotFia = FIA.cCodMotFia, MotivoFianza = M.cDesMotFia								
	,ValorCartaFianza = NVALCARFIA	
	,MonedaCartaFianza = MON.CDESTIPMON			
	,ValorEnSoles = 
		CASE MON.cCodTipMon
			WHEN '1' THEN NVALCARFIA
			WHEN '2' THEN @nTipCambio * NVALCARFIA
		END
	,FechaCancelacion = LEFT(CAST(FIA.dFecCanFia AS DATE),10) 				
	,O.cCodOficin
	,Oficina=O.cDesOficin
	,ZON.nCodZona, Zona=ZON.cAbrZona	
INTO #curListCartFiaCanc
	-- SELECT TOP 5 cCodMotFia,* FROM KPYMCreCarFia   			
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
	INNER JOIN KPYTMotCarFia M
		ON M.cCodMotFia  = FIA.cCodMotFia
WHERE FIA.CESTCARFIA IN ('G','K') -- CANCELADO
	AND S.cCodOficin = '051'
	-- AND FIA.cCodMotFia = 'E'
-- WHERE FIA.CESTCARFIA = 'K' -- VIGENTES
-- WHERE FIA.CESTCARFIA IN ('K','G')	
ORDER BY FIA.dFecCanFia					


--1 6
					
/*

SELECT * FROM GENTOficinas

SELECT * FROM #curListCartFiaCanc	

SELECT *
FROM KPYTEstCarFia

SELECT COUNT(DISTINCT (CodigoLineaCredito)) FROM #curListCartFiaVig		
SELECT COUNT(DISTINCT (CodigoCredito)) FROM #curListCartFiaVig			
SELECT COUNT(DISTINCT (NumeroCartaFianza)) FROM #curListCartFiaVig		

SELECT COUNT(DISTINCT (CodigoClienteSolicitante)) FROM #curListCartFiaVig	

DROP TABLE #curListCartFiaVig

*/

/*
SELECT  Zona,cCodOficin, Oficina, 
		NúmeroCuentas	=	COUNT(DISTINCT (NumeroCartaFianza)),
		ValorCartaFianzaSoles =	SUM(ValorEnSoles), 
		NúmeroClientes =	COUNT( DISTINCT (CodigoClienteSolicitante))
INTO #curListCartFiaVig01
FROM #curListCartFiaVig
GROUP BY Zona,cCodOficin,Oficina
--ORDER BY Zona,cCodOficin,Oficina

CREATE NONCLUSTERED INDEX #curListCartFiaVig_CodigoCredito_IXN ON #curListCartFiaVig(CodigoCredito)
*/

------------------------------------------------------------------------------------------------------
/*
	SELECT A.*
	FROM #curListCartFiaVig A
*/

SELECT C.ccodgarant, C.cdestipgar
INTO #curListGarant
FROM GENDGARANTIA C
WHERE C.lconestado = '1'
GROUP BY C.ccodgarant, C.cdestipgar

/*
	DROP TABLE #curGarant
	SELECT * FROM #curListGarant
	
	SELECT * FROM #curListCartFiaCanc

*/


SELECT  DISTINCT B.CCODGARCLI, B.cCodLinCre, CodCliente = B.CCODCLIENTE, TipoGarantia = B.CCODTIPGAR		
INTO #curGarant
FROM KPYDGARLINCRE B
WHERE B.cCodEstGar = 'A' AND B.cCodLinCre IN (SELECT DISTINCT CodigoLineaCredito 
											  FROM #curListCartFiaCanc) 
ORDER BY B.cCodLinCre

--107013885000
--DIAZ VILA, IRIS ARCENIA
-- (31,976 row(s) affected)


SELECT A.*, destipgar = ISNULL(B.cdestipgar,'NO INDICA')
INTO #curGarant01
FROM #curGarant A
	LEFT JOIN #curListGarant B
		ON B.ccodgarant = A.TipoGarantia

/*
	SELECT * FROM #curGarant01
*/

/*

SELECT * FROM #curGarant
DROP TABLE #curListCartFiaGarant

*/

SELECT  A.*,B.CCODGARCLI, B.cCodLinCre, B.CodCliente, B.TipoGarantia, B.destipgar 
		--CuentaAhorro = E.cCodCuenta --, FecCancel = LEFT(CAST(F.dFecKardex AS DATE),10),F.cCodTipOpe
INTO #curListCartFiaGarant		
FROM #curListCartFiaCanc A
	INNER JOIN #curGarant01 B
		ON A.CodigoLineaCredito	=	B.cCodLinCre
	--LEFT JOIN CMACHYOCLI_MANIANA.DBO.CliMGarTitValCli E
		--ON E.cCodCliente = B.CodCliente AND E.cCodGarCli = B.cCodGarCli
	--INNER JOIN GENMKardex F
		--ON F.cCodCuenta = E.cCodCuenta --AND F.cCodTipOpe = '0004'
--WHERE B.cCodLinCre =  '0250038373'
ORDER BY B.cCodLinCre


SELECT 	A.Anio, A.Mes, A.NombreMes, A.CodigoClienteSolicitante,  NombreCliente	=	B.cNomCliente,
		A.CodigoCredito, A.NumeroCartaFianza, 
		A.EstadoCartaFianza, A.MotivoFianza, A.ValorCartaFianza, A.MonedaCartaFianza, A.ValorEnSoles,	A.FechaCancelacion,	
		A.Oficina,	A.Zona,	CodigoGarantia = A.CCODGARCLI, CodigoClienteGarante = A.CodCliente, NombreGarante = c.cNomCliente,
		A.TipoGarantia,	DescripcionTipoGarantia = A.destipgar
FROM #curListCartFiaGarant A
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] B
		ON B.cCodCliente = A.CodigoClienteSolicitante
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente = A.CodCliente
--WHERE A.CodigoCredito = '107051101000896682'
ORDER BY A.Anio, A.Mes

/*

	DROP TABLE #curListCartFiaCanc
	DROP TABLE #curGarant01
	DROP TABLE #curGarant
	DROP TABLE #curListGarant	
	DROP TABLE #curListCartFiaGarant


	SELECT * FROM #curListCartFiaCanc -- 456
		
	
	SELECT CodigoCredito, COUNT(CodigoCredito)
	FROM #curListCartFiaGarant
	GROUP BY CodigoCredito
	HAVING COUNT(CodigoCredito) > 1


*/