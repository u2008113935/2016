
/*

	Relación de todos los créditos desembolsados desde el 01.10.2015 hasta el 31.10.2016 que 
	contemple los siguientes campos:

-	Número de crédito	ok
-	Nombre del cliente ok
-	DNI / RUC ok 
-	Montos hasta 150,000 soles o su equivalente en dólares ok 
-	Estado de crédito ok 
-	Tipo de Crédito ok 
-	Sub producto ok 
-	Modalidad ok 
-	Número de cuotas ok 
-	Promedio de días de atraso
-	Número de días máximo de atraso
-	Calificación RCC últimos seis meses  ok
-	Número de entidades incluida la Caja RCC seis ultimos meses. ok


*/


SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = 1 --3.4700

SELECT  		
	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
	,NombreMes =DATENAME(MONTH, CRE.DFECDESCRE)	
	,CodSBS = CLIM.cCodSbs, DniRuc = ISNULL(CLIM.cNroDocIde, CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente
	,CLIM.cNomCliente AS 'NombreCliente'	
	,CodigoCredito = CRE.cCodCtaCre				
	,STC.cDesTipCre AS 'TipoCredito', STC.cDesSubcRE AS 'SubProductoCrediticio'
	,CRE.nMonCapDes  
	,Moneda =
	case cre.cCodTipMon
	 when '1' then  'SOLES'
	 when '2' then  'DOLARES'
	 end 
	,MontoDesembSoles = 				
	case cre.cCodTipMon
			 when '1' then CRE.nMonCapDes  
			 when '2' then CRE.nMonCapDes * @nTipCamb
			 end 					 			 							
	,FechaDesembolso = left(cast(CRE.dFecDesCre as date),10)
	,FechaCancelacion = isnull(left(cast(CRE.dFecCulCre as date),10),'') 	
	,CuotasAprobadas = CRE.nNumCuoApr	
	,Estado = CRE.cEstCreCon 
	,D.cCondicCon,
	EstadoCredito =
				 CASE CRE.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END	
	,ModalidadCrediticia = M.cDesModCre		
	,CodigoAsesor = CRE.cCodUsuAna , NombreAsesor = SP.cNomPerson 	
	,CRE.cCodOficin ,Oficina = O.cDesOficin, Zona = ZON.cAbrZona

INTO #curTab01			-- DROP TABLE #curTab01	

FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre			
	LEFT JOIN KPYTModCredit M
		ON M.cCodModCre = CRE.cCodModCre AND M.lConEstado = 1										
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente	

WHERE CRE.cEstCreCon IN ('F','H','G','I')					
	AND LEFT(cast(CRE.dFecDesCre as date),10) >= '2015-10-01'
	AND LEFT(cast(CRE.dFecDesCre as date),10) <= '2016-10-31'	
	AND CRE.nMonCapDes <= 150000
ORDER BY CRE.dFecDesCre 			
	
-- (327,310 row(s) affected)

SELECT * FROM #curTab01

CREATE NONCLUSTERED INDEX #curTab01_CodigoCredito_IXN ON #curTab01 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curTab01_CodSBS_IXN ON #curTab01 (CodSBS)


SELECT  P.CodSBS,
		Sep2016NroEnt = S.NCANENT, 
		Sep2016Calific = CASE S.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSSep2016
FROM #curTab01 P
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae S 
		ON S.CCODSBS = P.CodSBS

-- (313,100 row(s) affected)
		
CREATE NONCLUSTERED INDEX #curSBSSep2016_CodSBS_IXN ON #curSBSSep2016 (CodSBS)	


SELECT  P.CodSBS,						
		Ago2016NroEnt = AG.NCANENT, 
		Ago2016Calific = CASE AG.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSAgo2016		-- DROP TABLE #curSBSAgo2016
FROM #curTab01 P
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_1 AG  
		ON AG.CCODSBS = P.CodSBS

-- (307,980 row(s) affected)	

CREATE NONCLUSTERED INDEX #curSBSAgo2016_CodSBS_IXN ON #curSBSAgo2016 (CodSBS)		


SELECT  P.CodSBS,		
		Jul2016NroEnt = JUL.NCANENT, 
		Jul2016Calific = CASE JUL.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSJul2016
FROM #curTab01 P
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_2 JUL
		ON JUL.CCODSBS = P.CodSBS

-- (302,777 row(s) affected)

-- SELECT * FROM #curSBSJul2016

CREATE NONCLUSTERED INDEX #curSBSJul2016_CodSBS_IXN ON #curSBSJul2016 (CodSBS)		

SELECT  P.CodSBS,
		Jun2016NroEnt = JUN.NCANENT, 
		Jun2016Calific = CASE JUN.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSJun2016
FROM #curTab01 P
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_3 JUN 
		ON JUN.CCODSBS = P.CodSBS

-- (298,275 row(s) affected)

-- SELECT * FROM #curSBSJun2016

CREATE NONCLUSTERED INDEX #curSBSJun2016_CodSBS_IXN ON #curSBSJun2016 (CodSBS)		


SELECT  P.CodSBS,
		May2016NroEnt = M.NCANENT, 
		May2016Calific = CASE M.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSMay2016
FROM #curTab01 P
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_4 M 
		ON M.CCODSBS = P.CodSBS

-- (293,409 row(s) affected)

-- SELECT * FROM #curSBSMay2016

CREATE NONCLUSTERED INDEX #curSBSMay2016_CodSBS_IXN ON #curSBSMay2016 (CodSBS)		


SELECT  P.CodSBS,
		Abr2016NroEnt = A.NCANENT, 
		Abr2016Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSAbr2016
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_5 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSAbr2016_CodSBS_IXN ON #curSBSAbr2016 (CodSBS)		

-- (287,535 row(s) affected)

SELECT  P.CodSBS,
		Mar2016NroEnt = A.NCANENT, 
		Mar2016Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSMar2016
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_6 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSMar2016_CodSBS_IXN ON #curSBSMar2016 (CodSBS)		


SELECT  P.CodSBS,
		Feb2016NroEnt = A.NCANENT, 
		Feb2016Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSFeb2016
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_7 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSFeb2016_CodSBS_IXN ON #curSBSFeb2016 (CodSBS)		


SELECT  P.CodSBS,
		Ene2016NroEnt = A.NCANENT, 
		Ene2016Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSEne2016
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_8 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSEne2016_CodSBS_IXN ON #curSBSEne2016 (CodSBS)		


SELECT  P.CodSBS,
		Dic2015NroEnt = A.NCANENT, 
		Dic2015Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSDic2015
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_9 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSDic2015_CodSBS_IXN ON #curSBSDic2015 (CodSBS)	


SELECT  P.CodSBS,
		Nov2015NroEnt = A.NCANENT, 
		Nov2015Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSNov2015
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_10 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSNov2015_CodSBS_IXN ON #curSBSNov2015 (CodSBS)	


SELECT  P.CodSBS,
		Oct2015NroEnt = A.NCANENT, 
		Oct2015Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSOct2015
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_11 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSOct2015_CodSBS_IXN ON #curSBSOct2015 (CodSBS)	


SELECT  P.CodSBS,
		Sep2015NroEnt = A.NCANENT, 
		Sep2015Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSSep2015
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_12 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSSep2015_CodSBS_IXN ON #curSBSSep2015 (CodSBS)	


SELECT  P.CodSBS,
		Ago2015NroEnt = A.NCANENT, 
		Ago2015Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSAgo2015
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_13 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSAgo2015_CodSBS_IXN ON #curSBSAgo2015 (CodSBS)	


SELECT  P.CodSBS,
		Jul2015NroEnt = A.NCANENT, 
		Jul2015Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSJul2015
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_14 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSJul2015_CodSBS_IXN ON #curSBSJul2015 (CodSBS)	


SELECT  P.CodSBS,
		Jun2015NroEnt = A.NCANENT, 
		Jun2015Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSJun2015
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_15 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSJun2015_CodSBS_IXN ON #curSBSJun2015 (CodSBS)	


SELECT  P.CodSBS,
		May2015NroEnt = A.NCANENT, 
		May2015Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSMay2015
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_16 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSMay2015_CodSBS_IXN ON #curSBSMay2015 (CodSBS)	


SELECT  P.CodSBS,
		Abr2015NroEnt = A.NCANENT, 
		Abr2015Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSAbr2015
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_17 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSAbr2015_CodSBS_IXN ON #curSBSAbr2015 (CodSBS)	


SELECT  P.CodSBS,
		Mar2015NroEnt = A.NCANENT, 
		Mar2015Calific = CASE A.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSMar2015
FROM #curTab01 P	
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae_18 A
		ON A.CCODSBS = P.CodSBS

-- SELECT * FROM #curSBSAbr2016

CREATE NONCLUSTERED INDEX #curSBSMar2015_CodSBS_IXN ON #curSBSMar2015 (CodSBS)	

/*
	
	SELECT * FROM #curTab01
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae S		-- SEP2016	
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_1 AG		-- AGO2016	
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_2 JUL		-- JUL2016	
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_3 JUN		-- JUN2016	
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_4 		-- MAY2016	
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_5 		-- ABR2016	
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_6 		-- MAR2016
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_7 		-- FEB2016
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_8 		-- ENE2016
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_9 		-- DIC2015
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_10 		-- NOV2015
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_11 		-- OCT2015
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_12 		-- SET2015
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_13 		-- AGO2015
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_14 		-- JUL2015
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_15 		-- JUN2015
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_16 		-- MAY2015
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_17 		-- ABR2015
	SELECT TOP 1 * FROM HYO00401.CRICMACHYO.dbo.urirccmae_18 		-- MAR2015	

*/

SELECT  DISTINCT 
		CodSBS, Sep2016NroEnt, Sep2016Calific
INTO #curSBSSep201601
FROM #curSBSSep2016
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSSep201601_CodSBS_IXN ON #curSBSSep201601 (CodSBS)		

SELECT  DISTINCT 
		CodSBS, Ago2016NroEnt, Ago2016Calific
INTO #curSBSAgo201601
FROM #curSBSAgo2016
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSAgo201601_CodSBS_IXN ON #curSBSAgo201601 (CodSBS)	


SELECT  DISTINCT 
		CodSBS, Jul2016NroEnt, Jul2016Calific
INTO #curSBSJul201601
FROM #curSBSJul2016
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSJul201601_CodSBS_IXN ON #curSBSJul201601 (CodSBS)	


SELECT  DISTINCT 
		CodSBS, Jun2016NroEnt, Jun2016Calific
INTO #curSBSJun201601
FROM #curSBSJun2016
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSJun201601_CodSBS_IXN ON #curSBSJun201601 (CodSBS)	


SELECT  DISTINCT 
		CodSBS, May2016NroEnt, May2016Calific
INTO #curSBSMay201601
FROM #curSBSMay2016
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSMay201601_CodSBS_IXN ON #curSBSMay201601 (CodSBS)	


SELECT  DISTINCT 
		CodSBS, Abr2016NroEnt, Abr2016Calific
INTO #curSBSAbr201601
FROM #curSBSAbr2016
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSAbr201601_CodSBS_IXN ON #curSBSAbr201601 (CodSBS)	


SELECT  DISTINCT 
		CodSBS, Mar2016NroEnt, Mar2016Calific
INTO #curSBSMar201601
FROM #curSBSMar2016
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSMar201601_CodSBS_IXN ON #curSBSMar201601 (CodSBS)

SELECT  DISTINCT 
		CodSBS, Feb2016NroEnt, Feb2016Calific
INTO #curSBSFeb201601
FROM #curSBSFeb2016
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSFeb201601_CodSBS_IXN ON #curSBSFeb201601 (CodSBS)

SELECT  DISTINCT 
		CodSBS, Ene2016NroEnt, Ene2016Calific
INTO #curSBSEne201601
FROM #curSBSEne2016
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSEne201601_CodSBS_IXN ON #curSBSEne201601 (CodSBS)


SELECT  DISTINCT 
		CodSBS, Dic2015NroEnt, Dic2015Calific
INTO #curSBSDic201501
FROM #curSBSDic2015
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSDic201501_CodSBS_IXN ON #curSBSDic201501 (CodSBS)

SELECT  DISTINCT 
		CodSBS, Nov2015NroEnt, Nov2015Calific
INTO #curSBSNov201501
FROM #curSBSNov2015
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSNov201501_CodSBS_IXN ON #curSBSNov201501 (CodSBS)

SELECT  DISTINCT 
		CodSBS, Oct2015NroEnt, Oct2015Calific
INTO #curSBSOct201501
FROM #curSBSOct2015
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSOct201501_CodSBS_IXN ON #curSBSOct201501 (CodSBS)


SELECT  DISTINCT 
		CodSBS, Sep2015NroEnt, Sep2015Calific
INTO #curSBSSep201501
FROM #curSBSSep2015
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSSep201501_CodSBS_IXN ON #curSBSSep201501 (CodSBS)


SELECT  DISTINCT 
		CodSBS, Ago2015NroEnt, Ago2015Calific
INTO #curSBSAgo201501
FROM #curSBSAgo2015
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSAgo201501_CodSBS_IXN ON #curSBSAgo201501 (CodSBS)


SELECT  DISTINCT 
		CodSBS, Jul2015NroEnt, Jul2015Calific
INTO #curSBSJul201501
FROM #curSBSJul2015
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSJul201501_CodSBS_IXN ON #curSBSJul201501 (CodSBS)


SELECT  DISTINCT 
		CodSBS, Jun2015NroEnt, Jun2015Calific
INTO #curSBSJun201501
FROM #curSBSJun2015
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSJun201501_CodSBS_IXN ON #curSBSJun201501 (CodSBS)


SELECT  DISTINCT 
		CodSBS, May2015NroEnt, May2015Calific
INTO #curSBSMay201501
FROM #curSBSMay2015
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSMay201501_CodSBS_IXN ON #curSBSMay201501 (CodSBS)


SELECT  DISTINCT 
		CodSBS, Abr2015NroEnt, Abr2015Calific
INTO #curSBSAbr201501
FROM #curSBSAbr2015
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSAbr201501_CodSBS_IXN ON #curSBSAbr201501 (CodSBS)


SELECT  DISTINCT 
		CodSBS, Mar2015NroEnt, Mar2015Calific
INTO #curSBSMar201501
FROM #curSBSMar2015
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSMar201501_CodSBS_IXN ON #curSBSMar201501 (CodSBS)


SELECT	P.*,
		Sep2016NroEnt = ISNULL(Sep2016NroEnt,0), Sep2016Calific = ISNULL(Sep2016Calific,'NO REGISTRA'),
		Ago2016NroEnt = ISNULL(Ago2016NroEnt,0), Ago2016Calific = ISNULL(Ago2016Calific,'NO REGISTRA'),
		Jul2016NroEnt = ISNULL(Jul2016NroEnt,0), Jul2016Calific = ISNULL(Jul2016Calific,'NO REGISTRA'),
		Jun2016NroEnt = ISNULL(Jun2016NroEnt,0), Jun2016Calific = ISNULL(Jun2016Calific,'NO REGISTRA'),
		May2016NroEnt = ISNULL(May2016NroEnt,0), May2016Calific = ISNULL(May2016Calific,'NO REGISTRA'),
		Abr2016NroEnt = ISNULL(Abr2016NroEnt,0), Abr2016Calific = ISNULL(Abr2016Calific,'NO REGISTRA'),
		Mar2016NroEnt = ISNULL(Mar2016NroEnt,0), Mar2016Calific = ISNULL(Mar2016Calific,'NO REGISTRA'),
		Feb2016NroEnt = ISNULL(Feb2016NroEnt,0), Feb2016Calific = ISNULL(Feb2016Calific,'NO REGISTRA'),
		Ene2016NroEnt = ISNULL(Ene2016NroEnt,0), Ene2016Calific = ISNULL(Ene2016Calific,'NO REGISTRA'),
		Dic2015NroEnt = ISNULL(Dic2015NroEnt,0), Dic2015Calific = ISNULL(Dic2015Calific,'NO REGISTRA'),
		Nov2015NroEnt = ISNULL(Nov2015NroEnt,0), Nov2015Calific = ISNULL(Nov2015Calific,'NO REGISTRA'),
		Oct2015NroEnt = ISNULL(Oct2015NroEnt,0), Oct2015Calific = ISNULL(Oct2015Calific,'NO REGISTRA'),
		Sep2015NroEnt = ISNULL(Sep2015NroEnt,0), Sep2015Calific = ISNULL(Sep2015Calific,'NO REGISTRA'),
		Ago2015NroEnt = ISNULL(Ago2015NroEnt,0), Ago2015Calific = ISNULL(Ago2015Calific,'NO REGISTRA'),
		Jul2015NroEnt = ISNULL(Jul2015NroEnt,0), Jul2015Calific = ISNULL(Jul2015Calific,'NO REGISTRA'),
		Jun2015NroEnt = ISNULL(Jun2015NroEnt,0), Jun2015Calific = ISNULL(Jun2015Calific,'NO REGISTRA'),
		May2015NroEnt = ISNULL(May2015NroEnt,0), May2015Calific = ISNULL(May2015Calific,'NO REGISTRA'),
		Abr2015NroEnt = ISNULL(Abr2015NroEnt,0), Abr2015Calific = ISNULL(Abr2015Calific,'NO REGISTRA'),
		Mar2015NroEnt = ISNULL(Mar2015NroEnt,0), Mar2015Calific = ISNULL(Mar2015Calific,'NO REGISTRA')
INTO #curTab02
FROM #curTab01 P
	LEFT JOIN #curSBSSep201601 Sep2016
		ON Sep2016.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSAgo201601 Ago2016
		ON Ago2016.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSJul201601 Jul2016
		ON Jul2016.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSJun201601 Jun2016
		ON Jun2016.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSMay201601 May2016
		ON May2016.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSAbr201601 Abr2016
		ON Abr2016.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSMar201601 Mar2016
		ON Mar2016.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSFeb201601 Feb2016
		ON Feb2016.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSEne201601 Ene2016
		ON Ene2016.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSDic201501 Dic2015
		ON Dic2015.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSNov201501 Nov2015
		ON Nov2015.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSOct201501 Oct2015
		ON Oct2015.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSSep201501 Sep2015
		ON Sep2015.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSAgo201501 Ago2015
		ON Ago2015.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSJul201501 Jul2015
		ON Jul2015.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSJun201501 Jun2015
		ON Jun2015.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSMay201501 May2015
		ON May2015.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSAbr201501 Abr2015
		ON Abr2015.CodSBS =  P.CodSBS
	LEFT JOIN #curSBSMar201501 Mar2015
		ON Mar2015.CodSBS =  P.CodSBS
				

-- (327,310 row(s) affected)

-- SELECT * FROM #curTab02

CREATE NONCLUSTERED INDEX #curTab02_CodigoCredito_IXN ON #curTab02 (CodigoCredito)	


ALTER TABLE #curTab02
ADD nTipCambio MONEY, dFecTipCam char(7)

------------------------------------------------------

--DECLARE @nTipCambio MONEY,	@dFecTipCam DATE	
-- Drop table #tc
SELECT * INTO #tc FROM (
SELECT dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) >='2015-10'
	AND LEFT(CAST(dFecTipCam AS DATE),7) <='2016-10' 
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 
) AS tmp

-- SELECT * FROM #tc

Declare @ccodcred varchar(18), @nTipCambio MONEY, @dFecTipCam char(7), @fecdes char(7)

Declare cTC11 CURSOR FOR	
	Select DISTINCT CodigoCredito FROM #curTab02 -- WHERE Anio = '2011'					
OPEN cTC11
FETCH cTC11 into @ccodcred
WHILE (@@FETCH_STATUS=0)
BEGIN	
						
	Set @fecdes = (Select RTRIM(left(cast(FechaDesembolso as date),7)) 
					from #curTab02 	
					Where CodigoCredito = @ccodcred)			

	Set @nTipCambio = (Select rtrim(nTipCambio) from #tc 
						where dFecTipCam = @fecdes)

	Set @dFecTipCam = (Select rtrim(dFecTipCam) from #tc 
						where dFecTipCam = @fecdes)				
								
	UPDATE #curTab02
	SET nTipCambio = @nTipCambio, dFecTipCam = @dFecTipCam
	WHERE CodigoCredito = @ccodcred																	
				
FETCH cTC11 INTO @ccodcred
END
CLOSE cTC11
DEALLOCATE cTC11	
			
------------------------------------------------------------

/*

SELECT * FROM #curTab02
ORDER BY FechaDesembolso

*/

-------------------------

SELECT  Anio = YEAR(B.dFecVenPag), Mes = MONTH (B.dFecVenPag), NombreMes = DATENAME(MONTH, B.dFecVenPag),
		A.cCodCtaCre, CodigoCliente = A.cCodCliente, NombreCliente = CLIM.cNomCliente, 
		cCodPlaPag, cNumCuoPla,  
		nDiaAtrCuo = CASE WHEN C.cEstCreCon = 'F' THEN  B.nDiaAtrCuo   
						  ELSE D.nDiaAtrIni + D.nNumDiaAtr   
					 END,  
		CapitalPagado = B.nMonCapPag, 
		InteresPagado = B.nMonIntPag, 
		MoraPagada = B.nMonMorPag, 
		GastoPagado = B.nMonGasPag,

		Cuotas = (B.nMonCapPag + B.nMonIntPag + B.nMonMorPag + B.nMonGasPag) ,
			
		cCodEstCuo,  dFecVenPag,  dFecPagCuo,  cEstCreCon,  
		DiasAtrasoPagos =	CASE WHEN C.cCodJudici = 'S' THEN 
								CASE WHEN B.cNumCuoPla = '001' THEN ISNULL(D.nDiaAtrIni,0) + ISNULL(D.nNumDiaAtr,0)
								ELSE B.nDiaVenCuo 
								END 
				ELSE B.nDiaVenCuo  
				END,
		T.CodigoCredito 
	
INTO #curPlanPagos00	-- DROP TABLE #curPlanPagos00
FROM GENMCRECLI  A  
	INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
		AND A.CCODULTPLA = B.CCODPLAPAG   	
	INNER JOIN KPYMCRECONVEN C  
		ON A.CCODCTACRE = C.CCODCTACRE    	
	LEFT JOIN KJUMCREJUDICI D  
		ON C.CCODCTACRE = D.CCODCTACRE   	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.cCodCliente
	INNER JOIN #curTab02 T
		ON T.CodigoCredito = A.CCODCTACRE

WHERE 	
	B.cCodEstPla <> 'X'
	AND B.cCodEstCuo = 'P'
	AND B.cCodClaCuo = 'NO'
	AND C.cEstCreCon IN ('F','H','G','I')

ORDER BY A.cCodCtaCre, B.cCodPlaPag , B.cNumCuoPla

-- 04
-- (2,052,118 row(s) affected)
-- SELECT * FROM #curPlanPagos00

CREATE NONCLUSTERED INDEX #curPlanPagos00_CodigoCredito_IXN ON #curPlanPagos00 (CodigoCredito)	

SELECT  cCodCtaCre, CuotasPagadas = MAX(CAST(cNumCuoPla AS NUMERIC(14,0))) , 
		PromedioCuotaPagada =  CAST( AVG (Cuotas) AS NUMERIC(14,2)) , 
		CapitalPagado = SUM(CapitalPagado) ,  InteresPagado = SUM(InteresPagado) , MoraPagada = SUM(MoraPagada) , 
		GastoPagado = SUM(GastoPagado) ,
		PromDiasAtraso = AVG(CASE WHEN DiasAtrasoPagos < 0 THEN 0 ELSE DiasAtrasoPagos END) , 
		MaxDiaAtraso =  MAX(DiasAtrasoPagos) 

INTO #curPlanPagos01	-- DROP TABLE #curPlanPagos01
FROM #curPlanPagos00
GROUP BY cCodCtaCre


-- SELECT * FROM #curPlanPagos01

-------------------------


SELECT	
		Anio, Mes, NombreMes, CodSBS, DniRuc, CodigoCliente, NombreCliente, CodigoCredito, TipoCredito,
		SubProductoCrediticio, nTipCambio, dFecTipCam, nMonCapDes, Moneda, 			
		MontoDesembolsadoSoles =	
			CASE 
				WHEN Moneda = 'SOLES' THEN nMonCapDes
				WHEN Moneda = 'DOLARES' THEN nMonCapDes * nTipCambio
			END,
		FechaDesembolso, FechaCancelacion, CuotasAprobadas, EstadoCredito, ModalidadCrediticia,
		CodigoAsesor, NombreAsesor, cCodOficin, Oficina, Zona, 
		PromDiasAtraso = ISNULL(B.PromDiasAtraso,0), MaxDiaAtraso = ISNULL(B.MaxDiaAtraso,0), 
		Sep2016NroEnt, Sep2016Calific,	Ago2016NroEnt,
		Ago2016Calific, Jul2016NroEnt, Jul2016Calific, Jun2016NroEnt, Jun2016Calific, May2016NroEnt, May2016Calific,
		Abr2016NroEnt, Abr2016Calific , Mar2016NroEnt, Mar2016Calific , Feb2016NroEnt, Feb2016Calific , 			
		Ene2016NroEnt, Ene2016Calific , Dic2015NroEnt, Dic2015Calific , Nov2015NroEnt, Nov2015Calific , 			
		Oct2015NroEnt, Oct2015Calific , Sep2015NroEnt, Sep2015Calific , Ago2015NroEnt, Ago2015Calific , 			
		Jul2015NroEnt, Jul2015Calific , Jun2015NroEnt, Jun2015Calific , May2015NroEnt, May2015Calific , 			
		Abr2015NroEnt, Abr2015Calific , Mar2015NroEnt, Mar2015Calific 
--INTO #curTab03		-- DROP TABLE #curTab03
--SELECT *
FROM #curTab02 
	LEFT JOIN #curPlanPagos01 B
		ON B.cCodCtaCre = CodigoCredito
ORDER BY FechaDesembolso



DROP TABLE #curPlanPagos00
DROP TABLE #curPlanPagos01
DROP TABLE #curTab01
DROP TABLE #curTab02
DROP TABLE #tc
DROP TABLE #curSBSSep201601		
DROP TABLE #curSBSAgo201601		
DROP TABLE #curSBSJul201601		
DROP TABLE #curSBSJun201601		
DROP TABLE #curSBSMay201601		
DROP TABLE #curSBSAbr201601		
DROP TABLE #curSBSMar201601
DROP TABLE #curSBSFeb201601
DROP TABLE #curSBSEne201601
DROP TABLE #curSBSDic201501
DROP TABLE #curSBSNov201501
DROP TABLE #curSBSOct201501
DROP TABLE #curSBSSep201501
DROP TABLE #curSBSAgo201501
DROP TABLE #curSBSJul201501
DROP TABLE #curSBSJun201501
DROP TABLE #curSBSMay201501
DROP TABLE #curSBSAbr201501
DROP TABLE #curSBSMar201501 

DROP TABLE #curSBSSep2016		
DROP TABLE #curSBSAgo2016		
DROP TABLE #curSBSJul2016		
DROP TABLE #curSBSJun2016		
DROP TABLE #curSBSMay2016		
DROP TABLE #curSBSAbr2016		
DROP TABLE #curSBSMar2016
DROP TABLE #curSBSFeb2016
DROP TABLE #curSBSEne2016
DROP TABLE #curSBSDic2015
DROP TABLE #curSBSNov2015
DROP TABLE #curSBSOct2015
DROP TABLE #curSBSSep2015
DROP TABLE #curSBSAgo2015
DROP TABLE #curSBSJul2015
DROP TABLE #curSBSJun2015
DROP TABLE #curSBSMay2015
DROP TABLE #curSBSAbr2015
DROP TABLE #curSBSMar2015