
SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-05-01')	


SELECT 	Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 
		FechaNacimiento = ISNULL(LEFT(CAST(P.dFecNacCli AS DATE),10),0), Edad = ISNULL(DATEDIFF(YEAR,P.dFecNacCli,GETDATE()),0),
		CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes
		,Moneda = CASE CRE.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END 
		,TipoCambio = @nTipCambio
		,MontoDesembolsoSoles =	CASE CRE.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
									END		
		,MontoDesembSolesMasInteres = 
		CASE CRE.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes + CRE.nMonIntPro
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes + CRE.nMonIntPro * @nTipCambio
		END							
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
		,SaldoRefinanciado = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
										AND CRE.cCodRefina = 'S'
									THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)							
		,PlazoCuotaEnDias	= CRE.nNumDiaApr
		,CuotasAprobadas	= CRE.nNumCuoApr
		,DiasGracia			= CRE.nNumDiaGra
		,PlazoTotalEnDias	= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
		,Refinanciado = CASE CRE.cCodRefina 
							WHEN 'N' THEN 'NO' 
							WHEN 'S' THEN 'SI' 
						END						
		,Reestructurado = CASE CRE.cCodReestr
							WHEN 'N' THEN 'NO' 
							WHEN 'S' THEN 'SI' 
						   END		
		,Reprogramado = CASE CRE.cCodReprog
						WHEN 'N' THEN 'NO' 
						WHEN 'S' THEN 'SI' 
					    END
		,FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10) 
		,FechaReestructuracion =  ISNULL(LEFT(CAST(dFecResCre AS DATE),10),'')
		,FechaReprogramación = ISNULL(LEFT(CAST(dFecRepCre AS DATE),10),'')		
		,TipoMoneda			=
		CASE CRE.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
		END 	
		,D.cCondicCon
		,EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END		
		,DiasdeMora = CRE.nDiaAtrCre 	
		,MontoCapitalPagado	= CRE.nMonCapPag, MontoInteresAprobado = CRE.nMonIntPro ,MontoInteresAlaFecha = CRE.nMonIntFec 
		,MontoInteresPagado		=	CRE.nMonIntPag								
		,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')
		,TEM = CRE.nTasintCom, TipoCredito = STC.cDesTipCre 
		,SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre, SubProductoCrediticio = STC.cDesSubcRE  														
		,CodigoAsesor		=	CRE.cCodUsuAna ,NombreAsesor	=	SP.cNomPerson 	
		,CRE.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cDesZona																															
		,B.cCodTipGar, B.cCodGarCli ,DescripcionTipoGarantia = C.cdestipgar
		,CodigoGarante = B.CCODCLIENTE, NombreGarante = W.cNomCliente,
		CIUU = ISNULL(CLIM.cCodCiiu,'9999'), 
		DetalleCIUU = ISNULL(L.cdesactivi,'OTRAS ACTIVIDADES NO ESPECIFICADAS')

INTO #curLisCre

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
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 														
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre														
	LEFT JOIN KPYMSolicitud AA
		ON AA.cCodSolCre =	CRE.cCodSolCre	

	INNER JOIN KPYDGarLinCre B	
		ON CLI.cCodLinCre = B.cCodLinCre
	INNER JOIN GENDGARANTIA C
		ON C.CCODgarant = B.CCODTIPGAR
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] w
		ON w.cCodCliente = B.CCODCLIENTE
	INNER JOIN GENTCodCiiu L
		ON L.ccodciiu	=	CLIM.ccodciiu	
				
WHERE B.cCodEstGar = 'A' AND C.lconestado = '1' AND CRE.cEstCreCon IN ('F','H')
	AND L.ccodciiu IN ('1920','5131','5232')
ORDER BY CLIM.cNomCliente

-- (264,463 row(s) affected)


SELECT  Anio, Mes, NombreMes, 
		NroDocumento, CodigoCliente, NombreCliente, FechaNacimiento, Edad, 
		NroTelefono = ISNULL(CLI.cNroTelPer,''), DireccionCliente = C.cDirCliente, Departamento  = DEP.cNomDepart, 
		Provincia = PRO.cNomProvin, Distrito = dis.cNomDistri, NombreZona = Z.cNomZona,
		CodigoCredito, MontoDesembolso,
		Moneda, TipoCambio, MontoDesembolsoSoles, MontoDesembSolesMasInteres, SaldoCapital, SaldoVencido, SaldoJudicial,
		SaldoRefinanciado, PlazoCuotaEnDias, CuotasAprobadas, DiasGracia, PlazoTotalEnDias, Refinanciado, Reestructurado,
		Reprogramado, FechaDesembolso, FechaReestructuracion, FechaReprogramación, TipoMoneda, EstadoCredito, DiasdeMora, 
		MontoCapitalPagado, MontoInteresAprobado, MontoInteresAlaFecha, MontoInteresPagado, DestinoCredito, TEM, TipoCredito,
		SubTipoCredito, ProductoCrediticio, SubProductoCrediticio, CodigoAsesor, NombreAsesor, Oficina, Zona, 
		TipoGarantia = cCodTipGar, CodGarantia = cCodGarCli, DescripcionTipoGarantia, CodigoGarante, NombreGarante, CIUU, 
		DetalleCIUU

FROM #curLisCre A	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.CLIMCLIENTES CLI 
		ON CLI.cCodCliente = A.CodigoCliente	
	LEFT JOIN CMACHYOCLI_MANIANA.DBO.[CLIMDirecc] C				
		ON CLI.cCodCliente = C.cCodCliente AND C.bDirPredet = 1	 
	INNER JOIN [GenTDepartame] DEP
		ON DEP.cCodDepart = C.cCodDepart
	INNER JOIN [GentProvincia] PRO
		ON pro.cCodProvin = C.cCodProvin and pro.cCodDepart = C.cCodDepart 
	INNER JOIN [GentDistrito] DIS
		ON dis.cCodDistri = C.cCodDistri and DIS.cCodProvin = C.cCodProvin 
			AND dis.cCodDepart = C.cCodDepart			 	
				
	INNER JOIN GENTZona Z
		ON Z.cCodZona = C.cCodZona 
			AND Z.cCodDepart = C.cCodDepart
			AND Z.cCodProvin = C.cCodProvin
			AND Z.cCodDistri = C.cCodDistri
ORDER BY A.CodigoCliente

-- (708 row(s) affected)

/*
	
	SELECT * FROM GENTCodCiiu
	WHERE cdesactivi LIKE '%CALZA%'

	DROP TABLE #curLisCre

*/