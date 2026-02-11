SET LANGUAGE spanish;
	
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
	nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-04-01' )					


SELECT	CodigoClienteSolicitante = GEN.CCODCLIENTE , NombreClienteSolicitante = CLITIT.CNOMCLIENTE 						 
		--SECTOR ECONOMICO
		--SE.cCodSecEco, 				
		,ActividadEconomicaSolicitante = ISNULL(SE.cDesSecEco,'No Registra') ,CodigoCIIUSolicitante = CLITIT.cCodCiiu 
		--,B.ccodciiu
		,CodigoLineaCredito = GEN.CCODLINCRE ,DescripcionCIISolicitante =  B.cdesactivi
		,CodExpedienteCliente = ISNULL(EXPE.CCODEXPCLI, '') , CodigoCredito =FIA.CCODCTACRE, NumeroCartaFianza= FIA.CNROCARFIA
		--,FIA.CESTCARFIA
		,EstadoCartaFianza = EC.cDesEstCar , CodMotivo =  ISNULL(M.cCodMotFia,'X'), Motivo = ISNULL(M.cDesMotFia,'NO INDICA'), 
		ValorCartaFianza = NVALCARFIA ,MonedaCartaFianza = MON.CDESTIPMON			
		,ValorEnSoles = 
		CASE MON.cCodTipMon
		WHEN '1' THEN NVALCARFIA
		WHEN '2' THEN @nTipCambio * NVALCARFIA
		END 				
		,FechaProceso =  LEFT(CAST(FIA.dFecProces AS DATE),10) ,FechaSolicitud = LEFT(CAST(FIA.dFecSolFia AS DATE),10)
		,FechaInicioCarta = LEFT(CAST(FIA.DFECINIFIA AS DATE),10)
		,AnioSolicitud = YEAR(FIA.dFecSolFia) ,Mes = MONTH(FIA.dFecSolFia)
		,MesSolicitud = DATENAME(MONTH,FIA.dFecSolFia) -- DATENAME(MONTH,FIA.DFECINIFIA) 
		,FechaCancelacionCarta = LEFT(CAST(FIA.DFECCANFIA AS DATE),10) ,PlazoCartaFianza = FIA.NPLAOTOFIA 
		,DescripcionModificaciónCarta = MODCF.CDESMODFIA ,STC.cDesTipCre AS 'TipoCredito' ,STC.cDesSubTip AS 'SubTipoCredito'				
		,STC.cDesProCre AS 'ProductoCrediticio', STC.cDesSubcRE AS 'SubProductoCrediticio', CodigoClienteFavorable = FIA.CCODCLIENTE
		,NombreClienteFavorable = CLIFAV.CNOMCLIENTE 						
		,S.cCodOficin, Oficina = O.cDesOficin --,ZON.nCodZona
		,ZON.nCodZona ,Zona=ZON.cAbrZona ,FIA.cCodUSuAna AS 'CodAsesorActual'	,SP.cNomPerson AS 'NombreAsesorActual'		
									
--INTO #curTab01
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
	--SECTOR ECONOMICO
	LEFT JOIN gentsececon SE
		ON SE.cCodSecEco = CLITIT.cCodSecEco
	INNER JOIN GENTCodCiiu B
		ON CLITIT.cCodCiiu = B.ccodciiu	
	--inner join GENDCodCiiu C
		--on C.ccodciudet = CLITIT.cCodCiuDet	
	INNER JOIN [sipmpersonal] SP 					
		ON SP.cCodPerson = FIA.cCodUSuAna --cCodUsuPro		
	LEFT JOIN kpytmotcarfia M
		ON M.cCodMotFia = FIA.cCodMotFia  AND  M.lconEstado = 1																
WHERE -- FIA.CESTCARFIA IN ('K','G') AND
		--CLITIT.CNOMCLIENTE  LIKE '%CABE%ONO%' AND 
		--CLIFAV.CNOMCLIENTE LIKE '%GOB%REG%JU%'
		FIA.CNROCARFIA = '10700220145390'

		