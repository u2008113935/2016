/*
SELECT TOP 1 * FROM AHODCtaPlaFij

SELECT LEN(cCodCuenta) FROM AHODCtaPlaFij

*/

/*
SELECT A.* 
FROM KPYMCRECARFIA A
*/

-- DROP TABLE #curTab01

SET LANGUAGE spanish;
	
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
	nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-04-01' )					


SELECT	CodigoClienteSolicitante = GEN.CCODCLIENTE , NombreClienteSolicitante = CLITIT.CNOMCLIENTE 						 
		,ActividadEconomicaSolicitante = ISNULL(SE.cDesSecEco,'No Registra') ,CodigoCIIUSolicitante = CLITIT.cCodCiiu 		
		,CodigoLineaCredito = GEN.CCODLINCRE ,DescripcionCIISolicitante =  B.cdesactivi
		,CodExpedienteCliente = ISNULL(EXPE.CCODEXPCLI, '') , CodigoCredito =FIA.CCODCTACRE, NumeroCartaFianza= FIA.CNROCARFIA		
		,EstadoCartaFianza = EC.cDesEstCar , CodMotivo =  ISNULL(M.cCodMotFia,'X'), Motivo = ISNULL(M.cDesMotFia,'NO INDICA'), 
		ValorCartaFianza = NVALCARFIA ,MonedaCartaFianza = MON.CDESTIPMON			
		,ValorEnSoles = 
		CASE MON.cCodTipMon
		WHEN '1' THEN NVALCARFIA
		WHEN '2' THEN @nTipCambio * NVALCARFIA
		END 				
		,FechaProceso =  LEFT(CAST(FIA.dFecProces AS DATE),10) ,FechaSolicitud = LEFT(CAST(FIA.dFecSolFia AS DATE),10)
		,FechaInicioCarta = LEFT(CAST(FIA.DFECINIFIA AS DATE),10)
		,AnioSolicitud = YEAR(FIA.dFecSolFia) --YEAR(FIA.DFECINIFIA)
		,Mes = MONTH(FIA.dFecSolFia)
		,MesSolicitud = DATENAME(MONTH,FIA.dFecSolFia) -- DATENAME(MONTH,FIA.DFECINIFIA) 
		,FechaCancelacionCarta = LEFT(CAST(FIA.DFECCANFIA AS DATE),10) ,PlazoCartaFianza = FIA.NPLAOTOFIA 
		,DescripcionModificaciónCarta = MODCF.CDESMODFIA ,STC.cDesTipCre AS 'TipoCredito' ,STC.cDesSubTip AS 'SubTipoCredito'				
		,STC.cDesProCre AS 'ProductoCrediticio', STC.cDesSubcRE AS 'SubProductoCrediticio', CodigoClienteFavorable = FIA.CCODCLIENTE
		,NombreClienteFavorable =CLIFAV.CNOMCLIENTE 						
		,S.cCodOficin, Oficina=O.cDesOficin --,ZON.nCodZona
		,ZON.nCodZona ,Zona=ZON.cAbrZona ,FIA.cCodUSuAna AS 'CodAsesorActual'	,SP.cNomPerson AS 'NombreAsesorActual'				
INTO #curTab01
FROM KPYMCRECARFIA FIA 
	INNER JOIN GENMCRECLI GEN 
		ON (FIA.CCODCTACRE = GEN.CCODCTACRE)
	LEFT JOIN KPYTMODCARFIA MODCF
		ON (FIA.cCodModFia = MODCF.cCodModFia)
	INNER JOIN [hyo00402].CMACHYOCLI_MANIANA.DBO.CLIMClienteS CLITIT 
		ON (CLITIT.CCODCLIENTE = GEN.CCODCLIENTE)
	LEFT JOIN [hyo00402].CMACHYOCLI_MANIANA.DBO.CLIDExpediente EXPE 
		ON (EXPE.CCODCLIENT = CLITIT.CCODCLIENTE AND EXPE.CTIPEXPCLI = 'K'
		AND EXPE.LCONESTADO = 1) 
	INNER JOIN [hyo00402].CMACHYOCLI_MANIANA.DBO.CLIMClienteS CLIFAV 
		ON (CLIFAV.CCODCLIENTE = FIA.CCODCLIENTE)			
	LEFT JOIN GENTMONEDA MON 
		ON(MON.CCODTIPMON  = FIA.CCODTIPMON)				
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
	INNER JOIN KPYTEstCarFia EC
		ON EC.cEstCarFia = FIA.CESTCARFIA 	
	LEFT JOIN gentsececon SE
		ON SE.cCodSecEco = CLITIT.cCodSecEco
	INNER JOIN GENTCodCiiu B
		ON CLITIT.cCodCiiu = B.ccodciiu		
	INNER JOIN [sipmpersonal] SP 					
		ON SP.cCodPerson = FIA.cCodUSuAna --cCodUsuPro		
	LEFT JOIN kpytmotcarfia M
		ON M.cCodMotFia = FIA.cCodMotFia  AND  M.lconEstado = 1																												
WHERE FIA.CNROCARFIA IN (
'10704020140229',
'10703820140472',
'10703820140479',
'10701120154484',
'10701120154485',
'10703820150516',
'10703820150531',
'10700220155464',
'10700220155463',
'10706120150254',
'10702520157819',
'10701120154558',
'10701120154570',
'10701120154592',
'10704420150205',
'10700220155485',
'10701120154595',
'10704920150051',
'10701120154603',
'10701120154604',
'10704420150206',
'10701120154612',
'10701120154633',
'10701120154645',
'10701120154637',
'10701120154632',
'10701120164650',
'10700220165534'

)

CREATE NONCLUSTERED INDEX #curTab01_CodigoCredito_IXN ON #curTab01(CodigoCredito)


SELECT TOP 1 * FROM #curTab01

SELECT TOP 1 * FROM AHODCtaPlaFij

---------------------------------------------------------------------------------------------

SELECT  A.cCodTipPro, ProductoAhorro = B.cDesTipPro, 		
		Cuenta = A.cCodCuenta, CodigoCliente = A.cCodCliente, --A.cCodEstCta, 
		--EstadoCuenta = D.cDesEstCta,
		FechaApertura = LEFT(CAST(A.dFecApeCta AS DATE),10), 
		FechaCancelac = ISNULL(LEFT(CAST(A.dFecCanCta AS DATE),10),''), A.cCodOficin, 
		Oficina = O.cDesOficin
--INTO #curListPasiva
FROM AHOMCUENTA A
	INNER JOIN AHOTTipProduc B
		ON A.cCodTipPro = B.cCodTipPro	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin 	
WHERE	A.cCodEstCta IN ('A','B') AND 
		A.cCodCliente IN (SELECT CodigoClienteSolicitante FROM #curTab01)
ORDER BY A.dFecApeCta, A.cCodCliente