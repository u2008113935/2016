
/*
	
	Buen día se solicita DATA con las siguientes características: CRÉDITOS CONSUMO VENCIDOS Y EN JUDICIAL: 
	•genero del cliente •edad •estado civil •carga familiar 
	•tipo de crédito •sub producto •monto desembolsado •saldo capital que paso a vencido •
	TEM •plazo (número de cuotas aprobadas) 
				•numero de cuota en la que paso a judicial 	
	•ingresos (formal e informal) •agencia •zona comercial 
	•tipo de garantía •asesor de negocio (GENERO, CATEGORIA) esta información al 30-06-2016. 

*/


-- 01

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01')								
					

SELECT	CodigoCliente = CLI.cCodCliente, 
		CodigoCredito = CRE.cCodCtaCre, 
		MontoDesembolso = CRE.nMonCapDes,
		Moneda = CASE CRE.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END ,
		TipoCambio = @nTipCambio ,
		MontoDesembolsoSoles =	CASE CRE.cCodTipMon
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
		,FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10)  
		,EstadoCredito		=	CRE.cEstCreCon		 	
		,CRE.cCodTipCre , CRE.cCodProduc , CRE.cCodSubPro 		
		,TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr
		,DiasAtraso = CASE WHEN CRE.NDIAATRCRE < 0 THEN 0
						   ELSE CRE.NDIAATRCRE END				    			
		,CodigoAsesor = CRE.cCodUsuAna, CRE.cCodOficin		
		,CLI.cCodLinCre , CLI.cCondicCon , CRE.cCodDesCre	

INTO #curTab01		-- DROP TABLE #curTab01
FROM [KPYMCRECONVEN] CRE 		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	
	
WHERE CRE.cCodTipCre = '03'
	AND CRE.cEstCreCon IN ('F','H')			
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre


--02

SELECT *
INTO #curTab02		-- DROP TABLE #curTab02
FROM #curTab01
WHERE SaldoCapital > 0

-- (135,038 row(s) affected)


-- 03 VALIDANDO

SELECT  Cuentas = COUNT(CodigoCredito) , NroClientes = COUNT(DISTINCT (CodigoCliente)) ,
		SaldoCapital = SUM(SaldoCapital) ,
		SaldoAtrasado = SUM(SaldoVencido) + SUM(SaldoJudicial)
FROM #curTab02

/*

	SELECT * FROM #curTab02
	-- (135,038 row(s) affected)

*/

-- 04

SELECT  A.CodigoCliente	, NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), NombreCliente = CLIM.cNomCliente,
		A.CodigoCredito , A.MontoDesembolso , A.Moneda , A.TipoCambio , A.MontoDesembolsoSoles , 
		A.MontoDesembSolesInteres	, A.SaldoCapital , A.SaldoVencido , A.SaldoJudicial	, A.SaldoRefinanciado	,
		A.FechaDesembolso ,  
		EstadoCredito = EC.cDescriEst,
		DetalleEstadoCredito			=
		 CASE A.EstadoCredito
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END ,	
		A.cCodTipCre	, A.cCodProduc , A.cCodSubPro , A.TEM	, A.CuotasAprobadas ,
		TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre ,		   	
		DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA') ,		
		A.CodigoAsesor , NombreAsesor =	SP.cNomPerson ,	
		Genero = CASE SP.cCodSexo 
					WHEN 'F' THEN 'FEMENINO'
					WHEN 'M' THEN 'MASCULINO' END, 
		A.cCodOficin , Oficina = O.cDesOficin , Zona = ZON.cAbrZona ,
		R.cDesAreaCmac,  Cargo = B.cDesCarPer , Categoria = ISNULL(DD.cDesClaSub,'') , R.cCodAreaCmac, B.cCodGruPer ,
		TipoActa = ISNULL(N.cCodTipAct,'SN'), DetalleTipoActa = ISNULL(N.cDesTipAct,'SIN NIVEL'), 
	    DesCorta = ISNULL(N.cDesCorta, 'SIN NIVEL') , 
		AnioIngJud = ISNULL(YEAR(J.dFecIngJud),''), MesIngJud = ISNULL(MONTH (J.dFecIngJud),''), 
		NombreMesIngJud = ISNULL(DATENAME(MONTH, J.dFecIngJud),''), 
		FecIngJud = ISNULL(LEFT(CAST(J.dFecIngJud AS DATE),10),''),
		A. cCodLinCre , A.cCondicCon , 	S.cCodSolCre				

INTO #curTab03		-- DROP TABLE #curTab03
FROM #curTab02 A
	INNER JOIN CMACHYOCLI.DBO.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.CodigoCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
			AND A.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = A.EstadoCredito
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.CodigoAsesor
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon	
		AND D.cCondicCon IN ('05','06','07','08','10','12')
	LEFT JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = A.cCodDesCre	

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
	
	LEFT JOIN KPYMSolicitud S
		ON S.cCodLinCre = A.cCodLinCre	
	LEFT JOIN KPYTTipActa N
		ON N.cCodTipAct = S.cCodTipAct  AND N.cCodOficin = A.cCodOficin AND N.lConEstado = 1		
	
	LEFT JOIN KJUMCreJudici J
		ON J.cCodCtaCre = A.CodigoCredito


CREATE NONCLUSTERED INDEX #curTab03_CodigoCliente_IXN ON #curTab03(CodigoCliente)
CREATE NONCLUSTERED INDEX #curTab03_NroDocumento_IXN ON #curTab03(NroDocumento)
CREATE NONCLUSTERED INDEX #curTab03_CodigoCredito_IXN ON #curTab03(CodigoCredito)
CREATE NONCLUSTERED INDEX #curTab03_cCodSolCre_IXN ON #curTab03(cCodSolCre)
CREATE NONCLUSTERED INDEX #curTab03_cCodLinCre_IXN ON #curTab03(cCodLinCre)


/*
	
	SELECT * FROM #curTab03

*/


-- 05 VALIDANDO

SELECT  Cuentas = COUNT(CodigoCredito) , NroClientes = COUNT(DISTINCT (CodigoCliente)) ,
		SaldoCapital = SUM(SaldoCapital) ,
		SaldoAtrasado = SUM(SaldoVencido) + SUM(SaldoJudicial)
FROM #curTab03


/*

SELECT	NumEva = V.nNumEvaMes, CRE.cCodSolCre, FecEvaCre = CONVERT(VARCHAR(12),V.dFecEvaCre,103)	 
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
INTO #curIngresos00		-- DROP TABLE #curIngresos00
FROM #curTab03 CRE 											
	LEFT JOIN KpyDEvaSolici E
        ON E.cCodSolCre = CRE.cCodSolCre
	LEFT JOIN KpyMEvaClient	V
		ON V.cCodClient = CRE.CodigoCliente AND E.nNumEvaMes = V.nNumEvaMes	
	INNER JOIN KpyDIngDeuInt CC
		ON CC.nNumEvaMes =  V.nNumEvaMes AND CC.cTipIngDeu = 'I'
	LEFT JOIN KpyMEvaSolMes MM
		ON MM.nNumEvaMes = V.nNumEvaMes
ORDER BY 1,2

*/

-- 06

SELECT * FROM #curTab03
-- (135,038 row(s) affected)


-- AGREGANDO GARANTIAS

SELECT  A.CodigoCliente , A.cCodLinCre , A.CodigoCredito ,
		B.cCodGarCli, B.cCodTipGar, DescripcionTipoGarantia = C.cdestipgar ,		
		EstadoGarantia = E.cDescriEst , CodigoGarantia = C1.cCodCliente, TitularGarantia = C1.cNomCliente  
INTO #curTab04
FROM #curTab03 A
	INNER JOIN KPYDGarLinCre b 			
		ON A.cCodLinCre = B.cCodLinCre				
			AND B.cCodEstGar = 'A'			
	INNER JOIN GENDGARANTIA C
		ON C.CCODgarant = B.CCODTIPGAR
			AND C.lconestado = 1
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C1 
		ON C1.cCodCliente = B.cCodCliente	
	INNER JOIN KPYTEstGarLin E
		ON E.cCodEstGar = B.cCodEstGar
--WHERE A.cCodLinCre = '0020114198'
ORDER BY A.CodigoCliente


SELECT * FROM #curTab04
-- (136,665 row(s) affected)

/*
	LEYENDA GARANTIAS
	
	SELECT cCodTipGar, DescripcionTipoGarantia
	FROM #curTab04
	GROUP BY cCodTipGar, DescripcionTipoGarantia
	ORDER BY cCodTipGar

*/

-- 07

SELECT  CodigoCredito ,
		NPCTS = CASE cCodTipGar WHEN 'NPCTS' THEN COUNT(cCodTipGar) ELSE  0 END,
		NPDCF = CASE cCodTipGar WHEN 'NPDCF' THEN COUNT(cCodTipGar) ELSE  0 END,
		NPDPF = CASE cCodTipGar WHEN 'NPDPF' THEN COUNT(cCodTipGar) ELSE  0 END,
		NPHIP = CASE cCodTipGar WHEN 'NPHIP' THEN COUNT(cCodTipGar) ELSE  0 END,
		NPHTE = CASE cCodTipGar WHEN 'NPHTE' THEN COUNT(cCodTipGar) ELSE  0 END,
		NPVEH = CASE cCodTipGar WHEN 'NPVEH' THEN COUNT(cCodTipGar) ELSE  0 END,
		NR2HI = CASE cCodTipGar WHEN 'NR2HI' THEN COUNT(cCodTipGar) ELSE  0 END,
		NRCON = CASE cCodTipGar WHEN 'NRCON' THEN COUNT(cCodTipGar) ELSE  0 END,		
		NRDIM = CASE cCodTipGar WHEN 'NRDIM' THEN COUNT(cCodTipGar) ELSE  0 END,
		NRDOI = CASE cCodTipGar WHEN 'NRDOI' THEN COUNT(cCodTipGar) ELSE  0 END,
		NRDON = CASE cCodTipGar WHEN 'NRDON' THEN COUNT(cCodTipGar) ELSE  0 END,
		NRNOG = CASE cCodTipGar WHEN 'NRNOG' THEN COUNT(cCodTipGar) ELSE  0 END,
		NRTPS = CASE cCodTipGar WHEN 'NRTPS' THEN COUNT(cCodTipGar) ELSE  0 END,			
		NRVEH = CASE cCodTipGar WHEN 'NRVEH' THEN COUNT(cCodTipGar) ELSE  0 END,		
		RPDCF = CASE cCodTipGar WHEN 'RPDCF' THEN COUNT(cCodTipGar) ELSE  0 END,				
		RPDPF = CASE cCodTipGar WHEN 'RPDPF' THEN COUNT(cCodTipGar) ELSE  0 END,				
		RPHIP = CASE cCodTipGar WHEN 'RPHIP' THEN COUNT(cCodTipGar) ELSE  0 END,				
		RPHTE = CASE cCodTipGar WHEN 'RPHTE' THEN COUNT(cCodTipGar) ELSE  0 END,		
		RPVEH = CASE cCodTipGar WHEN 'RPVEH' THEN COUNT(cCodTipGar) ELSE  0 END					
		
INTO #curTab05		-- DROP TABLE #curTab05
FROM #curTab04
GROUP BY  CodigoCredito, cCodTipGar
ORDER BY CodigoCredito -- CodigoCliente

/*

SELECT * FROM #curTab04 WHERE CodigoCredito = '107002101008176621'

SELECT * FROM #curTab05
WHERE CodigoCredito = '107002101008176621' --'107037101002851827'

-- (135,204 row(s) affected)

*/

-- 08 AGRUPANDO

SELECT  CodigoCredito, NPCTS = SUM(NPCTS), NPDCF = SUM(NPDCF), NPDPF = SUM(NPDPF), NPHIP = SUM(NPHIP), NPHTE = SUM(NPHTE), 
		NPVEH = SUM(NPVEH), NR2HI = SUM(NR2HI), NRCON = SUM(NRCON), NRDIM = SUM(NRDIM), NRDOI = SUM(NRDOI), NRDON = SUM(NRDON) ,
		NRNOG = SUM(NRNOG), NRTPS = SUM(NRTPS), NRVEH = SUM(NRVEH), RPDCF = SUM(RPDCF), RPDPF = SUM(RPDPF), RPHIP = SUM(RPHIP),
		RPHTE = SUM(RPHTE), RPVEH = SUM(RPVEH)
INTO #curTab06
FROM #curTab05
--WHERE CodigoCredito = '107002101008176621' --'107037101002851827'
GROUP BY CodigoCredito


-- 09 CONSOLIDANDO

SELECT * FROM #curTab03

SELECT * FROM #curTab06


SELECT A.* , B.*
FROM #curTab03 A	
	INNER JOIN #curTab06 B
		ON B.CodigoCredito = A.CodigoCredito
ORDER BY A.CodigoCliente


-- (135,038 row(s) affected) CORRECTO

--------------------------------

/*

SELECT * FROM KPYMGarLinCre 	 
 WHERE cCodEstGar = 'A'	AND cCodLinCre = '0020114198'

SELECT TOP 5 * FROM GENDGARANTIA C

*/

DROP TABLE #curTab01
DROP TABLE #curTab02
DROP TABLE #curTab03
DROP TABLE #curTab04
DROP TABLE #curTab05
DROP TABLE #curTab06

/*
		CredMicroempresa = 
		CASE WHEN A.cCodTipCre = '02' THEN COUNT(A.CCODCTACRE) ELSE  0 END,
	CredConsumo = 
		CASE WHEN A.cCodTipCre = '03' THEN COUNT(A.CCODCTACRE) ELSE 0 END,
	CredHipotecarios = 
		CASE WHEN A.cCodTipCre = '04' THEN COUNT(A.CCODCTACRE) ELSE 0 END,
	CredEmpSistFinanciera =
		CASE WHEN A.cCodTipCre = '09' THEN COUNT(A.CCODCTACRE) ELSE 0 END,
	CredGrandesEmpresa =
		CASE WHEN A.cCodTipCre = '11' THEN COUNT(A.CCODCTACRE) ELSE 0 END,
	CredMedianasEmpresas =
		CASE WHEN A.cCodTipCre = '12' THEN COUNT(A.CCODCTACRE) ELSE 0 END,
	CredPequeniaEmpresas = 
		CASE WHEN A.cCodTipCre = '13' THEN COUNT(A.CCODCTACRE) ELSE 0 END

*/