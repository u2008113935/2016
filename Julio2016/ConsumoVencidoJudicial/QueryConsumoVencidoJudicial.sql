
/*
	
	Buen día se solicita DATA con las siguientes características: CRÉDITOS CONSUMO VENCIDOS Y EN JUDICIAL: 
	•genero del cliente •edad •estado civil •carga familiar 
	•tipo de crédito •sub producto •monto desembolsado •saldo capital que paso a vencido •
	TEM •plazo (número de cuotas aprobadas) 
				•numero de cuota en la que paso a judicial 	
	•ingresos (formal e informal) •agencia •zona comercial 
	•tipo de garantía •asesor de negocio (GENERO, CATEGORIA) esta información al 30-06-2016. 

*/


SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
SELECT nTipCamFij
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01')								
					

SELECT	NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 						
		AnioIngJud = ISNULL(YEAR(J.dFecIngJud),''), MesIngJud = ISNULL(MONTH (J.dFecIngJud),''), 
		NombreMesIngJud = ISNULL(DATENAME(MONTH, J.dFecIngJud),''), 
		FecIngJud = ISNULL(LEFT(CAST(J.dFecIngJud AS DATE),10),''),
		CodigoCredito = CRE.cCodCtaCre, 
		MontoDesembolso = CRE.nMonCapDes,
		Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END ,
		TipoCambio = @nTipCambio ,
		MontoDesembolsoSoles =	CASE cre.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
									END ,		
		MontoDesembSolesInteres = 
		CASE cre.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes + CRE.nMonIntPro
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes + CRE.nMonIntPro * @nTipCambio
		END	,						
		SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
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
		,FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10) , D.cCondicCon
		,EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END					
		,TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre
		,TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr
		,DiasAtraso = CASE WHEN CRE.NDIAATRCRE < 0 THEN 0
						   ELSE CRE.NDIAATRCRE END				    	
		,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')		
		,CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson ,	
		R.cDesAreaCmac,  Cargo = B.cDesCarPer , Categoria = ISNULL(DD.cDesClaSub,'') , R.cCodAreaCmac, B.cCodGruPer
		,Oficina = O.cDesOficin	,Zona = ZON.cAbrZona 																															
		,NumEva = V.nNumEvaMes, CRE.cCodSolCre, FecEvaCre = CONVERT(VARCHAR(12),V.dFecEvaCre,103)
	 
		,CC.nMonIngDeu, CC.cDesIngDeu
		,DetalleIngreso = CASE CC.cCodRelCta
							WHEN 'T' THEN 'TITULAR'
							WHEN 'C' THEN 'CODEUDOR'
							ELSE 'NO REGISTRA'
						  END
		,TipoIngreso =  CASE CC.cTipIngres
							WHEN 'O' THEN 'OTROS'
							WHEN 'F' THEN 'FIJOS'
							ELSE 'NO REGISTRA'
						  END
		,CLI.cCodLinCre

INTO #curTab01
FROM [KPYMCRECONVEN] CRE 		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI.DBO.[CLIMCLIENTES] CLIM 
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
		
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = SP.cCodAreaCmac
	INNER JOIN SIPTCARGOPER B
		ON B.cCodGruPer = SP.cCodGruPer 
	LEFT JOIN [SIPDIncAsiPon] C  
		ON C.cCodPerson = SP.cCodPerson	AND C.cCodPeriodo = '2016/06'
			AND C.cCodSituac = 'A'	
	LEFT JOIN [SIPTClaSubNiv] DD 							
		ON	DD.cCodNivel = C.cCodNivel AND DD.cCodSubNiv = C.cCodSubNiv 
			AND DD.cCodClaSub = C.cCodClaSub AND DD.lConEstado = 1 
			AND DD.nCodPAPApr	=	8																		
				 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon	
	INNER JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre			

	LEFT JOIN KpyDEvaSolici E
        ON E.cCodSolCre = CRE.cCodSolCre
	LEFT JOIN KpyMEvaClient	V
		ON V.cCodClient = CLIM.cCodCliente AND E.nNumEvaMes = V.nNumEvaMes	

	INNER JOIN KpyDIngDeuInt CC
		ON CC.nNumEvaMes =  V.nNumEvaMes AND CC.cTipIngDeu = 'I'

	LEFT JOIN KpyMEvaSolMes MM
		ON MM.nNumEvaMes = V.nNumEvaMes

	LEFT JOIN KJUMCreJudici J
		ON J.cCodCtaCre = CRE.cCodCtaCre

WHERE CRE.cCodTipCre = '03'
	AND CRE.cEstCreCon IN ('F','H')		
	AND D.cCondicCon IN ('05','06','07','08','10','12')	
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre

/*

SELECT * FROM #curTab01

DROP TABLE #curTab01

-- (14,741 row(s) affected)

-- CodigoCliente : 107011028589  -- 6

*/


-- AGREGANDO GARANTIAS

SELECT  A.*
		, B.cCodGarCli, B.cCodTipGar, DescripcionTipoGarantia = C.cdestipgar		
		, MontoGravamen = ISNULL(B.nMonGraGarSol,0), EstadoGarantia = E.cDescriEst
		, CodigoGarantia = C1.cCodCliente, TitularGarantia = C1.cNomCliente 
FROM #curTab01 A
	INNER JOIN KPYDGarLinCre B	
		ON A.cCodLinCre = B.cCodLinCre				
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C1 
		ON C1.cCodCliente = B.cCodCliente	
	INNER JOIN KPYTEstGarLin E
		ON E.cCodEstGar = B.cCodEstGar
	INNER JOIN GENDGARANTIA C
		ON C.CCODgarant = B.CCODTIPGAR

WHERE B.cCodEstGar = 'A'		
ORDER BY A.AnioIngJud, A.MesIngJud, A.CodigoCredito


