
SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-04-01')								
					

SELECT	Anio	=	YEAR(CRE.DFECDESCRE)
		--,Mes				=	MONTH (CRE.DFECDESCRE)
		,NombreMes			=	DATENAME(month, CRE.DFECDESCRE)	
		,CodigoCliente		=	CLI.cCodCliente		
		,NombreCliente		=	CLIM.cNomCliente								
		,CodigoCredito		=	CRE.cCodCtaCre																				
		,MontoDesembSoles	= 
		CASE cre.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
		END						
		,CodigoSolicitud	=	AA.cCodSolCre
		,MontoProductoEcologico = X.nMonSolSubTipDes
		,DestinoCredito			=	ISNULL(D2.cDescriDes,'NO REGISTRA')
		,DetalleDestino = DD.cDesTipDes					
		,DetalleSubDestino = Y.cDesCorSubTipDes		
		,TEM = CRE.nTasintCom	
		,TipoCredito			=	STC.cDesTipCre 
		,SubTipoCredito			=	STC.cDesSubTip 			 
		,ProductoCrediticio		=	STC.cDesProCre  			 
		,SubProductoCrediticio	=	STC.cDesSubcRE  										
		--,C.cCodConven
		,DescripcionConvenio	=	C.cDesConven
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
		,nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END)
		,SaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)
		,SaldoRef = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
										AND CRE.cCodRefina = 'S'
									THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)					
		*/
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
		,CodAsesorActual		=	CRE.cCodUsuAna 
		,NombreAsesorActual		=	SP.cNomPerson 	
		,Oficina = O.cDesOficin	
		,Zona = ZON.cDesZona																					
		--,CRE.cEstCreCon																										 																																				
		--,AA.dFecSolCre,									
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 														
	INNER join KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre														
	INNER JOIN KPYMSolicitud AA
		ON AA.cCodSolCre		=	CRE.cCodSolCre
	INNER JOIN KPYDTipDesCre DET 						   
		ON DET.ccodsolcre = AA.ccodsolcre				             				
	INNER JOIN KPYTTipDesCre DD				   
		ON DD.cCodTipDes	=   DET.cCodTipDes
			--AND	DD.lEstTipDes	=	'1'			
	LEFT JOIN KPYMConvenios C
		ON C.cCodConven = CRE.cCodConven 
		
	INNER JOIN KPYDSubTipDes X			   
			ON X.cCodSolCre = CRE.cCodSolCre			
			--AND X.cCodDesCre = CRE.cCodDesCre --@x_cCodDesCre
			--AND X.cCodTipDes = DET.cCodTipDes --@x_cCodTipDes
			AND X.lConEstado = 1
	LEFT JOIN KPYTSolSubTipDes Y			  
		ON Y.cCodSubTipDes = X.cCodSubTipDes
			AND Y.cCodSolSubTipCre = X.cCodSolSubTipCre			
			AND Y.lConEstado = 1	
	--INNER JOIN KPYDProEcolog BB
		--ON 	BB.cCodSolCre	=	CRE.cCodSolCre 		
/*
	SELECT TOP 2 * FROM KPYTSolSubTipDes A
	SELECT TOP 2 * FROM KPYDSubTipDes B	
*/			
WHERE CRE.cEstCreCon IN ('F','H','G','I')	
	AND DD.cDesTipDes LIKE '%WATER%'																																		
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre

-- 25

-- SELECT * FROM KPYTTipDesCre DD WHERE cDesTipDes LIKE '%MI%BA%'
-- SELECT * FROM KPYTTipDesCre DD WHERE cDesTipDes LIKE '%water%'
-- SELECT * FROM KPYDSubTipDes WHERE lConEstado = 1
-- SELECT * FROM KPYTSolSubTipDes WHERE lConEstado = 1

/**************************************************************************************************************************************************** 
* Objetivo				: Lista las soluciones de un sub tipo de Destin de Crédito (Ej: MIBAÑO y WATERCREDIT).   
* Escrito por			: HERBERT VARGAS
* Email/Movil/Phone		: hvargas@cajahuancayo.com.pe         
* Fecha creación		: 2015.10.14          
* Modificaciones:            
*	Fecha		Responsable		Descripcion del cambio   
	EXEC KPY_LisSolSubTipDes_sp
		@x_cCodSolCre = '0020041378',
		@x_cCodDesCre = '5',
		@x_cCodTipDes = '69',
		@x_cCodTipDesSan = 'B'
*****************************************************************************************************************************************************/
--SELECT	cCodSolCre = @x_cCodSolCre,cCodDesCre=@x_cCodDesCre,cCodTipDes=@x_cCodTipDes,
--			A.cCodSubTipDes,
--			A.cDesSubTipDes,
--			lIndMar =	CASE
--							WHEN ISNULL(B.nMonSolSubTipDes,0.00)  = 0.00 THEN CAST(0 AS BIT)
--							ELSE CAST(1 AS BIT)
--						END,
--			nMonPro = ISNULL(B.nMonSolSubTipDes,0.00),
--			A.cCodSolSubTipCre
--FROM KPYTSolSubTipDes A
--	LEFT JOIN KPYDSubTipDes B
--		ON A.cCodSubTipDes = B.cCodSubTipDes
--				AND A.cCodSolSubTipCre = B.cCodSolSubTipCre
--				AND A.lConEstado = 1
--				AND B.lConEstado = 1
--				AND B.cCodSolCre = @x_cCodSolCre
--				AND B.cCodDesCre = @x_cCodDesCre
--				AND B.cCodTipDes = @x_cCodTipDes
--END
--**************************************************************************************************************************************************
