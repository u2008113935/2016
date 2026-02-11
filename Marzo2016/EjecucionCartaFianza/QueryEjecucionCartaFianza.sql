		
/*
		Monto otorgado
		Comisión Cobrada
		Estado Carta Fianza
		Cta. Crédito
		Fecha de Otorgamiento
		Fecha de Cancelación
		Cod. Cliente
		Motivo de Carta Fianza
		Agencia Otorgada				
*/
		
	--01 SOLO CARTAS FIANZAS
	-- Drop table #tab01
	
SET LANGUAGE spanish;
	
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
	nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-04-01' )					


SELECT	CodigoClienteSolicitante = GEN.CCODCLIENTE ,NombreClienteSolicitante = CLITIT.CNOMCLIENTE 						 
		--SECTOR ECONOMICO
		--SE.cCodSecEco, 				
		,ActividadEconomicaSolicitante = ISNULL(SE.cDesSecEco,'No Registra') ,CodigoCIIUSolicitante = CLITIT.cCodCiiu 
		--,B.ccodciiu
		,CodigoLineaCredito = GEN.CCODLINCRE ,DescripcionCIISolicitante =  B.cdesactivi
		,CodExpedienteCliente = ISNULL(EXPE.CCODEXPCLI, '') ,CodigoCredito=FIA.CCODCTACRE, NumeroCartaFianza=CNROCARFIA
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
		,AnioSolicitud = YEAR(FIA.dFecSolFia) --YEAR(FIA.DFECINIFIA)
		,Mes = MONTH(FIA.dFecSolFia)
		,MesSolicitud = DATENAME(MONTH,FIA.dFecSolFia) -- DATENAME(MONTH,FIA.DFECINIFIA) 
		,FechaCancelacionCarta = LEFT(CAST(FIA.DFECCANFIA AS DATE),10) ,PlazoCartaFianza = FIA.NPLAOTOFIA 
		,DescripcionModificaciónCarta = MODCF.CDESMODFIA ,STC.cDesTipCre AS 'TipoCredito' ,STC.cDesSubTip AS 'SubTipoCredito'				
		,STC.cDesProCre AS 'ProductoCrediticio', STC.cDesSubcRE AS 'SubProductoCrediticio', CodigoClienteFavorable = FIA.CCODCLIENTE
		,NombreClienteFavorable =CLIFAV.CNOMCLIENTE 						
		--, S.cCodOficin
		,Oficina=O.cDesOficin--,ZON.nCodZona
		,Zona=ZON.cDesZona ,FIA.cCodUSuAna AS 'CodAsesorActual'	,SP.cNomPerson AS 'NombreAsesorActual'		
		--,CLITIT.cCodCiuDet --,C.ccodciudet ,c.cdesactivi							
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
WHERE FIA.CESTCARFIA IN ('K','G')
				--and left(cast(FIA.DFECINIFIA as date),10) >= '2013-01-01'													
				--and left(cast(FIA.dFecSolFia as date),10) >= '2014-07-01'
				--and left(cast(FIA.dFecSolFia as date),10) <= '2015-07-31'				
				--FIA.CCODCTACRE in  ('107070101000386780','107070101000384013')		
				--and ZON.nCodZona = '2'														

CREATE NONCLUSTERED INDEX #curTab01_CodigoCredito_IXN ON #curTab01(CodigoCredito)


-- (24,625 row(s) affected)			

/*
	
	SELECT cCodMotFia, cDesMotFia 
	FROM kpytmotcarfia 
	WHERE lconEstado = 1

	SELECT * FROM #curTab01
	

	DROP TABLE #curTab01		
	
	SELECT * FROM KPYTEstCarFia EC	
				
*/

-----------------------------------------------------------------------
			
--02 insertando la ultima comision
ALTER TABLE #curTab01
ADD Comision NUMERIC(14,4), FechaPag DATE
			
----------------------------cursor comision-----------------------
DECLARE @cCodCred CHAR(18) , @monpaggas MONEY, @fechapag DATE							
				
DECLARE cGarantiasUnion CURSOR FOR
	SELECT CodigoCredito FROM #curTab01 (NOLOCK)					

OPEN cGarantiasUnion
FETCH cGarantiasUnion INTO @cCodCred
WHILE (@@FETCH_STATUS=0)
BEGIN		
		
SET @monpaggas = ( SELECT ISNULL(nMonPagGas,0) FROM KPYDGasGenFia
				   WHERE cCodCtaCre = @cCodCred AND cCodTipGas = '11' AND cCondicPag = 'N' AND cCodEstGas = 'P'
						AND dFecPagGas IN ( SELECT MAX(dFecPagGas) FROM KPYDGasGenFia WHERE cCodCtaCre = @cCodCred
												   AND cCodTipGas = '11' AND cCondicPag = 'N' AND cCodEstGas = 'P'))											  			
						
SET @fechapag =  (SELECT MAX(dFecPagGas) FROM KPYDGasGenFia WHERE cCodCtaCre = @cCodCred AND cCodTipGas = '11'
						AND cCondicPag = 'N' AND cCodEstGas = 'P')
		  
UPDATE #curTab01							
SET Comision = @monpaggas , FechaPag = @fechapag
WHERE CodigoCredito = @cCodCred		  

FETCH cGarantiasUnion INTO @cCodCred
END
CLOSE cGarantiasUnion
DEALLOCATE cGarantiasUnion
-------------------------------------------------------------------
					

/*
	Select * from #curTab01
	WHERE FechaPag is null or comision is null
	-- CodigoCredito: 107045101000866280
*/
				

SELECT  AnioSolicitud, Mes, MesSolicitud
		,FechaProceso,FechaSolicitud,FechaInicioCarta,FechaCancelacionCarta
		,CodigoClienteSolicitante,NombreClienteSolicitante,ActividadEconomicaSolicitante
		,CodigoCIIUSolicitante,CodigoLineaCredito,DescripcionCIISolicitante,CodExpedienteCliente
		,CodigoCredito,NumeroCartaFianza,EstadoCartaFianza, CodMotivo, Motivo 
		,ValorCartaFianza,MonedaCartaFianza
		,ValorEnSoles,PlazoCartaFianza,DescripcionModificaciónCarta,TipoCredito
		,SubTipoCredito,ProductoCrediticio,SubProductoCrediticio,CodigoClienteFavorable
		,NombreClienteFavorable,Oficina,Zona,CodAsesorActual,NombreAsesorActual
		,Comision =  ISNULL(Comision,0), FechaPag = ISNULL(FechaPag,'')
FROM #curTab01
--Where  (FechaPag IS NOT NULL OR comision IS NOT NULL)
ORDER BY AnioSolicitud, Mes 

/*
	Select * from #tab01
	Order By FechaInicioCarta

*/

							
/*
				
	Drop table #curTab01	

*/



			