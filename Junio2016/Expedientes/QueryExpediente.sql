

SELECT 	NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 
		E.cCodExpCli, CodigoCredito = CRE.cCodCtaCre,  TipoCredito = STC.cDesTipCre 
		,SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre, SubProductoCrediticio = STC.cDesSubcRE  														
		,CodigoAsesor		=	CRE.cCodUsuAna ,NombreAsesor	=	SP.cNomPerson 	
		,CRE.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cDesZona																																	
FROM [KPYMCRECONVEN] CRE 		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente	
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			 	
	LEFT JOIN CMACHYOCLI.DBO.CLIDExpediente E
		ON E.cCodClient = CLI.cCodCliente	
WHERE E.CTIPEXPCLI='K' AND E.lconEstado = 1 	
	AND CRE.cCodCtaCre IN (
'107013101004191222',
'107013101004295401',
'107013101004381087',
'107013101004439120'

--'107002101004228148'
/*
'107013101004145504',
'107013101004191222',
'107013101004387055',
'107013101004206009',
'107002101009639294'
*/
)