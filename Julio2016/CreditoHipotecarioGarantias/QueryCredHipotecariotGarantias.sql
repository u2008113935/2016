
	/*
		SOLICITO UN REPORTE DE CRÉDITOS HIPOTECARIOS VIGENTES CUYO DATOS DE GARANTÍAS 
		CONTEMPLEN EL SIGUIENTE DATO: 
			URB. LAGO VERDE / URBANIZACIÓN LAGO VERDE. 
			ZONA CENTRO FECHAS DE DESEMBOLSO 01.01.2010.

	*/


SET LANGUAGE spanish;
--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
	nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01' )				


-- Drop table #tab01
	
SELECT  Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
		,NombreMes = DATENAME(MONTH, CRE.DFECDESCRE)
		,CLI.cCodCliente AS 'CodigoCliente'		
		,CLIM.cNomCliente AS 'NombreCliente'
		,CRE.cCodCtaCre AS 'CodigoCredito'
		,CLI.cCodLinCre
		--,CRE.cCodTipCre
		,STC.cDesTipCre AS 'TipoCredito'
		,STC.cDesSubTip AS 'SubTipoCredito'
		--,CRE.cCodProduc
		,STC.cDesProCre AS 'ProductoCrediticio' 
		--,CRE.cCodSubPro	
		,STC.cDesSubcRE AS 'SubProductoCrediticio' 							
		--Datos del credito			
		,CRE.nMonCapDes AS 'MontoDesembolso' 
		,(CRE.nMonCapDes - CRE.nMonCapPag) AS 'SaldoCapital'
		,CASE cre.cCodTipMon
		 WHEN '1' THEN 'SOLES'
		 WHEN '2' THEN 'DOLARES'
		 END AS 'Moneda'
		,SaldoCapitalenSoles = 
		 CASE cre.cCodTipMon
		 WHEN '1' THEN (CRE.nMonCapDes - CRE.nMonCapPag)
		 WHEN '2' THEN @nTipCambio * (CRE.nMonCapDes - CRE.nMonCapPag)
		 END					
		,FechaAprobacion = LEFT(CAST(S.dFecAprCre AS DATE),10)	
		,LEFT(CAST(CRE.dFecDesCre AS DATE),10) AS 'FechaDesembolsoCredito'				
		,TEM=CRE.nTasintCom	
		,NumeroCuotas=CRE.nNumCuoApr										 
		--,CRE.cEstCreCon
		--,EC.cDescriEst AS 'EstadoCredito'
		,EstadoCredito =
		 CASE CRE.cEstCreCon
		 WHEN 'G' THEN 'CANCELADO' 
		 ELSE D.cDesConCre
		 END
		,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')
		--,FechaConstitGarantRRPP = ISNULL(left(cast(C.dFecConsGar as date),10),'') 
		--,B.cCodGarCli
		--,O.cCodOficin
		,Oficina = O.cDesOficin							
		--,ZON.nCodZona
		,Zona = ZON.cDesZona			
		--Datos del Cliente					
		,CRE.cCodUsuAna AS 'CodAsesorActual'
		,SP.cNomPerson AS 'NombreAsesorActual'			
INTO #curTab01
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
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 
	INNER JOIN KPYMSolicitud S
		ON S.cCodSolCre = CRE.cCodSolCre	
		
	LEFT JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre															
														
WHERE CRE.cEstCreCon in ('F','H')					
		AND (CRE.cCodTipCre = '04' AND STC.lEstado = '1')			
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)
	

-- SELECT * FROM #curTab01

-- (3,161 row(s) affected)


SELECT  A.*
		, B.cCodTipGar, B.cCodGarCli
		, PartidaInsRegPub = ISNULL(C.ccodficreg,'') 
		, FechaConstitGarantRRPP = ISNULL(LEFT(CAST(C.dFecConsGar AS DATE),10),'')
		, MontoGravamen = ISNULL(B.nMonGraGarSol,0)
		, EstadoGarantia = E.cDescriEst
		, C1.cCodCliente, TitularGarantia = C1.cNomCliente
		, Direccion = D.cDirCliente	,Referencia = D.cDirCliRef 
		, NombreZona = Z.cNomZona --,NombreVia = V.cNomViaAcc
		--,D.cCodZona ,ZO.cNomZona ,D.cCodDepart
		, DE.cNomDepart --,D.cCodProvin
		, PR.cNomProvin --,D.cCodDistri
		, DI.cNomDistri				
FROM #curTab01 A
	INNER JOIN KPYDGarLinCre B	
		ON A.cCodLinCre = B.cCodLinCre			
	INNER JOIN CMACHYOCLI_MANIANA.DBO.CliMGarFisHipCli C
		ON C.cCodCliente = B.cCodCliente
		AND C.cCodGarCli = B.cCodGarCli 
		AND C.dFecConsGar IS NOT NULL				
	INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C1 
		ON C1.cCodCliente = B.cCodCliente
	LEFT JOIN CMACHYOCLI_MANIANA..CLIMGarCliente G
		ON G.cCodCliente = B.cCodCliente 
		AND G.cCodTipGar = B.cCodTipGar 
		AND G.cCodGarCli = B.cCodGarCli
	LEFT JOIN CMACHYOCLI_MANIANA..CLIDDirGarant D
		ON D.cCodCliente = B.cCodCliente 
		AND D.cCodGarCli = B.cCodGarCli 
	INNER JOIN GENTDepartame DE
		ON DE.cCodDepart = D.cCodDepart
	INNER JOIN GENTProvincia PR
		ON PR.cCodProvin = D.cCodProvin 
		AND PR.cCodDepart = D.cCodDepart
	INNER JOIN GENTDistrito DI 
		ON DI.cCodDistri = D.cCodDistri 
		AND DI.cCodDepart = D.cCodDepart 
		AND DI.cCodProvin = D.cCodProvin
	/*
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201602.dbo.GENTViaAcc V
		ON V.cCodViaAcc = D.cCodViaAcc 
		AND V.cCodTipVia = D.cCodTipVia AND V.cCodDepart = D.cCodDepart AND V.cCodProvin = D.cCodProvin
	*/
	INNER JOIN GENTZona Z
		ON Z.cCodZona = D.cCodZona 
		AND Z.cCodDepart = D.cCodDepart AND Z.cCodProvin = D.cCodProvin AND Z.cCodDistri = D.cCodDistri
	INNER JOIN KPYTEstGarLin E
		ON E.cCodEstGar = B.cCodEstGar

WHERE -- B.cCodTipGar != 'PEFIS' AND 				
		B.cCodEstGar = 'A'	
		-- AND (D.cDirCliente LIKE '%lago%ve%' OR D.cDirCliRef LIKE '%lago%ve%'
		-- OR V.cNomViaAcc LIKE '%lago%ve%' OR Z.cNomZona LIKE '%lago%ve%'  )
		-- AND A.CodigoCliente = '107012377485'
		--AND B.nMonGraGarSol IS NULL
ORDER BY A.Anio,A.Mes

-- 3213

/*
	DROP TABLE #curTab01

	SELECT *
	FROM CMACHYOCLI_MANIANA.DBO.CliMGarFisHipCli
	WHERE cCodCliente = '107010870106'

	SELECT * FROM KPYDGarLinCre WHERE cCodLinCre = '0060037994' -- '0700006927'

	SELECT cCodEstGar FROM KPYDGarLinCre GROUP BY cCodEstGar

	SELECT * FROM CMACHYOCLI_MANIANA..CLIMGarCliente 
	WHERE cCodCliente = '107013323476' AND cCodTipGar = 'NPHIP' AND cCodGarCli = '002'
	
	SELECT * FROM KPYTEstGarLin

	/*
	cCodCliente = '107012377485'
	107012377485
	107012377485
	*/
*/
	


