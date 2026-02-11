
/*
	Castagnetto Lemos Fiorella
	Fernández Arotaipe Eder
	Guzmán Maldonado Flor de María
	Marcos Orellana Cynthia Victoria
	Montes Cardenas, Ronal.

	SELECT * 
	FROM sipmpersonal
	WHERE cNomPerson LIKE '%Montes%Cardenas%'

*/


SET LANGUAGE spanish;
	--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
	nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam as date),10) ='2016-03-01')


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
		,TEM = CRE.nTasintCom	
		,SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
							THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
								* CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ELSE 1 END
							ELSE 0 END)	
		,SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
							THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ElSE 1 END
							ELSE 0 END)
		,SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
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
		,CodAsesorActual		=	CRE.cCodUsuAna 
		,NombreAsesorActual		=	SP.cNomPerson 						
		,CRE.cEstCreCon, EC.cDescriEst
		,EstadoCredito			=
			 CASE CRE.cEstCreCon
				WHEN 'G' THEN 'CANCELADO' 
				ELSE D.cDesConCre
			 END
				--,CRE.cIndNueRep					
		,DiasdeMora = CRE.nDiaAtrCre 																												
		,FechaSolicitud = LEFT(CAST(AA.dFecSolCre AS DATE),10) 
		,FechaAprobacion = LEFT(CAST(AA.dFecAprCre AS DATE),10) 

FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin -- and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna	
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon	
	INNER JOIN KPYMSolicitud AA
		ON AA.cCodSolCre		=	CRE.cCodSolCre
WHERE  CRE.cEstCreCon IN ('F','H','I')
		AND	CRE.cCodUsuAna IN ('ICASTA','EFERNR','FGUZMA','CMARCO','NMONTE')
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)