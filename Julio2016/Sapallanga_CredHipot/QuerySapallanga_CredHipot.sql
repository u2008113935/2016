
/*
	SELECT * FROM BaseSapallanga
	DROP TABLE BaseSapallanga

*/

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCamFij
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-08-01')								
					

SELECT	--TOP 20
		Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 		

		T.ApellidosNombres, T.Edad , T.DNI , T.Celular, T.Direccion, T.Distrito, T.Referencia, T.IngresosMensuales,
	
		CodigoSBS = CLIM.cCodSbs,
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 				
	
		CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes
		,Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END 
		,TipoCambio = @nTipCambio
		,MontoDesembolsoSoles =	CASE cre.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
									END		
		,MontoDesembSolesInteres = 
		CASE cre.cCodTipMon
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
		
		,FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10) 	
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
		,CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson 	
		,Oficina = O.cDesOficin	,Zona = ZON.cAbrZona , CodigoSolicitud = AA.cCodSolCre		

INTO #curTab01	-- DROP TABLE #curTab01
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[KPYMCRECONVEN] CRE 		
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			 
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre			

	INNER JOIN BaseSapallanga T
		ON T.DNI COLLATE SQL_Latin1_General_CP1_CI_AS = CLIM.cNroDocIde
				
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.KPYMSolicitud AA
		ON AA.cCodSolCre = CRE.cCodSolCre

WHERE CRE.cEstCreCon IN ('F','H')	
				
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre


/*
	SELECT * FROM #curTab01	
*/


/*
	SELECT * FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpydEpgEvaSol1	
	SELECT * FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpyMEvaSolMes

*/


/*

SELECT	A.nNumEvaMes, A.cCodSolCre,		
		C.cGirNegEva , B.nMonVentas,
		B.nOtrIngUef, B.cDesIngUef, B.nIngFueNeg, B.cDesOtrUef,
		DescripcionIngreso = BB.cDesIngDeu ,Monto = BB.nMonIngDeu, BB.cTipIngDeu
-- INTO #curEva01
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpyDEvaSolici A	 
	INNER JOIN #curTab01 T	
		ON T.CodigoSolicitud = A.cCodSolCre
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpydEpgEvaSol1 B
		ON B.nNumEvaMes = A.nNumEvaMes
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpyMEvaSolMes C
		ON C.nNumEvaMes = A.nNumEvaMes	
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpyDIngDeuInt BB
		ON BB.nNumEvaMes =  A.nNumEvaMes AND BB.cTipIngDeu = 'I'
ORDER BY A.nNumEvaMes



SELECT * 
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpyDIngDeuInt BB
WHERE BB.nNumEvaMes =  '1364524' AND BB.cTipIngDeu = 'I'		

*/

CREATE NONCLUSTERED INDEX #curTab01_CodigoSBS_IXN ON #curTab01(CodigoSBS)
CREATE NONCLUSTERED INDEX #curTab01_CodigoCliente_IXN ON #curTab01(CodigoCliente)


-- SBS

SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		
FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curTab01 B
		ON B.CodigoSBS = A.CCODSBS
ORDER BY A.CCODSBS 


CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)


SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		
FROM #curSBS00 A


CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)


SELECT  A.CCODSBS, A.CCODEMP, A.CTIPCRE, A.NSALDOS, A.CCALEMP				
INTO #curSBS02		
FROM HYO00402.CRICMACHYO_DIARIO.DBO.urirccsal A
	 INNER JOIN #curSBS01 B
		ON B.CCODSBS = A.CCODSBS
WHERE LEFT(A.CCTACON,4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426','7215','7225')	
	

CREATE NONCLUSTERED INDEX #curSBS02_CCODSBS_IXN ON #curSBS02 (CCODSBS)


CREATE TABLE curProd
(TCR CHAR(2),TCRI CHAR(100))

INSERT INTO curProd (TCR, TCRI) VALUES ('01', 'Créditos Soberanos')
INSERT INTO curProd (TCR, TCRI) VALUES ('02', 'Créditos a Entidades del sector público')
INSERT INTO curProd (TCR, TCRI) VALUES ('03', 'Créditos a Bancos multilaterales de desarrollo')
INSERT INTO curProd (TCR, TCRI) VALUES ('04', 'Créditos a Empresas del sistema financiero')
INSERT INTO curProd (TCR, TCRI) VALUES ('05', 'Créditos a Empresas de valores')
INSERT INTO curProd (TCR, TCRI) VALUES ('06', 'Créditos Corporativos')
INSERT INTO curProd (TCR, TCRI) VALUES ('07', 'Créditos a Grandes Empresas')
INSERT INTO curProd (TCR, TCRI) VALUES ('08', 'Créditos a Medianas Empresas')
INSERT INTO curProd (TCR, TCRI) VALUES ('09', 'Créditos a Pequeñas Empresas')
INSERT INTO curProd (TCR, TCRI) VALUES ('10', 'Créditos a Microempresas')
INSERT INTO curProd (TCR, TCRI) VALUES ('11', 'Créditos de Consumo revolventes')
INSERT INTO curProd (TCR, TCRI) VALUES ('12', 'Créditos de Consumo no revolventes')
INSERT INTO curProd (TCR, TCRI) VALUES ('13', 'Créditos Hipotecarios para vivienda')
INSERT INTO curProd (TCR, TCRI) VALUES ('99', 'Otros Productos')

-- SELECT * FROM curProd

SELECT  A.CCODSBS, A.CCODEMP, A.CTIPCRE, P.TCRI, A.NSALDOS, A.CCALEMP, B.cNomIFI
INTO #curSBS03	
FROM #curSBS02 A
	INNER JOIN HYO00402.CRICMACHYO_DIARIO.DBO.URIRCCMIFI B
		ON B.cCodIFI COLLATE SQL_Latin1_General_CP1_CI_AS = A.CCODEMP
	LEFT JOIN curProd P
		ON P.TCR COLLATE SQL_Latin1_General_CP1_CI_AS = A.CTIPCRE
ORDER BY A.CCODSBS


CREATE NONCLUSTERED INDEX #curSBS03_CCODSBS_IXN ON #curSBS03(CCODSBS)


SELECT  A.CCODSBS, A.CMESPRO, NumEnt = A.NCANENT, A.CCLAFIN, 
		Calif = CASE A.CCLAFIN 
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END, 											 	
		B.cNomIFI, B.TCRI, Saldo = B.NSALDOS, B.CCALEMP,
		CalifEnt = CASE B.CCALEMP	
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END 							
INTO #curSBS04	
FROM #curSBS01 A
	INNER JOIN #curSBS03 B
		ON B.CCODSBS = A.CCODSBS
ORDER BY A.CCODSBS


CREATE NONCLUSTERED INDEX #curSBS04_CCODSBS_IXN ON #curSBS04 (CCODSBS)

/*
	SELECT * FROM #curSBS04
	SELECT * FROM #curTab01
*/


SELECT  A.*, 
		B.CMESPRO, B.NumEnt, B.CCLAFIN, B.Calif, B.cNomIFI, B.TCRI, B.Saldo, B.CCALEMP, B.CalifEnt
INTO #curTab02		-- DROP TABLE #curTab02
FROM #curTab01 A
	INNER JOIN #curSBS04 B
		ON A.CodigoSBS = B.CCODSBS
ORDER BY A.Anio, A.Mes

/*
	SELECT * FROM #curTab02

*/

CREATE NONCLUSTERED INDEX #curTab02_CodigoSBS_IXN ON #curTab02 (CodigoSBS)
CREATE NONCLUSTERED INDEX #curTab02_CodigoCliente_IXN ON #curTab02 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curTab02_CodigoCredito_IXN ON #curTab02 (CodigoCredito)



SELECT  A.Anio, A.Mes, A.NombreMes, A.NombresApellidos, A.DNI, A.Celular, A.MeGustaria, A.CodigoSBS, A.NroDocumento, A.CodigoCliente,
		A.NombreCliente, DireccionCliente = C.cDirCliente, Departamento  = DEP.cNomDepart, Provincia = PRO.cNomProvin, 
		Distrito = dis.cNomDistri,  NombreZona = Z.cNomZona,
		
		A.CodigoCredito, A.MontoDesembolso, A.Moneda, A.TipoCambio, A.MontoDesembolsoSoles, A.MontoDesembSolesInteres,
		A.SaldoCapital, A.SaldoVencido, A.SaldoJudicial, A.SaldoRefinanciado, A.FechaDesembolso, A.EstadoCredito, A.TipoCredito,
		A.ProductoCredito, A.SubProductoCredito, A.TEM, A.CuotasAprobadas, A.DiasAtraso, A.DestinoCredito, A.CodigoAsesor, 
		A.NombreAsesor, A.Oficina, A.Zona, A.CMESPRO, A.NumEnt, A.CCLAFIN, A.Calif, A.cNomIFI, A.TCRI, A.Saldo, A.CCALEMP, A.CalifEnt
		
FROM #curTab02 A
	LEFT JOIN HYO00402.CMACHYOCLI_MANIANA.DBO.[CLIMDirecc] C				
		ON A.CodigoCliente = C.cCodCliente AND C.bDirPredet = 1	 
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GenTDepartame] DEP
		ON DEP.cCodDepart = C.cCodDepart
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GentProvincia] PRO
		ON pro.cCodProvin = C.cCodProvin and pro.cCodDepart = C.cCodDepart 
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GentDistrito] DIS
		ON dis.cCodDistri = C.cCodDistri and DIS.cCodProvin = C.cCodProvin 
			AND dis.cCodDepart = C.cCodDepart			 	
				
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.GENTZona Z
		ON Z.cCodZona = C.cCodZona 
			AND Z.cCodDepart = C.cCodDepart
			AND Z.cCodProvin = C.cCodProvin
			AND Z.cCodDistri = C.cCodDistri
ORDER BY A.Anio, A.Mes


/*
	DROP TABLE #curTab01
	DROP TABLE #curTab02 
	DROP TABLE #curSBS00
	DROP TABLE #curSBS01
	DROP TABLE #curSBS02
	DROP TABLE #curSBS03
	DROP TABLE #curSBS04
	
*/