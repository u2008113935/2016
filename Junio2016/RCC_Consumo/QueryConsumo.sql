

/*

	BUENAS TARDES ; SE SOLICITA POR FAVOR LA SIGUIENTE INFORMACION, EN ATENCION AL MEMORANDUM N°06369-2016-G-CMACHYO :
	RELACION DE CLIENTES SEGUN RCC AL 30-04-2016 ( CLIENTES DE LA CAJA  CON CREDITOS CONSUMO) 
	CODIGO DE CLIENTE
	NUMERO DE ENTIDADES ( )
	TIPO DE CREDITO POR CADA UNO DE LAS ENTIDADES
	SALDO CAPITAL
	TEM
	CALIFICACION EN EL SISTEMA 	

*/


SET LANGUAGE SPANISH;

DECLARE @nTipCamb MONEY
SET @nTipCamb = (
SELECT -- dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,
		nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) = '2016-05'	
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 
)


SELECT	
	Anio= YEAR(A.DFECDESCRE), Mes = MONTH (A.DFECDESCRE), NombreMes = DATENAME(MONTH, A.DFECDESCRE), 
	TipoCredito = P.cDesTipCre, SubTipoCredito = P.cDesSubTip, Producto = P.cDesProCre, SubProducto = P.cDesSubcRE,	  
	CodigoCliente = B.cCodCliente, NombreCliente = C.cNomCliente, 
	NroDocumento = ISNULL(C.cNroDocIde, C.cNroDocTri), C.cCodSbs,
	CodigoCredito = A.cCodCtaCre, MontoOtorgado = A.nMonCapDes, 
	A.cCodTipMon,
	Moneda = CASE A.cCodTipMon 
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
			END, 
	MontoOtorgadoSoles	= 
		CASE A.cCodTipMon
			WHEN '1' THEN A.nMonCapDes
			WHEN '2' THEN @nTipCamb * A.nMonCapDes
		END,			
	TEM = A.nTasintCom ,			
	SaldoCapitalSoles = (CASE WHEN A.cEstCreCon IN ('F', 'H')
						THEN (A.nMonCapDes - A.nMonCapPag) 
							* CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCamb ELSE 1 END
									ELSE 0 END),						
	EstadoCredito =
			CASE  A.cEstCreCon
				WHEN 'G' then 'CANCELADO' 
				ELSE D.cDesConCre
			END		
INTO #curListDatos01	-- DROP TABLE #curListDatos01
FROM KPYMCRECONVEN A
	INNER JOIN [GENMCRECLI] B
		ON B.cCodCtaCre = A.cCodCtaCre	
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente = B.cCodCliente		
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'	
WHERE	A.cEstCreCon IN ('F','H')	
		AND A.cCodTipCre = '03'
ORDER BY YEAR(A.DFECDESCRE), MONTH (A.DFECDESCRE)	


-- (132,754 row(s) affected)
-- SELECT * FROM #curListDatos01


CREATE NONCLUSTERED INDEX #curListDatos01_CodigoCredito_IXN ON #curListDatos01 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curListDatos01_CodigoCliente_IXN ON #curListDatos01 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curListDatos01_cCodSbs_IXN ON #curListDatos01 (cCodSbs)

----

/*

SELECT * FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae
WHERE CNUDOCI = '43111949'    

*/


SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN, A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4
INTO #curSBS00		-- DROP TABLE #curSBS00 
FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curListDatos01 B
		ON B.cCodSbs = A.CCODSBS
ORDER BY A.CCODSBS 

-- (132,638 row(s) affected)

CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)

SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN, A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4
INTO #curSBS01		-- DROP TABLE #curSBS01
FROM #curSBS00 A

-- (123,067 row(s) affected)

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


SELECT TCR, TCRI
INTO #curProd	--	DROP TABLE #curProd
FROM DetSbs
GROUP BY TCR, TCRI

DELETE FROM #curProd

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

-- (304,477 row(s) affected)

CREATE NONCLUSTERED INDEX #curSBS03_CCODSBS_IXN ON #curSBS03 (CCODSBS)

/*
	SELECT * FROM #curSBS03
	--WHERE CCODSBS = '0076639469'
	ORDER BY CCODSBS

SELECT * FROM #curSBS03		-- (190,006 row(s) affected)
SELECT * FROM #curSBS01		-- (123,067 row(s) affected)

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
		Normal = A.NPORCAL0, CPP = A.NPORCAL1, DEFICIENTE = A.NPORCAL2, DUDOSO = A.NPORCAL3, PERDIDA = A.NPORCAL4,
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


-- (304,477 row(s) affected)

CREATE NONCLUSTERED INDEX #curSBS04_CCODSBS_IXN ON #curSBS04 (CCODSBS)

-- SELECT TOP 2 * FROM #curSBS04

SELECT  A.*, 
		CantidadEnt = ISNULL(B.NumEnt,0),  CalificacionCaja = ISNULL(B.Calif,'SIN REGISTRO'), 
		--Normal = ISNULL(B.Normal,'SIN REGISTRO'), B.CPP, B.DEFICIENTE, B.DUDOSO, B.PERDIDA,
		NombreEntidad = ISNULL(B.cNomIFI,'SIN REGISTRO'), TipoCreditoEntidad = ISNULL(B.TCRI,'SIN REGISTRO'), 
		SaldoEntidad = ISNULL(B.Saldo,0), CalificacionEntidad = ISNULL(B.CalifEnt,'SIN REGISTRO')
FROM #curListDatos01 A
	INNER JOIN #curSBS04 B	
		ON B.CCODSBS = A.cCodSbs
--WHERE A.NroDocumento = '43111949'
ORDER BY A.CCODSBS

-- (333,213 row(s) affected)

SELECT  A.*, 
		CantidadEnt = ISNULL(B.NumEnt,0),  CalificacionCaja = ISNULL(B.Calif,'SIN REGISTRO'), 
		--Normal = ISNULL(B.Normal,'SIN REGISTRO'), B.CPP, B.DEFICIENTE, B.DUDOSO, B.PERDIDA,
		NombreEntidad = ISNULL(B.cNomIFI,'SIN REGISTRO'), TipoCreditoEntidad = ISNULL(B.TCRI,'SIN REGISTRO'), 
		SaldoEntidad = ISNULL(B.Saldo,0), CalificacionEntidad = ISNULL(B.CalifEnt,'SIN REGISTRO')
FROM #curListDatos01 A
	LEFT JOIN #curSBS04 B	
		ON B.CCODSBS = A.cCodSbs
--WHERE A.NroDocumento = '43111949'
WHERE B.Calif IS NULL 
ORDER BY A.CCODSBS


-- (333,408 row(s) affected)


SELECT COUNT(*) FROM #curSBS04			-- 304,477
SELECT COUNT(*) FROM #curListDatos01 A	-- 132,754