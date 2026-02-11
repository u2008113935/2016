

/*
	
	data de clientes con créditos CONSUMO cuya fuente de ingreso sean BOLETAS DE PAGO desde el 2008 a la fecha

	DNI, NOMBRES COMPLETOS, AGENCIA, ASESOR, CALIFICATIVO EN LA CENTRAL DE RIESGOS, NUMERO DE ENTIDADES EN LOS QUE POSEE DEUDA, 
	TIPOS DE CREDITOS DE DICHAS ENTIDADES, MONTO DE INGRESO CONSIGNADAS EN LA BOLETA, MONTO DEL CREDITO MÁS ALTO QUE HAYA TENIDO 
	EL CLIENTE, NUMERO DE PROMEDIO DE DIAS DE ATRASO, DIRECCION DEL DOMICILIO, REFERENCIA DEL DOMICILIO, DISTRITO DEPARTAMENTO, 
	PROVINCIA

	QUE EL CLIENTE SE ENCUENTRE  CON CALIFICATIVO 100% NORMAL EN LOS 6 ULTIMOS MESES, QUE NO TENGAN MÁS DE 3 ENTIDADES EN LOS 
	QUE POSEA DEUDA, QUE NO TENGA CREDITOS HIPOTECARIOS

*/


SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01')								
					

SELECT	--TOP 200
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
		,Oficina = O.cDesOficin	,Zona = ZON.cAbrZona --, CodigoSolicitud = AA.cCodSolCre																															
		,NumEva = V.nNumEvaMes, CRE.cCodSolCre, FecEvaCre = CONVERT(VARCHAR(12),V.dFecEvaCre,103)
		--,DD.nCodDetCon, DetIng = DD.cNomDetCon, 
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

INTO #curTab01
FROM [KPYMCRECONVEN] CRE 		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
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
	INNER JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre			

	LEFT JOIN KpyDEvaSolici E
        ON E.cCodSolCre = CRE.cCodSolCre
	LEFT JOIN KpyMEvaClient	V
		ON V.cCodClient = CLIM.cCodCliente AND E.nNumEvaMes = V.nNumEvaMes	

	INNER JOIN KpyDIngDeuInt CC
		ON CC.nNumEvaMes =  V.nNumEvaMes AND CC.cTipIngDeu = 'I'
	--LEFT JOIN KPYDDocEvaCon DD
	--	ON DD.nCodDetCon = CC.nCodDetCon
	LEFT JOIN KpyMEvaSolMes MM
		ON MM.nNumEvaMes = V.nNumEvaMes

	LEFT JOIN CMACHYOCLI_MANIANA.DBO.[CLIMDirecc] C				
		ON CLIM.cCodCliente = C.cCodCliente AND C.bDirPredet = 1	 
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

WHERE CRE.cCodTipCre = '03'
	AND CRE.cEstCreCon IN ('F','H','G')	
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2008-01-01'
	-- AND DD.nCodDetCon = 1
	AND CC.cDesIngDeu LIKE '%BOLETA%PAGO%'
	-- AND CRE.cCodCtaCre = '107002101005920677'
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre

-- (279,963 row(s) affected)


CREATE NONCLUSTERED INDEX #curTab01_CodigoCredito_IXN ON #curTab01(CodigoCredito)
CREATE NONCLUSTERED INDEX #curTab01_cCodSbs_IXN ON #curTab01(cCodSbs)
CREATE NONCLUSTERED INDEX #curTab01_CodigoCliente_IXN ON #curTab01(CodigoCliente)

/*

SELECT * FROM #curTab01

DROP TABLE #curTab01

*/

-- 02 CALIFICACION SBS 

SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		-- DROP TABLE #curSBS00 
FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curTab01 B
		ON B.cCodSbs = A.CCODSBS
ORDER BY A.CCODSBS 


CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)


SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		-- DROP TABLE #curSBS01
FROM #curSBS00 A


CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)

-- SELECT * FROM #curSBS01

SELECT  A.CCODSBS, A.CCODEMP, A.CTIPCRE, A.NSALDOS, A.CCALEMP				
INTO #curSBS02		-- DROP TABLE #curSBS02
FROM HYO00402.CRICMACHYO_DIARIO.DBO.urirccsal A
	 INNER JOIN #curSBS01 B
		ON B.CCODSBS = A.CCODSBS
WHERE LEFT(A.CCTACON,4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426','7215','7225')	
	-- AND A.CCODSBS = '0076639469' --'0133599681'

CREATE NONCLUSTERED INDEX #curSBS02_CCODSBS_IXN ON #curSBS02 (CCODSBS)

/*

SELECT * FROM #curSBS02 WHERE CCODSBS = '0076639469'

SELECT CTIPCRE FROM #curSBS02 GROUP BY CTIPCRE ORDER BY CTIPCRE

SELECT CTIPCRE FROM #curSBS02 WHERE CTIPCRE = '04'

*/

/*

SELECT TCR, TCRI
--INTO #curProd	--	DROP TABLE #curProd
FROM DetSbs
GROUP BY TCR, TCRI

*/

CREATE TABLE #curProd
(TCR CHAR(2),TCRI CHAR(100))

-- DELETE FROM #curProd

INSERT INTO #curProd (TCR, TCRI) VALUES ('01', 'Créditos Soberanos')
INSERT INTO #curProd (TCR, TCRI) VALUES ('02', 'Créditos a Entidades del sector público')
INSERT INTO #curProd (TCR, TCRI) VALUES ('03', 'Créditos a Bancos multilaterales de desarrollo')
INSERT INTO #curProd (TCR, TCRI) VALUES ('04', 'Créditos a Empresas del sistema financiero')
INSERT INTO #curProd (TCR, TCRI) VALUES ('05', 'Créditos a Empresas de valores')
INSERT INTO #curProd (TCR, TCRI) VALUES ('06', 'Créditos Corporativos')
INSERT INTO #curProd (TCR, TCRI) VALUES ('07', 'Créditos a Grandes Empresas')
INSERT INTO #curProd (TCR, TCRI) VALUES ('08', 'Créditos a Medianas Empresas')
INSERT INTO #curProd (TCR, TCRI) VALUES ('09', 'Créditos a Pequeñas Empresas')
INSERT INTO #curProd (TCR, TCRI) VALUES ('10', 'Créditos a Microempresas')
INSERT INTO #curProd (TCR, TCRI) VALUES ('11', 'Créditos de Consumo revolventes')
INSERT INTO #curProd (TCR, TCRI) VALUES ('12', 'Créditos de Consumo no revolventes')
INSERT INTO #curProd (TCR, TCRI) VALUES ('13', 'Créditos Hipotecarios para vivienda')
INSERT INTO #curProd (TCR, TCRI) VALUES ('99', 'Otros Productos')

-- SELECT * FROM #curProd

SELECT  A.CCODSBS, A.CCODEMP, A.CTIPCRE, P.TCRI, A.NSALDOS, A.CCALEMP, B.cNomIFI
INTO #curSBS03	-- DROP TABLE #curSBS03
FROM #curSBS02 A
	INNER JOIN HYO00402.CRICMACHYO_DIARIO.DBO.URIRCCMIFI B
		ON B.cCodIFI = A.CCODEMP
	LEFT JOIN #curProd P
		ON P.TCR = A.CTIPCRE
-- WHERE  A.CCODSBS = '0076639469'
ORDER BY A.CCODSBS

-- SELECT * FROM #curSBS03

CREATE NONCLUSTERED INDEX #curSBS03_CCODSBS_IXN ON #curSBS03 (CCODSBS)

/*
	SELECT * FROM #curSBS03
	--WHERE CCODSBS = '0076639469'
	ORDER BY CCODSBS

SELECT * FROM #curSBS03		-- (347,816 row(s) affected)
SELECT * FROM #curSBS01		-- (119,544 row(s) affected)

*/

SELECT  A.CCODSBS, A.CMESPRO, NumEnt = A.NCANENT, A.CCLAFIN, 
		Calif = CASE A.CCLAFIN 
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END, 											 
		-- Normal = A.NPORCAL0, CPP = A.NPORCAL1, DEFICIENTE = A.NPORCAL2, DUDOSO = A.NPORCAL3, PERDIDA = A.NPORCAL4,
		B.cNomIFI, B.TCRI, Saldo = B.NSALDOS, B.CCALEMP,
		CalifEnt = CASE B.CCALEMP	
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END 							
INTO #curSBS04		-- DROP TABLE #curSBS04
FROM #curSBS01 A
	INNER JOIN #curSBS03 B
		ON B.CCODSBS = A.CCODSBS
-- WHERE A.CCODSBS = '0076639469'
ORDER BY A.CCODSBS


-- SELECT * FROM #curSBS04

CREATE NONCLUSTERED INDEX #curSBS04_CCODSBS_IXN ON #curSBS04 (CCODSBS)

--03 

SELECT  A.*, 
		B.CMESPRO, B.NumEnt, B.CCLAFIN, B.Calif, B.cNomIFI, B.TCRI, B.Saldo, B.CCALEMP, B.CalifEnt
INTO #curTab02
FROM #curTab01 A
	INNER JOIN #curSBS04 B
		ON A.cCodSbs = B.CCODSBS
ORDER BY A.Anio, A.Mes

-- SELECT * FROM #curSBS04

-- SELECT TOP 5 * FROM #curTab02


CREATE NONCLUSTERED INDEX #curTab02_cCodSbs_IXN ON #curTab02 (cCodSbs)
CREATE NONCLUSTERED INDEX #curTab02_CodigoCliente_IXN ON #curTab02 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curTab02_CodigoCredito_IXN ON #curTab02 (CodigoCredito)


-- SELECT TOP 5 * FROM #curTab02


--04 QUE NO TENGAN CREDITOS HIPOTECARIOS

SELECT  C.cCodCtaCre, C.cCodTipCre, C.cEstCreCon, CLIM.cCodCliente  
INTO #curCredHip
FROM KPYMCRECONVEN C
	INNER JOIN [GENMCRECLI] B 
		ON B.cCodCtaCre = C.cCodCtaCre	
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = B.cCodCliente
WHERE C.cCodTipCre = '04'     
	AND C.cEstCreCon IN ('F','H','G','I')			
ORDER BY YEAR(C.DFECDESCRE), MONTH (C.DFECDESCRE), C.cCodCtaCre


CREATE NONCLUSTERED INDEX #curCredHip_cCodCtaCre_IXN ON #curCredHip (cCodCtaCre)
CREATE NONCLUSTERED INDEX #curCredHip_cCodCliente_IXN ON #curCredHip (cCodCliente)

/*

SELECT * FROM #curCredHip
WHERE cCodCtaCre = '107001102010005500'


SELECT * FROM #curTab02 B

*/

-- SELECT CodigoCredito FROM #curTab02 ORDER BY CodigoCredito

SELECT DISTINCT CodigoCliente
INTO #curUniCli
FROM #curTab02 ORDER BY CodigoCliente

-- (113,652 row(s) affected)


SELECT A.*   
INTO #curCredHip01
FROM #curCredHip A
	INNER JOIN #curUniCli B
		ON B.CodigoCliente = A.cCodCliente
ORDER BY A.cCodCliente

-- SELECT * FROM #curCredHip01

CREATE NONCLUSTERED INDEX #curCredHip01_cCodCtaCre_IXN ON #curCredHip01 (cCodCtaCre)
CREATE NONCLUSTERED INDEX #curCredHip01_cCodCliente_IXN ON #curCredHip01 (cCodCliente)

-- (894 row(s) affected)

-- SELECT TOP 5 * FROM #curTab02

-- SELECT * FROM #curCredHip01

-- CLIENTES SIN CREDITOS HIPOTECARIOS

	SELECT  A.* 
	INTO #curTab03
	FROM #curTab02 A
	WHERE A.CodigoCliente NOT IN (SELECT cCodCliente FROM #curCredHip01)		
		
	-- (768,584 row(s) affected)		
	
	-- SELECT TOP 5 * FROM #curTab03

	-- DROP TABLE #curTab03

	CREATE NONCLUSTERED INDEX #curTab03_CodigoCliente_IXN ON #curTab03 (CodigoCliente)
	CREATE NONCLUSTERED INDEX #curTab03_CodigoCredito_IXN ON #curTab03 (CodigoCredito)
	CREATE NONCLUSTERED INDEX #curTab03_cCodSbs_IXN ON #curTab03 (cCodSbs)

--05 MAYOR CREDITO

-- SELECT * FROM #curTab03

SELECT  TOP 1 * 
INTO #curTab04
FROM #curTab03
WHERE CodigoCredito = '107001101020320845'
	AND MontoDesembolsoSoles IN (SELECT MAX(MontoDesembolsoSoles) FROM #curTab03 WHERE CodigoCredito = '107001101020320845') 

DELETE FROM #curTab04
-- SELECT * FROM #curTab04

----------------------------cursor comision-----------------------

DECLARE @cCodCred CHAR(18) -- , @monpaggas MONEY, @fechapag DATE							
				
DECLARE cCursor45 CURSOR FOR

	SELECT DISTINCT CodigoCredito FROM #curTab03

OPEN cCursor45
FETCH cCursor45 into @cCodCred
WHILE (@@FETCH_STATUS=0)
BEGIN							
			
	INSERT INTO #curTab04
	SELECT  A.* 	
	FROM #curTab03 A
	WHERE A.CodigoCredito = @cCodCred
		AND A.MontoDesembolsoSoles IN (SELECT MAX(MontoDesembolsoSoles) FROM #curTab03 WHERE CodigoCredito = @cCodCred) 
	

FETCH cCursor45 INTO @cCodCred
END
CLOSE cCursor45
DEALLOCATE cCursor45

-------------------------------------------------------------------

CREATE NONCLUSTERED INDEX #curTab04_CodigoCliente_IXN ON #curTab04 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curTab04_CodigoCredito_IXN ON #curTab04 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curTab04_cCodSbs_IXN ON #curTab04 (cCodSbs)

/*
SELECT * FROM #curTab04
ORDER BY Anio, Mes

-- (768,584 row(s) affected)

--06 CALIFICACION SBS 6 MESES

SELECT * FROM #curTab04
ORDER BY Anio, Mes
*/

SELECT  CLIM.*,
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
-- SELECT TOP 10 * 
FROM #curTab04 CLIM		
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


-------------------------------------------------------------

/*
	
	DROP TABLE #curTab01
	DROP TABLE #curTab02
	DROP TABLE #curTab03
	DROP TABLE #curTab04
	DROP TABLE #curCredHip01


*/


/*
	
	NumEva	cCodSolCre
	560183	0020059369
	
	SELECT CC.* FROM KpyDIngDeuInt CC WHERE CC.nNumEvaMes = '560183'
	SELECT DD.* FROM KPYDDocEvaCon DD


	INNER JOIN KpyDIngDeuInt CC
		ON CC.nNumEvaMes =  V.nNumEvaMes AND CC.cTipIngDeu = 'I'
	INNER JOIN KPYDDocEvaCon DD
		ON DD.nCodDetCon = CC.nCodDetCon
	LEFT JOIN KpyMEvaSolMes MM
		ON MM.nNumEvaMes = V.nNumEvaMes
		
	SELECT * FROM KPYDDocEvaCon
	
	SELECT * FROM [KPYTSUBTIPCRE]
	WHERE lEstado = 1

*/