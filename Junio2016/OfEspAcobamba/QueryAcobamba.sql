
SET LANGUAGE spanish;
		
SELECT 	Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 		
		CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes
		,Moneda = CASE CRE.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END 										
		,CuotasAprobadas	= CRE.nNumCuoApr		
		,FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10) 		
		,CRE.cEstCreCon 	
		,EC.cDescriEst
		,D.cCondicCon
		,EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END		
		,DiasdeMora = CRE.nDiaAtrCre 			
		,TEM = CRE.nTasintCom, TipoCredito = STC.cDesTipCre 
		,SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre, SubProductoCrediticio = STC.cDesSubcRE  														
		,CodigoAsesor		=	CRE.cCodUsuAna ,NombreAsesor	=	SP.cNomPerson 	
		,CRE.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cDesZona																															

FROM [KPYMCRECONVEN] CRE 		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	LEFT JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.CLIMPERNAT P				
		ON P.cCodCliente = CLIM.CCODCLIENTE 	
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin -- AND  O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon		 														
		
WHERE CRE.cCodOficin = '033' AND CRE.cEstCreCon = 'I'