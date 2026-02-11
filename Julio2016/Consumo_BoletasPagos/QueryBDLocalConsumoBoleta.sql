



SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
SELECT nTipCamFij
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01')								
					

SELECT	
		Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), CLIM.cCodSbs,
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 		
		DireccionCliente = C.cDirCliente, Departamento  = DEP.cNomDepart, Provincia = PRO.cNomProvin, Distrito = dis.cNomDistri, 
		NombreZona = Z.cNomZona,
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

INTO curTab01
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYMCRECONVEN] CRE 		
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			 
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre			

	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpyDEvaSolici E
        ON E.cCodSolCre = CRE.cCodSolCre
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpyMEvaClient	V
		ON V.cCodClient = CLIM.cCodCliente AND E.nNumEvaMes = V.nNumEvaMes	

	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpyDIngDeuInt CC
		ON CC.nNumEvaMes =  V.nNumEvaMes AND CC.cTipIngDeu = 'I'

	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KpyMEvaSolMes MM
		ON MM.nNumEvaMes = V.nNumEvaMes

	LEFT JOIN HYO00402.CMACHYOCLI_MANIANA.DBO.[CLIMDirecc] C				
		ON CLIM.cCodCliente = C.cCodCliente AND C.bDirPredet = 1	 
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GenTDepartame] DEP
		ON DEP.cCodDepart = C.cCodDepart
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GentProvincia] PRO
		ON pro.cCodProvin = C.cCodProvin and pro.cCodDepart = C.cCodDepart 
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GentDistrito] DIS
		ON dis.cCodDistri = C.cCodDistri and DIS.cCodProvin = C.cCodProvin 
			AND dis.cCodDepart = C.cCodDepart			 	
				
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTZona Z
		ON Z.cCodZona = C.cCodZona 
			AND Z.cCodDepart = C.cCodDepart
			AND Z.cCodProvin = C.cCodProvin
			AND Z.cCodDistri = C.cCodDistri

WHERE CRE.cCodTipCre = '03'
	AND CRE.cEstCreCon IN ('F','H','G')	
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2008-01-01'
	AND CC.cDesIngDeu LIKE '%BOLETA%PAGO%'
	
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre




CREATE NONCLUSTERED INDEX curTab01_CodigoCredito_IXN ON curTab01(CodigoCredito)
CREATE NONCLUSTERED INDEX curTab01_cCodSbs_IXN ON curTab01(cCodSbs)
CREATE NONCLUSTERED INDEX curTab01_CodigoCliente_IXN ON curTab01(CodigoCliente)




SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO curSBS00		
FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN curTab01 B
		ON B.cCodSbs = A.CCODSBS
ORDER BY A.CCODSBS 


CREATE NONCLUSTERED INDEX curSBS00_CCODSBS_IXN ON curSBS00 (CCODSBS)


SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO curSBS01		
FROM curSBS00 A


CREATE NONCLUSTERED INDEX curSBS01_CCODSBS_IXN ON curSBS01 (CCODSBS)


SELECT  A.CCODSBS, A.CCODEMP, A.CTIPCRE, A.NSALDOS, A.CCALEMP				
INTO curSBS02		
FROM HYO00402.CRICMACHYO_DIARIO.DBO.urirccsal A
	 INNER JOIN curSBS01 B
		ON B.CCODSBS = A.CCODSBS
WHERE LEFT(A.CCTACON,4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426','7215','7225')	
	

CREATE NONCLUSTERED INDEX curSBS02_CCODSBS_IXN ON curSBS02 (CCODSBS)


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



SELECT  A.CCODSBS, A.CCODEMP, A.CTIPCRE, P.TCRI, A.NSALDOS, A.CCALEMP, B.cNomIFI
INTO curSBS03	
FROM curSBS02 A
	INNER JOIN HYO00402.CRICMACHYO_DIARIO.DBO.URIRCCMIFI B
		ON B.cCodIFI COLLATE SQL_Latin1_General_CP1_CI_AS = A.CCODEMP
	LEFT JOIN curProd P
		ON P.TCR COLLATE SQL_Latin1_General_CP1_CI_AS = A.CTIPCRE
ORDER BY A.CCODSBS



CREATE NONCLUSTERED INDEX curSBS03_CCODSBS_IXN ON curSBS03 (CCODSBS)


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
INTO curSBS04	
FROM curSBS01 A
	INNER JOIN curSBS03 B
		ON B.CCODSBS = A.CCODSBS
ORDER BY A.CCODSBS



CREATE NONCLUSTERED INDEX curSBS04_CCODSBS_IXN ON curSBS04 (CCODSBS)



SELECT  A.*, 
		B.CMESPRO, B.NumEnt, B.CCLAFIN, B.Calif, B.cNomIFI, B.TCRI, B.Saldo, B.CCALEMP, B.CalifEnt
INTO curTab02
FROM curTab01 A
	INNER JOIN curSBS04 B
		ON A.cCodSbs = B.CCODSBS
ORDER BY A.Anio, A.Mes



CREATE NONCLUSTERED INDEX curTab02_cCodSbs_IXN ON curTab02 (cCodSbs)
CREATE NONCLUSTERED INDEX curTab02_CodigoCliente_IXN ON curTab02 (CodigoCliente)
CREATE NONCLUSTERED INDEX curTab02_CodigoCredito_IXN ON curTab02 (CodigoCredito)



SELECT  C.cCodCtaCre, C.cCodTipCre, C.cEstCreCon, CLIM.cCodCliente  
INTO curCredHip		-- DROP TABLE curCredHip
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KPYMCRECONVEN C
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GENMCRECLI] B 
		ON B.cCodCtaCre = C.cCodCtaCre	
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = B.cCodCliente
WHERE C.cCodTipCre = '04'     
	AND C.cEstCreCon IN ('F','H','G','I')			
ORDER BY YEAR(C.DFECDESCRE), MONTH (C.DFECDESCRE), C.cCodCtaCre


CREATE NONCLUSTERED INDEX curCredHip_cCodCtaCre_IXN ON curCredHip (cCodCtaCre)
CREATE NONCLUSTERED INDEX curCredHip_cCodCliente_IXN ON curCredHip (cCodCliente)


SELECT DISTINCT CodigoCliente
INTO curUniCli		-- DROP TABLE curUniCli
FROM curTab02 ORDER BY CodigoCliente



SELECT A.*   
INTO curCredHip01		-- DROP TABLE curCredHip01
FROM curCredHip A
	INNER JOIN curUniCli B
		ON B.CodigoCliente = A.cCodCliente
ORDER BY A.cCodCliente


CREATE NONCLUSTERED INDEX curCredHip01_cCodCtaCre_IXN ON curCredHip01 (cCodCtaCre)
CREATE NONCLUSTERED INDEX curCredHip01_cCodCliente_IXN ON curCredHip01 (cCodCliente)


	SELECT  A.* 
	INTO curTab03
	FROM curTab02 A
	WHERE A.CodigoCliente NOT IN (SELECT cCodCliente FROM curCredHip01)		
		


	CREATE NONCLUSTERED INDEX curTab03_CodigoCliente_IXN ON curTab03 (CodigoCliente)
	CREATE NONCLUSTERED INDEX curTab03_CodigoCredito_IXN ON curTab03 (CodigoCredito)
	CREATE NONCLUSTERED INDEX curTab03_cCodSbs_IXN ON curTab03 (cCodSbs)



SELECT  TOP 1 * 
INTO curTab04
FROM curTab03
WHERE CodigoCredito = '107001101020320845'
	AND MontoDesembolsoSoles IN (SELECT MAX(MontoDesembolsoSoles) FROM curTab03 WHERE CodigoCredito = '107001101020320845') 

DELETE FROM curTab04


DECLARE @cCodCred CHAR(18) 							
				
DECLARE cCursor45 CURSOR FOR

	SELECT DISTINCT CodigoCredito FROM curTab03

OPEN cCursor45
FETCH cCursor45 into @cCodCred
WHILE (@@FETCH_STATUS=0)
BEGIN							
			
	INSERT INTO curTab04
	SELECT  A.* 	
	FROM curTab03 A
	WHERE A.CodigoCredito = @cCodCred
		AND A.MontoDesembolsoSoles IN (SELECT MAX(MontoDesembolsoSoles) FROM curTab03 WHERE CodigoCredito = @cCodCred) 	

FETCH cCursor45 INTO @cCodCred
END
CLOSE cCursor45
DEALLOCATE cCursor45

-------------------------------------------------------------------

CREATE NONCLUSTERED INDEX curTab04_CodigoCliente_IXN ON curTab04 (CodigoCliente)
CREATE NONCLUSTERED INDEX curTab04_CodigoCredito_IXN ON curTab04 (CodigoCredito)
CREATE NONCLUSTERED INDEX curTab04_cCodSbs_IXN ON curTab04 (cCodSbs)


SELECT  CLIM.Anio, CLIM.Mes, CLIM.NombreMes, CLIM.cCodSbs, CLIM.NroDocumento, CLIM.CodigoCliente, CLIM.NombreCliente, 
		CLIM.DireccionCliente, CLIM.Departamento, CLIM.Provincia, CLIM.Distrito, CLIM.NombreZona, CLIM.CodigoCredito,
		CLIM.MontoDesembolso, CLIM.Moneda, CLIM.TipoCambio, CLIM.MontoDesembolsoSoles, CLIM.MontoDesembSolesInteres,
		CLIM.SaldoCapital, CLIM.SaldoVencido, CLIM.SaldoJudicial, CLIM.SaldoRefinanciado, CLIM.FechaDesembolso, 
		CLIM.EstadoCredito, CLIM.TipoCredito, CLIM.ProductoCredito, CLIM.SubProductoCredito, CLIM.TEM, CLIM.CuotasAprobadas,
		CLIM.DiasAtraso, CLIM.DestinoCredito, CLIM.CodigoAsesor, CLIM.NombreAsesor, CLIM.Oficina, CLIM.Zona, CLIM.NumEva,
		CLIM.cCodSolCre, CLIM.FecEvaCre, CLIM.nMonIngDeu, CLIM.cDesIngDeu, CLIM.DetalleIngreso, CLIM.TipoIngreso, CLIM.CMESPRO,
		CLIM.NumEnt	, CLIM.CCLAFIN, CLIM.Calif, CLIM.cNomIFI, CLIM.TCRI, CLIM.Saldo, CLIM.CCALEMP, CLIM.CalifEnt,
		CAL_SBS_201604 = CASE B.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CAL_SBS_201603 = CASE C.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CAL_SBS_201602 = CASE D.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CAL_SBS_201601 = CASE E.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CAL_SBS_201512 = CASE F.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END 
 
INTO curTab05
FROM curTab04 CLIM		
	LEFT JOIN HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae_1 B
		ON B.CCODSBS = CLIM.cCodSBS
	LEFT JOIN HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae_2 C
		ON C.CCODSBS = CLIM.cCodSBS
	LEFT JOIN HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae_3 D
		ON D.CCODSBS = CLIM.cCodSBS
	LEFT JOIN HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae_4 E
		ON E.CCODSBS = CLIM.cCodSBS
	LEFT JOIN HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae_5 F
		ON F.CCODSBS = CLIM.cCodSBS
WHERE B.CCLAFIN = 0 AND C.CCLAFIN = 0 AND D.CCLAFIN = 0 AND E.CCLAFIN = 0 AND E.CCLAFIN = 0 AND CLIM.CCLAFIN = 0
	AND CLIM.NumEnt <= 3 
ORDER BY CLIM.Anio, CLIM.Mes, CLIM.CodigoCredito


CAL_SBS_201604	CAL_SBS_201603	CAL_SBS_201602	CAL_SBS_201601	CAL_SBS_201512
NORMAL	NORMAL	NORMAL	NORMAL	NORMAL

CREATE NONCLUSTERED INDEX curTab05_CodigoCliente_IXN ON curTab05 (CodigoCliente)
CREATE NONCLUSTERED INDEX curTab05_CodigoCredito_IXN ON curTab05 (CodigoCredito)
CREATE NONCLUSTERED INDEX curTab05_cCodSbs_IXN ON curTab05 (cCodSbs)


SELECT * FROM curTab05
WHERE Anio = 2008
ORDER BY Anio , Mes


SELECT * FROM curTab05
WHERE Anio = 2009
ORDER BY Anio , Mes


SELECT * FROM curTab05
WHERE Anio = 2010
ORDER BY Anio , Mes


SELECT * FROM curTab05
WHERE Anio = 2011
ORDER BY Anio , Mes


SELECT * FROM curTab05
WHERE Anio = 2012
ORDER BY Anio , Mes


SELECT * FROM curTab05
WHERE Anio = 2013
ORDER BY Anio , Mes


SELECT * FROM curTab05
WHERE Anio = 2014
ORDER BY Anio , Mes


SELECT * FROM curTab05
WHERE Anio = 2015
ORDER BY Anio , Mes


SELECT * FROM curTab05
WHERE Anio = 2016
ORDER BY Anio , Mes


/*
	
	DROP TABLE curTab01
	DROP TABLE curTab02
	DROP TABLE curTab03
	DROP TABLE curTab04
	DROP TABLE curTab05


	DROP TABLE curSBS00
	DROP TABLE curSBS01
	DROP TABLE curSBS02
	DROP TABLE curSBS03
	DROP TABLE curSBS04

*/
