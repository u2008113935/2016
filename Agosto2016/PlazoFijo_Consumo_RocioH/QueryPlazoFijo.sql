
/*

BUEN DIA, SE SOLICITA POR FAVOR  INFORMACION DE TODOS LOS CLIENTES QUE CUENTEN CON CUENTAS PLAZO FIJO, 
QUE CONTENGA LOS SIGUIENTES PARAMETROS:

- Código cliente-deposito
- Nombre y Apellido
- Dirección
- Telefono
- Correo Electronico
- Deposito - Plazo Fijo 
- Monto del Deposito
- Modalidad Retiro de Intereses  -- no se
- Individual/mancomunado  -- no se
- Créditos en el sist. Financiero- incluida La Caja
- Deposito - vinculado a plazo fijo  -- no se
- Tipo de Crédito en el sistema Financiero  
- Calificación en el sistema Financiero los ultimos 6 meses
- Saldo capital - último RCC 

*/


SELECT  --TOP 100 
		CodSBS = ISNULL(C.cCodSbs,''), 	CodigoCliente = A.cCodCliente, C.cNomCliente, 
		Direccion = DC.cDirCliente , Telefono = C.cNroTelPer , Email =  ISNULL(C.cCorEleCli,'') , 
		A.cCodTipPro, ProductoAhorro = B.cDesTipPro, BB.cCodTipSub, SubProductoAhorro = CC.cDesTipAho,
		Cuenta = A.cCodCuenta, MontoDeposito =  A.nMonDepApe ,		
		A.cCodEstCta, EstadoCuenta = D.cDesEstCta, 
		FechaApertura = LEFT(CAST(A.dFecApeCta AS DATE),10), FechaCancelac = ISNULL(LEFT(CAST(A.dFecCanCta AS DATE),10),''), 
		A.cCodOficin, Oficina = O.cDesOficin

INTO #curListPlazoFijo		-- DROP TABLE #curListPlazoFijo
--SELECT TOP 50 * 
FROM [HYO00409\HISTORICO].SOFCMACHYO_201608.DBO.AHOMCUENTA A		
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201608.DBO.AHOTTipProduc B
		ON A.cCodTipPro = B.cCodTipPro	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201608.DBO.AHOTEstCta D
		ON D.cCodEstCta = A.cCodEstCta
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201608.DBO.[GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin 

	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMCLIENTES] C 				
		ON C.cCodCliente = A.cCodCliente				
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMDirecc] DC							
		ON DC.cCodCliente = C.CCODCLIENTE AND DC.bDirPredet = '1'

	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201608.DBO.[AHODCtaPlaFij] BB
		ON BB.cCodCuenta = A.cCodCuenta	
	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201608.DBO.AHOTTipSubPro CC
		ON CC.cCodTipSub = BB.cCodTipSub AND CC.lConEstado = 1 

WHERE	A.cCodEstCta IN ('A','B') 
		AND A.cCodTipPro = '22'	
ORDER BY A.dFecApeCta, A.cCodCliente

-- (41,767 row(s) affected)

SELECT * FROM #curListPlazoFijo

-- SELECT * FROM AHOTEstCta


CREATE NONCLUSTERED INDEX #curListPlazoFijo_CodSBS_IXN ON #curListPlazoFijo(CodSBS)


SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		-- DROP TABLE #curSBS00		
FROM HYO00401.CRICMACHYO.dbo.urirccmae A
	INNER JOIN #curListPlazoFijo B
		ON B.CodSBS = A.CCODSBS
ORDER BY A.CCODSBS 


CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00(CCODSBS)


SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01	-- DROP TABLE #curSBS01		
FROM #curSBS00 A


CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)

-- SELECT * FROM #curSBS01 ORDER BY CCODSBS

SELECT  CLIM.CCODSBS, CLIM.NCANENT, 
		CalSBSJulio2016 = CASE CLIM.CCLAFIN 
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'
							WHEN 8 THEN 'NORMAL'
							ELSE 'NO REGISTRA' END, 		
		CalSBSJunio2016 = CASE B.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSMayo2016 = CASE C.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSAbril2016 = CASE D.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSMarzo2016 = CASE E.CCLAFIN
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'									
							ELSE 'NO REGISTRA' END, 
		CalSBSFebrero2016 = CASE F.CCLAFIN
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'									
								ELSE 'NO REGISTRA' END 
 
INTO #curTab05	-- DROP TABLE #curTab05
FROM #curSBS01 CLIM		
	LEFT JOIN HYO00401.CRICMACHYO.dbo.urirccmae_1 B
		ON B.CCODSBS = CLIM.cCodSBS
	LEFT JOIN HYO00401.CRICMACHYO.dbo.urirccmae_2 C
		ON C.CCODSBS = CLIM.cCodSBS
	LEFT JOIN HYO00401.CRICMACHYO.dbo.urirccmae_3 D
		ON D.CCODSBS = CLIM.cCodSBS
	LEFT JOIN HYO00401.CRICMACHYO.dbo.urirccmae_4 E
		ON E.CCODSBS = CLIM.cCodSBS
	LEFT JOIN HYO00401.CRICMACHYO.dbo.urirccmae_5 F
		ON F.CCODSBS = CLIM.cCodSBS
/*
WHERE	CLIM.CCLAFIN = 0 
		AND B.CCLAFIN = 0 AND C.CCLAFIN = 0 
		AND D.CCLAFIN = 0 AND E.CCLAFIN = 0 
		AND F.CCLAFIN = 0 AND CLIM.CCLAFIN = 0
	--AND CLIM.NCANENT <= 3 
*/


SELECT * FROM #curTab05 -- (13,504 row(s) affected)

--

SELECT  A.CCODSBS, A.CCODEMP, A.CTIPCRE, A.NSALDOS, A.CCALEMP --, A.*				
INTO #curSBS02		-- DROP TABLE #curSBS02
FROM HYO00401.CRICMACHYO.DBO.urirccsal A
	 INNER JOIN #curTab05 B
		ON B.CCODSBS = A.CCODSBS
WHERE LEFT(A.CCTACON,4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426','7215','7225')	
	--AND A.CCODSBS = '0031846692'
-- (574,636 row(s) affected)	

CREATE NONCLUSTERED INDEX #curSBS02_CCODSBS_IXN ON #curSBS02 (CCODSBS)



CREATE TABLE #curProd
(TCR CHAR(2),TCRI CHAR(100))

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


SELECT  A.CCODSBS, A.CCODEMP, A.CTIPCRE, P.TCRI, A.NSALDOS, A.CCALEMP, B.cNomIFI
INTO #curSBS03	
FROM #curSBS02 A
	INNER JOIN HYO00401.CRICMACHYO.DBO.URIRCCMIFI B
		ON B.cCodIFI COLLATE SQL_Latin1_General_CP1_CI_AS = A.CCODEMP
	LEFT JOIN #curProd P
		ON P.TCR COLLATE SQL_Latin1_General_CP1_CI_AS = A.CTIPCRE
ORDER BY A.CCODSBS
-- (37,081 row(s) affected)

CREATE NONCLUSTERED INDEX #curSBS03_CCODSBS_IXN ON #curSBS03 (CCODSBS)


SELECT 
		CCODSBS, CCODEMP, CTIPCRE, TCRI, NSALDOS, CCALEMP, cNomIFI
FROM #curSBS03 
ORDER BY CCODSBS


SELECT CTIPCRE, TCRI
FROM #curSBS03 
GROUP BY CTIPCRE, TCRI

--

-- SELECT * FROM #curSBS03 WHERE CCODSBS = '0000110329'

SELECT 
	CCODSBS, 	
	ConsumoRevolventesCant = ISNULL(CASE WHEN CTIPCRE = 11 THEN 1 END,0), 
	ConsumoRevolventesSaldo =  ISNULL(CASE WHEN CTIPCRE = 11 THEN (NSALDOS) END,0),                                                                      
	ConsumoNORevolventesCant = ISNULL(CASE WHEN CTIPCRE = 12 THEN 1 END,0), 
	ConsumoNORevolventesSaldo =  ISNULL(CASE WHEN CTIPCRE = 12 THEN (NSALDOS) END,0), 
	HipotecariosCant = ISNULL(CASE WHEN CTIPCRE = 13 THEN 1 END,0), 
	HipotecariosSaldo =  ISNULL(CASE WHEN CTIPCRE = 13 THEN (NSALDOS) END,0), 
	MicroempresasCant = ISNULL(CASE WHEN CTIPCRE = 10 THEN 1 END,0), 
	MicroempresasSaldo =  ISNULL(CASE WHEN CTIPCRE = 10 THEN (NSALDOS) END,0), 
	MedianasCant = ISNULL(CASE WHEN CTIPCRE = 08 THEN 1 END,0), 
	MedianasSaldo =  ISNULL(CASE WHEN CTIPCRE = 08 THEN (NSALDOS) END,0), 
	PequeniasCant = ISNULL(CASE WHEN CTIPCRE = 09 THEN 1 END,0), 
	PequeniasSaldo =  ISNULL(CASE WHEN CTIPCRE = 09 THEN (NSALDOS) END,0) 	                                                              	                                                                           	                                                                   
	 		
INTO #curSBS04		-- DROP TABLE #curSBS04
FROM #curSBS03 
--WHERE CCODSBS = '0000110329'

-- SELECT * FROM #curSBS04

SELECT  
		CCODSBS, 
		ConsumoRevolventesCant = SUM(ConsumoRevolventesCant), 
		ConsumoRevolventesSaldo = SUM(ConsumoRevolventesSaldo),
		ConsumoNORevolventesCant = SUM(ConsumoNORevolventesCant),
		ConsumoNORevolventesSaldo = SUM(ConsumoNORevolventesSaldo),
		HipotecariosCant = SUM(HipotecariosCant),
		HipotecariosSaldo = SUM(HipotecariosSaldo),
		MicroempresasCant = SUM(MicroempresasCant),
		MicroempresasSaldo = SUM(MicroempresasSaldo),
		MedianasCant = SUM(MedianasCant),
		MedianasSaldo = SUM(MedianasSaldo),
		PequeniasCant = SUM(PequeniasCant),
		PequeniasSaldo = SUM(PequeniasSaldo)

INTO #curSBS05
FROM #curSBS04
--WHERE CCODSBS = '0000110329'
GROUP BY CCODSBS

---

SELECT * FROM #curSBS05 ORDER BY CCODSBS


SELECT * FROM #curTab05

-- FINAL

-- SELECT * FROM #curListPlazoFijo -- (41,767 row(s) affected)


SELECT  A.*, 
		--B.CCODSBS, 
		B.NCANENT, B.CalSBSJulio2016, B.CalSBSJunio2016, B.CalSBSMayo2016, B.CalSBSAbril2016, B.CalSBSMarzo2016,
		B.CalSBSFebrero2016	,
		S.ConsumoRevolventesCant , S.ConsumoRevolventesSaldo , S.ConsumoNORevolventesCant , S.ConsumoNORevolventesSaldo	,
		S.HipotecariosCant , S.HipotecariosSaldo , S.MicroempresasCant , S.MicroempresasSaldo , S.MedianasCant , S.MedianasSaldo ,
		S.PequeniasCant , S.PequeniasSaldo

FROM #curListPlazoFijo A
	LEFT JOIN #curTab05 B
		ON B.CCODSBS = A.CodSBS
	LEFT JOIN #curSBS05 S
		ON S.CCODSBS = A.CodSBS
--WHERE A.CodSBS = '0000110329'
ORDER BY A.CodigoCliente






