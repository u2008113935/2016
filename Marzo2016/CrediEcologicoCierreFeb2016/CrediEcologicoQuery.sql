
	/*
		cCodCliente,	cNomCliente,	cCodCtaCre,	nMonCapDes,	CCODSOLCRE,	nMonSalCap,	nplazo,	dFecDesCre,
		cDesTipMon,	cDesOficin,	cDesTipCre,	cDesProCre,	cDesSubCre,	cDesConven,	cCodUsuAna,	cDescriEst,	CapDes,
		cIndNueRep,	nMonCapPag,	nMonIntPag,	nMonMorPag,	nMonGasPag,	nMonIntPro,	cEstCreCon,	nDiaAtrCre,	cEstCreCon,
		nMonSalCap,	nMonVen,	nMonJud,	nMonCapPag,	cDescriDes,	CDESTIPDES,	NMONTIPDES,	nTasIntCom		
	
		Información de los créditos otorgados como Crediecológico, en adjunto te envío un ejemplo de los campos
		requeridos, se requiere todos los créditos otorgados tanto vigentes como cancelados, desde el 2012, 2013,
		2014 y 2015.	
	*/

SET LANGUAGE spanish;
	--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
	nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam as date),10) ='2016-04-01')

	
-- Select * into #tab01 from (

SELECT 	Anio				=	YEAR(CRE.DFECDESCRE)
		,Mes				=	MONTH (CRE.DFECDESCRE)
		,NombreMes			=	DATENAME(month, CRE.DFECDESCRE)	
		,CodigoCliente		=	CLI.cCodCliente		
		,NombreCliente		=	CLIM.cNomCliente								
		,CodigoCredito		=	CRE.cCodCtaCre																				
		,MontoDesembSoles	= 
		CASE cre.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
		END						
		,CodigoSolicitud	=	BB.cCodSolCre
		,MontoProductoEcologico = BB.nMonProEco
		,TEM = CRE.nTasintCom	
		,DestinoCredito			=	ISNULL(D2.cDescriDes,'NO REGISTRA')
		,DD.cDesTipDes									
		,SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
							THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
								* CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ELSE 1 END
							ELSE 0 END)
				/*
				,SaldoVig = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.cCodRefina = 'N'
									THEN CRE.nMonSalNor * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)
				*/
		,nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
							THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ElSE 1 END
							ELSE 0 END)
		,SaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
								* CASE WHEN CRE.cCodTipMon = '2'
							THEN @nTipCambio ELSE 1 END
							ELSE 0 END)	
		,PlazoCuotaEnDias	= CRE.nNumDiaApr
		,CuotasAprobadas	= CRE.nNumCuoApr
		,DiasGracia			= CRE.nNumDiaGra
		,PlazoTotalEnDias	= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
		,FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10) 
		,TipoMoneda			=
			CASE CRE.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
			END 	
		,Oficina = O.cDesOficin	
		,Zona = ZON.cDesZona									
		,TipoCredito			=	STC.cDesTipCre 
		,SubTipoCredito			=	STC.cDesSubTip 			 
		,ProductoCrediticio		=	STC.cDesProCre  			 
		,SubProductoCrediticio	=	STC.cDesSubcRE  										
				--	,C.cCodConven
		,DescripcionConvenio	=	C.cDesConven
		,CodAsesorActual		=	CRE.cCodUsuAna 
		,NombreAsesorActual		=	SP.cNomPerson 						
				--,CRE.cEstCreCon
		,EstadoCredito			=
			 CASE CRE.cEstCreCon
				WHEN 'G' THEN 'CANCELADO' 
				ELSE D.cDesConCre
			 END
				--,CRE.cIndNueRep					
		,DiasdeMora = CRE.nDiaAtrCre 
				/*
				,MontoCapitalPagado		=	CRE.nMonCapPag		
				,MontoInteresAprobado	=	CRE.nMonIntPro 
				,MontoInteresAlaFecha	=	CRE.nMonIntFec 
				,MontoInteresPagado		=	CRE.nMonIntPag				
				,MontoGastoAprobado		=	CRE.nMonGasPro		
				,MontoGastosPagados		=	CRE.nMonGasPag		
				,MontoMoraProgramada	=	CRE.nMonMorPro		
				,MontoMoraPagada		=	CRE.nMonMorPag																										 				
				*/																																	
				--	,AA.dFecSolCre,
									
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	LEFT JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin -- and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna	
				--condicion credito 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 														
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre										
	/*
	INNER JOIN KPYMSolicitud AA
		ON AA.cCodSolCre		=	CRE.cCodSolCre
	*/
	INNER JOIN KPYDProEcolog BB
		ON 	BB.cCodSolCre	=	CRE.cCodSolCre --AA.cCodSolCre
	LEFT JOIN KPYTTipDesCre DD
		ON DD.cCodDesCre		=	BB.cCodDesCre	AND		DD.lEstTipDes	=	'1'
	LEFT JOIN KPYMConvenios C
		ON C.cCodConven = CRE.cCodConven 											
WHERE CRE.cEstCreCon IN ('F','H','G','I')	
	AND (DD.cDesTipDes LIKE '%WATERCREDIT%' OR DD.cDesTipDes LIKE '%MIBAÑO%')																 
	/*
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2016-02-01'
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) <= '2016-02-29'
	*/
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)



	/*
			SELECT * FROM KPYTTipDesCre WHERE lEstTipDes = '1' 
			AND (cDesTipDes LIKE '%WATERCREDIT%' OR cDesTipDes LIKE '%MIBAÑO%' OR cDesTipDes LIKE '%CREDIECOLOGICO%')										
				
			SELECT * FROM KPYTDesCreCon WHERE cDescriDes LIKE '%ECOL%'
			
			SELECT cCodDesCre,* FROM KPYTParOtoCre WHERE cCodDesCre = '4'
			SELECT cCodDesCre,* FROM KPYTTipCreEco

			SELECT * FROM KPYTSolSubTipDes A
			SELECT * FROM KPYDSubTipDes B	
			
	*/