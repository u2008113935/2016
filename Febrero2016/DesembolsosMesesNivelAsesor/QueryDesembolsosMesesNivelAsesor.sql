SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = 
(SELECT nTipCambio = nTipCamFij
 FROM GENTTipCambio
 WHERE left(cast(dFecTipCam as date),10) = '2015-11-01' )

		
SELECT	ROW_NUMBER() 
		OVER(PARTITION BY MONTH (CRE.DFECDESCRE)
		ORDER BY left(cast(CRE.dFecDesCre as date),10) ) AS Secuencia ,
		Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE),
		NombreMes =DATENAME(month, CRE.DFECDESCRE),				
		CodigoCliente = CLI.cCodCliente, 	
		CodigoCredito = CRE.cCodCtaCre,			
		CRE.cCodTipCre,
		TipoCredito = STC.cDesTipCre,
		SubTipoCredito = STC.cDesSubTip, 
		CRE.cCodProduc,
		ProductoCrediticio = STC.cDesProCre, 
		CRE.cCodSubPro,	
		SubProductoCrediticio = STC.cDesSubcRE, 						
		MontoDesemb = 				
			 CASE cre.cCodTipMon
				WHEN '1' THEN CRE.nMonCapDes  
				WHEN '2' THEN CRE.nMonCapDes * @nTipCamb
			 END, 					 			 
		Moneda =
			CASE cre.cCodTipMon
				WHEN '1' THEN  'SOLES'
				WHEN '2' THEN  'DOLARES'
			 END, 			
		TEM= CRE.nTasintCom,
		TipoTasa = CRE.cTipTasCom,
		DetalleTipoTasa =
			CASE  CRE.cTipTasCom
				WHEN 'TM' THEN 'ESPECIAL MAYOR'
				WHEN 'TT' THEN 'DE TABLA'
				WHEN 'TM' THEN 'DE ADMINISTRAC'
				WHEN 'TJ' THEN 'DE JEFATURA'
				When 'TG' THEN 'DE GERENCIA'
				When 'ES' THEN 'GER OPE/FINAN'
				ELSE CRE.cTipTasCom 
			END,			
		FechaDesembolsoCredito = left(cast(CRE.dFecDesCre as date),10),
		FechaCancelacionCredito = isnull(left(cast(CRE.dFecCulCre as date),10),''),
		PlazoInicial = CRE.nNumDiaApr,
		CuotasAprobadas = CRE.nNumCuoApr,
		DiasGracia = CRE.nNumDiaGra,
		FormaPago= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra),			
		PlazoHastaLaCanc=
				ISNULL(
				DATEDIFF(day,left(cast(CRE.dFecDesCre as date),10),left(cast(CRE.dFecCulCre as date),10)),''),
		DescripcionMotivoSalidaOperacion=ISNULL(M.cDesCotSalOpe,''),
		SaldoSoles=
			 CASE cre.cCodTipMon
				WHEN '1' THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
				WHEN '2' THEN (CRE.nMonCapDes - CRE.nMonCapPag) * @nTipCamb
			 END, 		
		SituacionCredito =
			 CASE CRE.cEstCreCon
				WHEN 'G' THEN 'CANCELADO' 
				ELSE D.cDesConCre
			 END,			
		O.cDesOficin, Zona = ZON.cDesZona,	
		cCodModCre = 'KPY'					
INTO #curListCredDesem
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre		
	INNER JOIN KPYTSUBTIPCRE STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN GENTOficinas O 
		ON O.cCodOficin = CRE.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN Gentofizonas GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN GentZonas ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			
	LEFT JOIN KPYDSalOpeCre S
		ON S.cCodCtaCre = CRE.cCodCtaCre AND S.lEstSalOpe = 1 
			AND S.dFecRegOpe = LEFT(CAST(CRE.dFecCulCre AS DATE),10)			
	LEFT JOIN KPYTMotSalOpe M
		ON M.cCodMotSalOpe = S.cCodMotSalOpe AND M.lEstMotSalOpe = 1				 														
WHERE CRE.cEstCreCon in ('F','H','G','I')					
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2015-10-01'
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) <= '2016-01-31'						
	

UNION ALL		

SELECT
	ROW_NUMBER() 
	OVER(PARTITION BY MONTH (PREN.dFecCreKpr)
	ORDER BY left(cast(PREN.dFecCreKpr as date),10) ) AS Secuencia, 
	Anio= year(PREN.dFecCreKpr), Mes = MONTH (PREN.dFecCreKpr),
	NombreMes =DATENAME(month, PREN.dFecCreKpr),	
	CodigoCliente = CLI.cCodCliente, 				
	CodigoCredito = PREN.cCodCtaKpr,							
	cCodTipCre = '03',
	TipoCredito = 'CONSUMO ',
	SubTipoCredito = 'PIGNORATICIOS',
	cCodProduc='13',			
	ProductoCrediticio = 'PRESTAMOS',		
	cCodSubPro = '16',		
	SubProductoCrediticio = 'CREDIJOYAS',						
	MontoDesemb = 
		CASE PREN.cCodTipMon
			WHEN '1' THEN PREN.nMonCreKpr
			WHEN '2' THEN @nTipCamb * PREN.nMonCreKpr
		END,							 			 
	Moneda =
		CASE PREN.cCodTipMon
			 WHEN '1' THEN  'SOLES'
			 WHEN '2' THEN  'DOLARES'
		END, 			
	TEM = PREN.nTasIntKpr,
	TipoTasa = 'TT',
	DetalleTipoTasa = 'DE TABLA',
	FechaDesembolsoCredito = LEFT(CAST(PREN.dFecCreKpr AS DATE),10),
	FechaCancelacionCredito = ISNULL(LEFT(CAST(PREN.dFecVenKpr AS DATE),10),''),				
	PlazoInicial = PREN.nDiaPlaKpr,
	CuotasAprobadas = PREN.nNumRenKpr,
	DiasGracia = 0,
	FormaPago = (PREN.nDiaPlaKpr * PREN.nNumRenKpr),
	PlazoHastaLaCanc =
		ISNULL(
		DATEDIFF(DAY,LEFT(CAST(PREN.dFecCreKpr AS DATE),10),left(cast(PREN.dFecVenKpr as date),10)),''),
	DescripcionMotivoSalidaOperacion = ISNULL(M.cDesCotSalOpe,''),
	SaldoSoles=
		CASE PREN.cCodTipMon
			WHEN '1' THEN PREN.nMonSalAct 
			WHEN '2' THEN PREN.nMonSalAct * @nTipCamb
		END, 		
	SituacionCredito = EC.cDesEstKpr,			 						
	O.cDesOficin,
	Zona = ZON.cDesZona,
	cCodModCre = 'KPR'		
FROM [KPRMCREPRENDA] PREN (NOLOCK)								 						
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = PREN.cCodCtaKpr
	INNER JOIN KPRTEstCredito  EC 			           
		ON EC.cCodEstKpr = PREN.cCodEstKpr
	INNER JOIN GENTOficinas O 
		ON O.cCodOficin = PREN.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN Gentofizonas GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN GentZonas ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = PREN.cCodUsuKpr					
	LEFT JOIN KPYDSalOpeCre S
		ON S.cCodCtaCre = PREN.cCodCtaKpr AND S.lEstSalOpe = 1 
		AND  S.dFecRegOpe = left(cast(PREN.dFecVenKpr as date),10)			
	LEFT JOIN KPYTMotSalOpe M
		ON M.cCodMotSalOpe = S.cCodMotSalOpe AND M.lEstMotSalOpe = 1
WHERE PREN.cCodEstKpr IN ('D','A','R','G','H')									
	AND LEFT(CAST(PREN.dFecCreKpr AS DATE),10) >= '2015-10-01'
	AND LEFT(CAST(PREN.dFecCreKpr AS DATE),10) <= '2016-01-31'			


SELECT *
FROM #curListCredDesem
ORDER BY FechaDesembolsoCredito ASC

--  DROP TABLE #curListCredDesem

	

