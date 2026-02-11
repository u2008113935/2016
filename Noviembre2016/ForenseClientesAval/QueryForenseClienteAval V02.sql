




SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-11-01'				
				)

SELECT  Anio =  YEAR(CRE.dFecDesCre), Mes = MONTH(CRE.dFecDesCre), NombreMes = DATENAME(MONTH,CRE.dFecDesCre),
		CLI.cCodCliente AS 'CodigoCliente', NroDocumento = CLIM.cNroDocIde,						
		CLIM.cNomCliente AS 'NombreCliente', 
		X.cCodLinCre, CodAval = X.cCodClient, AA.cNomCliente AS 'NombreAval', B.cDesRelCta, 
		CRE.cCodCtaCre,
		STC.cDesTipCre AS 'TipoCredito', STC.cDesSubTip AS 'SubTipoCredito', STC.cDesProCre AS 'ProductoCrediticio', 			 
		STC.cDesSubcRE AS 'SubProductoCrediticio', 	
		MontoDesembolso = CRE.nMonCapDes,
		Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				  END, 		
		TipoCambio = @nTipCambio,
		MontoDesembolsoSoles = 
					case cre.cCodTipMon
					WHEN '1' THEN CRE.nMonCapDes
					WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
					END,		
		SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
									THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
										* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),
		SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END),
		SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),											
		TEM = CRE.nTasintCom, TasaMoratoria =  CRE.nTasIntMor,
		PlazoCuotaEnDias = CRE.nNumDiaApr, CuotasAprobadas = CRE.nNumCuoApr,				 														 
		FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10),
		FechaCancelacion = ISNULL(LEFT(CAST(CRE.dFecCulCre AS DATE),10),''), 										
		--CRE.cEstCreCon, D.cCondicCon,
		EstadoCredito =
				 CASE CRE.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
		CodigoAsesor = CRE.cCodUsuAna , NombreAsesor = SP.cNomPerson ,	
		CRE.cCodOficin ,Oficina = O.cDesOficin, Zona = ZON.cAbrZona,
		DepartDomi = isnull(DEP1.cNomDepart,'NO INDICADO'),
		ProvinDomi = isnull(PRO1.cNomProvin,'NO INDICADO'),
		DistriDomi = isnull(DIS1.cNomDistri,'NO INDICADO'),
		TelefonoCliente = CLIM.cNroTelPer ,Direccion = DC.cDirCliente , ReferenDirecc = isnull(DC.cDirCliRef,''),
		ZonaNDomi = Z.cNomZona 		

--FROM KPYMCRECONVEN CRE
FROM CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 	
	
	LEFT JOIN [GENMCRECLI] CLI 
		ON CLIM.cCodCliente = CLI.cCodCliente
	
	LEFT JOIN KPYMCRECONVEN CRE		
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	
	LEFT JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	
	LEFT JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	LEFT JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	
	LEFT JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	LEFT JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	LEFT JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna	
	
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon
				
	LEFT JOIN CMACHYOCLI_MANIANA.dbo.[CLIMDirecc] DC							
		ON DC.cCodCliente = CLIM.CCODCLIENTE and DC.bDirPredet = '1'
	LEFT JOIN [GenTDepartame] DEP1
		ON DEP1.cCodDepart = DC.cCodDepart
	LEFT JOIN [GentProvincia] PRO1
		ON pro1.cCodProvin = DC.cCodProvin and pro1.cCodDepart = DC.cCodDepart
	LEFT JOIN [GentDistrito] DIS1
		ON dis1.cCodDistri = DC.cCodDistri	 and dis1.cCodProvin = DC.cCodProvin 
			and dis1.cCodDepart = DC.cCodDepart	
	
	LEFT JOIN GENTZona Z
		ON Z.cCodZona = DC.cCodZona 
			AND Z.cCodDepart = DC.cCodDepart
			AND Z.cCodProvin = DC.cCodProvin
			AND Z.cCodDistri = DC.cCodDistri			
		
	LEFT JOIN KPYTCREMULCLI X
		ON X.cCodLinCre = CLI.cCodLinCre
	LEFT JOIN GENTTipRelCta B
		ON X.cCodRelCta = B.cCodRelCta

	LEFT JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] AA
		ON AA.cCodCliente = X.cCodClient

	LEFT JOIN CMACHYOCLI_MANIANA.dbo.[CLIMDirecc] DC1							
		ON DC1.cCodCliente = AA.cCodCliente and DC1.bDirPredet = '1'
	LEFT JOIN [GenTDepartame] DEP11
		ON DEP11.cCodDepart = DC1.cCodDepart
	LEFT JOIN [GentProvincia] PRO11
		ON pro11.cCodProvin = DC1.cCodProvin and pro11.cCodDepart = DC1.cCodDepart
	LEFT JOIN [GentDistrito] DIS11
		ON dis11.cCodDistri = DC1.cCodDistri and dis11.cCodProvin = DC1.cCodProvin 
			and dis11.cCodDepart = DC1.cCodDepart	

WHERE CLIM.cNomCliente LIKE 'FLORE%TITO%'
--WHERE CLIM.cNomCliente LIKE 'peña%garcia%ivan%'
	--AND CRE.cEstCreCon IN ('F','H','G')
	--AND AA.cNomCliente LIKE '%FLORES%'
	--AND DEP1.cNomDepart LIKE '%HUANCAVELICA%'
	--AND DIS1.cNomDistri LIKE '%CUENCA%'
	--AND CRE.nMonCapDes = 10000
ORDER BY CLIM.cCodCliente


/*

SELECT
	DepartDomi = isnull(DEP1.cNomDepart,'NO INDICADO'),
	ProvinDomi = isnull(PRO1.cNomProvin,'NO INDICADO'),
	DistriDomi = isnull(DIS1.cNomDistri,'NO INDICADO')

FROM [GenTDepartame] DEP1		
	INNER JOIN [GentProvincia] PRO1
		ON pro1.cCodDepart = DEP1.cCodDepart
	INNER JOIN [GentDistrito] DIS1
		ON dis1.cCodDepart = PRO1.cCodDepart		
WHERE DEP1.cNomDepart = 'HUANCAVELICA' 
	AND DIS1.cNomDistri = 'CUENCA'

*/
	

/*

SELECT * FROM KPYTCREMULCLI WHERE cCodClient = '107014618117'
SELECT * FROM GENTTipRelCta


SELECT
			A.cCodLinCre,B.cCodRelCta,B.cDesRelCta												
			--,C.*
FROM KPYTCREMULCLI A							
	INNER JOIN GENTTipRelCta B
		ON A.cCodRelCta = B.cCodRelCta
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente 

WHERE B.cCodSistema = 'KPY'						
	AND B.cCodRelCta in ('E','G','B','N')

*/