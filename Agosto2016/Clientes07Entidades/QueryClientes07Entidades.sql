
-- REQUE

/*
	Se solicita el listado de clientes con relación crediticia con mas de 07  entidades.
*/

-- 01 CLIENTES DE LA CARTERA VIGENTE

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
SELECT nTipCamFij
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-08-01')		

SELECT  B.cCodCliente , 
		SaldoCapital = (CASE WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) 
																	 * CASE WHEN A.cCodTipMon = '2' 
																			THEN @nTipCambio 
																			ELSE 1 
																	   END
						 ELSE 0 END)	
INTO #curClientes00
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYMCRECONVEN] A 		
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GENMCRECLI] B
		ON B.cCodCtaCre = A.cCodCtaCre
WHERE A.cEstCreCon IN ('F','H')

-- (271,374 row(s) affected)

-- 02 AGREGANDO CLIENTES

SELECT  DISTINCT A.cCodCliente , C.cCodSbs , NroDocumento = ISNULL(C.cNroDocIde, C.cNroDocTri) 
INTO #curClientes01
FROM #curClientes00 A
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente = A.cCodCliente
WHERE SaldoCapital > 0

-- (241,128 row(s) affected)


-- 03 DATOS SBS

SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		-- DROP TABLE #curSBS00		
FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curClientes01 B
		ON B.cCodSbs = A.CCODSBS
--WHERE --A.NCANENT >= 7
	--A.CCODSBS = '0031846692'
ORDER BY A.CCODSBS 
-- (230,900 row(s) affected)

CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)


SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		
FROM #curSBS00 A
-- 230,900

CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)


SELECT  A.CCODSBS, A.CCODEMP, A.CTIPCRE, A.NSALDOS, A.CCALEMP --, A.*				
INTO #curSBS02		
FROM HYO00402.CRICMACHYO_DIARIO.DBO.urirccsal A
	 INNER JOIN #curSBS01 B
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
	INNER JOIN HYO00402.CRICMACHYO_DIARIO.DBO.URIRCCMIFI B
		ON B.cCodIFI COLLATE SQL_Latin1_General_CP1_CI_AS = A.CCODEMP
	LEFT JOIN #curProd P
		ON P.TCR COLLATE SQL_Latin1_General_CP1_CI_AS = A.CTIPCRE
ORDER BY A.CCODSBS
-- (560,990 row(s) affected)

CREATE NONCLUSTERED INDEX #curSBS03_CCODSBS_IXN ON #curSBS03 (CCODSBS)

SELECT  A.CCODSBS, A.CMESPRO, NumEnt = A.NCANENT, A.CCLAFIN, 
		Calif = CASE A.CCLAFIN 
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END, 											 	
		B.CCODEMP, B.cNomIFI, B.TCRI, Saldo = B.NSALDOS, B.CCALEMP,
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
ORDER BY A.CCODSBS , A.NCANENT , B.CCODEMP
-- (560,990 row(s) affected)


CREATE NONCLUSTERED INDEX #curSBS04_CCODSBS_IXN ON #curSBS04 (CCODSBS)

/*
	SELECT B.* FROM #curSBS04 B
	WHERE B.CCODSBS = '0031846692' --'0110364164' --'0003676382'
	ORDER BY  B.NumEnt DESC
*/

SELECT  A.cCodCliente , A.cCodSbs , A.NroDocumento ,
		B.CMESPRO, B.NumEnt, B.CCLAFIN, B.Calif, B.CCODEMP, B.cNomIFI, B.TCRI, B.Saldo, B.CCALEMP, B.CalifEnt
INTO #curClientes02
FROM #curClientes01 A
	INNER JOIN #curSBS04 B
		ON A.cCodSbs = B.CCODSBS
--WHERE A.cCodSbs = '0110364164' --'0003676382'
ORDER BY B.NumEnt DESC
-- (560,990 row(s) affected)


-- REAL CANTIDAD

SELECT  cCodSbs , NumEntReal = COUNT(DISTINCT (CCODEMP)) 		
INTO #curNumEntReal
FROM #curClientes02
WHERE NumEnt >= 7
GROUP BY cCodSbs
ORDER BY COUNT(DISTINCT (CCODEMP)) 
-- 422

-- FINAL

SELECT  Zona = ZON.cAbrZona , Oficina = O.cDesOficin , A.cCodCliente , A.cCodSbs , A.NroDocumento , 
		NombreCliente = C.cNomCliente , A.NumEnt , A.Calif , A.cNomIFI , A.TCRI , A.Saldo , A.CalifEnt , B.NumEntReal
FROM #curClientes02 A
		INNER JOIN #curNumEntReal B
			ON B.cCodSbs = A.cCodSbs
		INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
			ON C.cCodCliente = A.cCodCliente
		INNER JOIN [GENTOficinas] O 
			ON O.cCodOficin = C.cCodOficina AND O.lConEstado = '1'			
		INNER JOIN [Gentofizonas] GOZ
			ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
		INNER JOIN [GentZonas] ZON
			ON ZON.nCodZona = GOZ.nCodZona	
WHERE A.NumEnt >= 7
ORDER BY A.NumEnt
-- (3,996 row(s) affected)


SELECT * FROM HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
WHERE cCodCliente = '107023381730'


DROP TABLE #curClientes00
DROP TABLE #curClientes01
DROP TABLE #curClientes02
DROP TABLE #curSBS00
DROP TABLE #curSBS01
DROP TABLE #curSBS02
DROP TABLE #curSBS03
DROP TABLE #curSBS04
DROP TABLE #curProd
DROP TABLE #curNumEntReal
