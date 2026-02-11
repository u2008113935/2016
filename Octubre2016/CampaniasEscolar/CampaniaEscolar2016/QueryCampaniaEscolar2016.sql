/*
	
	Se solicita por favor nos puedan enviar data de la campaña escolar 2014, 2015 y 2016 según 
	el archivo adjunto. La información es urgente a fin de estimar las metas de la campaña escolar 2017

*/


SET LANGUAGE SPANISH;

DECLARE @nTipCambio MONEY,	@dFecTipCam DATE, @dFechaInicio DATE, @dFechaFin DATE					
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-12-01')	

/*
SET @dFechaInicio = '2013-01-01'
SET @dFechaFin = '2015-12-31'
*/

/*
SELECT dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,nTipCambio = nTipCamFij
INTO #curListTasa
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) >= LEFT(@dFechaInicio,7) --'2015-01'
	AND LEFT(CAST(dFecTipCam AS DATE),7) <= LEFT(@dFechaFin,7) -- '2016-03' 
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7), nTipCamFij 
*/

SELECT	
	Anio= YEAR(A.DFECDESCRE), Mes = MONTH (A.DFECDESCRE), NombreMes = DATENAME(MONTH, A.DFECDESCRE), CodigoCliente = B.cCodCliente,
	 B.cCodLinCre, A.cCodCtaCre, A.cCodSolCre, MontoDesembolsado = A.nMonCapDes, 
	Moneda = CASE A.cCodTipMon 
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
			END, 
	MontoDesembolsadoSoles	= 
		CASE A.cCodTipMon
			WHEN '1' THEN A.nMonCapDes
			WHEN '2' THEN @nTipCambio * A.nMonCapDes
		END,		
	MontoInteresAprobado = A.nMonIntPro, MontoInteresAlaFecha =	A.nMonIntFec, MontoInteresPagado = A.nMonIntPag,	 
	A.cCodConven, FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10),				
	FechaCancelacion = ISNULL(LEFT(CAST(A.dFecCulCre AS DATE),10),''), A.cCodTipCre, A.cCodProduc, A.cCodSubPro,
	TEM = A.nTasintCom ,TipoTasa = A.cTipTasCom,
	DetalleTipoTasa =
	CASE A.cTipTasCom
		WHEN 'TM' THEN 'ESPECIAL MAYOR'
		WHEN 'TT' THEN 'DE TABLA'
		WHEN 'TM' THEN 'DE ADMINISTRAC'
		WHEN 'TJ' THEN 'DE JEFATURA'
		WHEN 'TG' THEN 'DE GERENCIA'
		WHEN 'ES' THEN 'GER OPE/FINAN'
		ELSE A.cTipTasCom END,			
	DiasdeMora = A.nDiaAtrCre, PlazoInicial = A.nNumDiaApr, CuotasAprobadas = A.nNumCuoApr, DiasGracia = A.nNumDiaGra, 
	FormaPago= ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra),			
	Estado = A.cEstCreCon, B.cCondicCon, A.cCodOficin, A.cCodDesCre, A.cCodUsuAna 	 	 	
INTO #curListDatos01	-- DROP TABLE #curListDatos01
FROM KPYMCRECONVEN A
	INNER JOIN [GENMCRECLI] B
		ON B.cCodCtaCre = A.cCodCtaCre		
WHERE 	-- A.dFecDesCre >= @dFechaInicio  AND A.dFecDesCre <= @dFechaFin
	A.cEstCreCon IN ('F','H','G','I')	
ORDER BY YEAR(A.DFECDESCRE), MONTH (A.DFECDESCRE)				

-- (2,075,032 row(s) affected)
-- (2,134,757 row(s) affected)

CREATE NONCLUSTERED INDEX #curListDatos01_CodigoCliente_IXN ON #curListDatos01 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curListDatos01_cCodCtaCre_IXN ON #curListDatos01 (cCodCtaCre)


/*
	SELECT * FROM #curListDatos01

	SELECT A.* FROM #curListDatos01 A
	ORDER BY A.FechaDesembolso

	DROP TABLE #curListDatos01

	SELECT * FROM KPYMConvenios
	WHERE dFecRegCon IS NOT NULL AND cDesConven LIKE '%MADRE%'

*/

/*
ZONA	OFICINA	CODIGO ASESOR	ASESOR	SITUACION SOLICITUD	ESTADO SOLICITUD	ESTADO CREDITO	TIPO OPERACION	CODIGO	CLIENTE	
TIPO CLIENTE	TIPO CREDITO	PRODUCTO	SUBPRODUCTO	GRUPO	MODALIDAD	SOLICITUD	CUENTA	GARANTIA	POLIZA	
FECHA SOLICITUD	FECHA DESEMBOLSO	MES	DESTINO	MONEDA	MON	TEM	CAPITAL DESEMBOL.	INTERES PROGRAM.	DIAS DE MORA	
PLAZO	CUOTAS	SALDO	SALDO REFINANC.	SALDO VIGENTE	SALDO VENCIDO	SALDO JUDICIAL
*/


SELECT	A.Anio, A.Mes, A.NombreMes, ZON.cAbrZona, Oficina = A.cCodOficin + ' - ' + O.cDesOficin, 
		CodigoAsesor = A.cCodUsuAna, 
		NombreAsesor = SP.cNomPerson, A.CodigoCliente, NombreCliente = C.cNomCliente, 
		CodigoCredito = A.cCodCtaCre, A.cCodSolCre, 
		EstadoCredito =
			CASE  A.Estado
				WHEN 'G' then 'CANCELADO' 
				ELSE D.cDesConCre
			END,	 
		A.MontoDesembolsado, A.Moneda, A.MontoDesembolsadoSoles, 
		A.MontoInteresAprobado, A.MontoInteresAlaFecha, A.MontoInteresPagado, A.FechaDesembolso, A.FechaCancelacion,
		A.TEM, A.TipoTasa, A.DetalleTipoTasa, A.DiasdeMora, A.PlazoInicial, A.CuotasAprobadas, A.DiasGracia, 
		TipoCredito = P.cDesTipCre,
		SubTipoCredito = P.cDesSubTip, Producto = P.cDesProCre, SubProducto = P.cDesSubcRE, A.cCodConven, 
		Campania = ISNULL(Co.cDesConven,'NO REGISTRA'), DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA'), 
		A.cCodLinCre, ModalidadCredito = ISNULL(M.cDesModCre,'NO REGISTRA'), 
		OperacionSolicitada = ISNULL(N.cDesMotSol,'NO REGISTRA') , CodigoSBS = C.cCodSbs
				
INTO #curListDatos02		-- DROP TABLE #curListDatos02

FROM #curListDatos01 A
	LEFT JOIN KPYMConvenios Co
		ON Co.cCodConven = A.cCodConven --AND Co.cCodEstCon = 'A'
	INNER JOIN GENTOficinas O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = A.CodigoCliente	
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'	
	INNER JOIN [KPYTEstCreCon] EC 
		ON EC.cEstCreCon = A.Estado
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna	
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = A.cCodDesCre	
	
	INNER JOIN KPYMSOLICITUD So
		ON So.cCodSolCre = A.cCodSolCre
	LEFT JOIN KPYTModCredit M
		ON M.cCodModCre = So.cCodModCre AND M.lConEstado = 1
	LEFT JOIN KPYTMotSolici N
		ON N.cCodMotSol = So.cCodMotSol AND N.lConEstado = 1	

/*
WHERE Co.cCodConven IN ( SELECT cCodConven FROM KPYMConvenios
							WHERE dFecRegCon IS NOT NULL AND cDesConven LIKE '%cam%escolar%2015%')	
*/
WHERE   Co.dFecRegCon IS NOT NULL 
		AND (Co.cDesConven LIKE '%cam%escolar%2013%' OR Co.cDesConven LIKE '%cam%escolar%2014%' OR
			 Co.cDesConven LIKE '%cam%escolar%2015%' OR Co.cDesConven LIKE '%cam%escolar%2016%')
ORDER BY A.Anio, A.Mes

-- ( 13,966 row(s) affected) -- 2013
-- ( 27,200 row(s) affected) -- 2014
-- ( 30,960 row(s) affected) -- 2015
-- ( 40,441 row(s) affected) -- 2016

-- (112,567 row(s) affected) -- 

/*
		SELECT cCodConven,* 
		FROM KPYMConvenios
		WHERE dFecRegCon IS NOT NULL AND cDesConven LIKE '%cam%escolar%2013%'
*/

SELECT * FROM #curListDatos02
-- (13,966 row(s) affected) -- 2013
-- (27,200 row(s) affected) -- 2014
-- (30,960 row(s) affected) -- 2015
-- ( 40,441 row(s) affected) -- 2016

-- (112,567 row(s) affected) 

-- DROP TABLE #curListDatos02

CREATE NONCLUSTERED INDEX #curListDatos02_CodigoCliente_IXN ON #curListDatos02 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curListDatos02_CodigoCredito_IXN ON #curListDatos02 (CodigoCredito)

------------------------------------------------------
-- SBS

SELECT * FROM #curListDatos02

SELECT   A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		-- DROP TABLE #curSBS00 
FROM CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curListDatos02 B
		ON B.CodigoSBS = A.CCODSBS
ORDER BY A.CCODSBS 
--  (101,752 row(s) affected)


CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)

SELECT DISTINCT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		-- DROP TABLE #curSBS01
FROM #curSBS00 A

CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)

SELECT   A.CCODSBS, A.CCODEMP, A.CTIPCRE, A.NSALDOS, A.CCALEMP				
INTO #curSBS02		-- DROP TABLE #curSBS02
FROM CRICMACHYO_DIARIO.DBO.urirccsal A
	 INNER JOIN #curSBS01 B
		ON B.CCODSBS = A.CCODSBS
WHERE LEFT(A.CCTACON,4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426','7215','7225')	

CREATE NONCLUSTERED INDEX #curSBS02_CCODSBS_IXN ON #curSBS02 (CCODSBS)


CREATE TABLE #curProd
(TCR CHAR(2),TCRI CHAR(100))

-- DELETE FROM #curProd
-- DROP TABLE #curProd 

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


SELECT  A.CCODSBS, A.CCODEMP, A.CTIPCRE, P.TCR, P.TCRI, A.NSALDOS, A.CCALEMP, B.cCodIFI, B.cNomIFI
INTO #curSBS03		 -- DROP TABLE #curSBS03
FROM #curSBS02 A
	INNER JOIN CRICMACHYO_DIARIO.DBO.URIRCCMIFI B
		ON B.cCodIFI = A.CCODEMP
	LEFT JOIN #curProd P
		ON P.TCR = A.CTIPCRE
ORDER BY A.CCODSBS

CREATE NONCLUSTERED INDEX #curSBS03_CCODSBS_IXN ON #curSBS03 (CCODSBS)

SELECT  A.CCODSBS, A.CMESPRO, NumEnt = A.NCANENT, A.CCLAFIN, 
		CalifsSBS = CASE A.CCLAFIN 
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END, 											 
		-- Normal = A.NPORCAL0, CPP = A.NPORCAL1, DEFICIENTE = A.NPORCAL2, DUDOSO = A.NPORCAL3, PERDIDA = A.NPORCAL4,
		B.cCodIFI, B.cNomIFI, B.TCR, B.TCRI, Saldo = B.NSALDOS							
INTO #curSBS04		-- DROP TABLE #curSBS04
FROM #curSBS01 A
	INNER JOIN #curSBS03 B
		ON B.CCODSBS = A.CCODSBS
--WHERE A.NCANENT = 1
ORDER BY A.CCODSBS

-- SELECT * FROM #curSBS04

SELECT	CodigoSBS = CCODSBS, NumEnt, CodCalSbs = CCLAFIN, CalifsSBS, TCR, TipoProducto = TCRI, Saldo, 
		FechaSBS = CAST(CMESPRO AS DATE), cCodIFI , NombreIFI = cNomIFI
INTO #curSBS05		-- DROP TABLE #curSBS05
FROM #curSBS04
ORDER BY CCODSBS

SELECT * FROM #curSBS05
-- (207,611 row(s) affected)

SELECT 
		CodigoSBS, NumEnt, CodCalSbs, CalifsSBS, Saldo = SUM(Saldo), FechaSBS, cCodIFI, NombreIFI
INTO #curSBS0501	-- DROP TABLE #curSBS0501
FROM #curSBS05
GROUP BY CodigoSBS, NumEnt, CodCalSbs, CalifsSBS, FechaSBS, cCodIFI, NombreIFI
ORDER BY CodigoSBS

SELECT * FROM #curSBS0501
-- (157,332 row(s) affected)

--------------------------------------

SELECT  cCodIFI, cNomIFI , *
FROM  CRICMACHYO_DIARIO.DBO.URIRCCMIFI

--------------------------------------

SELECT  DISTINCT
		CodigoSBS, NumEnt, CodCalSbs, CalifsSBS
INTO #curDetSBS06	-- DROP TABLE #curDetSBS06
FROM #curSBS05
ORDER BY CodigoSBS

-- (80,088 row(s) affected)

/*
SELECT   CodigoSBS,  COUNT(CodigoSBS)
FROM #curDetSBS06
GROUP BY CodigoSBS
HAVING COUNT(CodigoSBS) > 1
*/


------------------------------------------------------

SELECT * FROM #curDetSBS06

SELECT	A.* ,	
		NumEnt = ISNULL(B.NumEnt,0), CodCalSbs = ISNULL(B.CodCalSbs,'9'), 
		CalifsSBS = ISNULL(B.CalifsSBS,'NO REGISTRA')
INTO #curListDatos03		-- DROP TABLE #curListDatos03
FROM #curListDatos02 A
	LEFT JOIN #curDetSBS06 B
		ON B.CodigoSBS = A.CodigoSBS
--WHERE A.CodigoCliente = '107011157749'
ORDER BY A.CodigoCliente

SELECT * FROM #curListDatos03
-- (112,567 row(s) affected)

CREATE NONCLUSTERED INDEX #curListDatos03_CodigoCliente_IXN ON #curListDatos03 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curListDatos03_CodigoCredito_IXN ON #curListDatos03 (CodigoCredito)

--------------------------------------------------------------------------------------------------

SELECT 
		C.cCodSbs, A.cCodCtaCre, C.cCodCliente, FecDesemb = LEFT(CAST(A.dFecDesCre AS DATE),10), 
		FecCanc = LEFT(CAST(A.dFecCulCre AS DATE),10), FecIniSisF = LEFT(CAST(C.dFecIniSisF AS DATE),10),
		A.cEstCreCon , EstadoCredito =
							CASE  A.cEstCreCon
								WHEN 'G' then 'CANCELADO' 
								ELSE D.cDesConCre
							END, 
		A.cIndNueRep, cIndNueRepCre = A.cIndNueRep
			
INTO #curClientes01

FROM KPYMCRECONVEN A
	INNER JOIN [GENMCRECLI] B
		ON B.cCodCtaCre = A.cCodCtaCre		
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente = B.cCodCliente
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon
WHERE   C.cCodCliente = '107011157749'
		AND  A.dFecDesCre IN (SELECT MAX(A.dFecDesCre)
							  FROM KPYMCRECONVEN A 
								INNER JOIN [GENMCRECLI] B
									ON B.cCodCtaCre = A.cCodCtaCre		
							  WHERE B.cCodCliente = '107011157749' )


SELECT * FROM #curClientes01

DELETE FROM #curClientes01

DROP TABLE #curClientes01

-------------------------------------------------------------------------------------------------------

DECLARE @cCodCliente CHAR(12)			  		
			
DECLARE cCursor89 CURSOR FOR	
		
	SELECT DISTINCT CodigoCliente FROM #curListDatos03			

OPEN cCursor89
FETCH cCursor89 INTO @cCodCliente
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #curClientes01
	SELECT 
		C.cCodSbs, A.cCodCtaCre, C.cCodCliente, FecDesemb = LEFT(CAST(A.dFecDesCre AS DATE),10), 
		FecCanc = LEFT(CAST(A.dFecCulCre AS DATE),10), FecIniSisF = LEFT(CAST(C.dFecIniSisF AS DATE),10),
		A.cEstCreCon , EstadoCredito =
							CASE  A.cEstCreCon
								WHEN 'G' then 'CANCELADO' 
								ELSE D.cDesConCre
							END, 
		A.cIndNueRep, cIndNueRepCre = A.cIndNueRep
		
	FROM KPYMCRECONVEN A
		INNER JOIN [GENMCRECLI] B
			ON B.cCodCtaCre = A.cCodCtaCre		
		INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
			ON C.cCodCliente = B.cCodCliente
		LEFT JOIN [KPYTConCredit] D
			ON D.cCondicCon = B.cCondicCon
	WHERE   C.cCodCliente = @cCodCliente
			AND  A.dFecDesCre IN (SELECT MAX(A.dFecDesCre)
								  FROM KPYMCRECONVEN A 
									INNER JOIN [GENMCRECLI] B
										ON B.cCodCtaCre = A.cCodCtaCre		
								  WHERE B.cCodCliente = @cCodCliente )

FETCH cCursor89 INTO @cCodCliente
END
CLOSE cCursor89
DEALLOCATE cCursor89

-------------------------------------------------------------------------------------------------------

CREATE NONCLUSTERED INDEX #curClientes01_cCodCtaCre_IXN ON #curClientes01 (cCodCtaCre)
CREATE NONCLUSTERED INDEX #curClientes01_cCodCliente_IXN ON #curClientes01 (cCodCliente)
CREATE NONCLUSTERED INDEX #curClientes01_cCodSbs_IXN ON #curClientes01 (cCodSbs)

SELECT * FROM #curClientes01
-- (92,710 row(s) affected)

/*
SELECT * FROM #curClientes01
WHERE cIndNueRep = 'P'

UPDATE #curClientes01
SET cIndNueRep = 'N'
WHERE cIndNueRep = 'P'
-- (9,356 row(s) affected)
*/


/*
	CLIENTES NUEVOS: 
	SON AQUELLOS QUE POR 1RA VEZ OBTIENEN UN CREDITO, BAJO CUALQUIER MODALIDAD EN LA CAJA O
	AQUELLOS QUE NO REGISTRARON OPERACIONES CREDITICIAS DESPUES DE 12 MESES DE HABER CANCELADO SU ULTIMO CREDITO
	CON LA CAJA.

	CLIENTES RECURRENTES:
	SON AQUELLOS QUE TIENEN UN HISTORIAL CREDITICIO CON LA CAJA NO MENOR A SEIS MESES.

	CLIENTES NUEVOS PREFERENCIALES:
	SON AQUELLOS QUE TIENEN UN HISTORIAL CREDITICIO EN EL SISTEMA FINANCIERO NO MENOR A 12 MESES CONSECUTIVOS CON
	CALIFICACION NORMAL SEGUN EL REPORTE DE LA SBS.
*/


SELECT * FROM #curClientes01
-- (92,710 row(s) affected)

SELECT  
		A.cCodSbs, A.cCodCtaCre, A.cCodCliente, A.FecDesemb, A.FecCanc, A.FecIniSisF, A.cEstCreCon, A.EstadoCredito,
		CodCalSbs = ISNULL(B.CodCalSbs,'9'), CalifsSBS = ISNULL(B.CalifsSBS,'NO REGISTRA')		
INTO #curClientes02			-- DROP TABLE #curClientes02
FROM #curClientes01 A
	LEFT JOIN #curDetSBS06 B
		ON B.CodigoSBS = A.cCodSbs
-- (92,710 row(s) affected)

SELECT * FROM #curDetSBS06

SELECT * FROM #curClientes02


SELECT 
		cCodSbs, cCodCtaCre, cCodCliente, FecDesemb, FecCanc, FecIniSisF, cEstCreCon, EstadoCredito, CodCalSbs, 
		CalifsSBS, 
		MesesDesemb =  DATEDIFF(MONTH,FecDesemb,GETDATE()), 
		MesesCancel =  DATEDIFF(MONTH,FecCanc,GETDATE()),
		MesesSistFin =  DATEDIFF(MONTH,FecIniSisF,GETDATE()),
		CodTipCli = 
			CASE 
				 WHEN	CodCalSbs IN ('0','9')
						AND DATEDIFF(MONTH,FecDesemb,GETDATE()) > 12 
						AND cEstCreCon IN ('F','E','G')	THEN 'P' 
				 WHEN	DATEDIFF(MONTH,FecIniSisF,GETDATE()) > 6 
						AND cEstCreCon IN ('F','H','E','G') 
						AND CodCalSbs IN ('0','9') THEN 'R' 
				 WHEN	DATEDIFF(MONTH,FecCanc,GETDATE()) > 12 
						AND cEstCreCon = 'G' 
						AND CodCalSbs IN ('0','9') THEN 'N' 		 			
				 WHEN	CodCalSbs IN ('1','2','3','4','9') 
						AND cEstCreCon = 'I' THEN 'X' 
				 ELSE 'Z' 
			END,
		TipoCliente = 
			CASE 
				 WHEN	CodCalSbs IN ('0','9')
						AND DATEDIFF(MONTH,FecDesemb,GETDATE()) > 12 
						AND cEstCreCon IN ('F','E','G')	THEN 'CLIENTES PREFERENCIALES' 
				 WHEN	DATEDIFF(MONTH,FecIniSisF,GETDATE()) > 6 
						AND cEstCreCon IN ('F','H','E','G') 
						AND CodCalSbs IN ('0','9') THEN 'CLIENTES RECURRENTES' 
				 WHEN	DATEDIFF(MONTH,FecCanc,GETDATE()) > 12 
						AND cEstCreCon = 'G' 
						AND CodCalSbs IN ('0','9') THEN 'CLIENTES NUEVOS' 		 			
				 WHEN	CodCalSbs IN ('1','2','3','4','9') 
						AND cEstCreCon = 'I' THEN 'CLIENTES CON RIESGO' 
				 ELSE 'CLIENTES SIN CLASIFICACION' 
			END,
		Preferencial = 
			CASE WHEN	CodCalSbs IN ('0','9')
						AND DATEDIFF(MONTH,FecDesemb,GETDATE()) > 12 
						AND cEstCreCon IN ('F','E','G') THEN 'P' END,
		Recurrente =
			CASE WHEN	DATEDIFF(MONTH,FecIniSisF,GETDATE()) > 6 
						AND cEstCreCon IN ('F','H','E','G') 
						AND CodCalSbs IN ('0','9')  THEN 'R' END ,		
		Nuevo = 
			CASE WHEN	DATEDIFF(MONTH,FecCanc,GETDATE()) > 12 
						AND cEstCreCon = 'G' 
						AND CodCalSbs IN ('0','9') THEN 'N' END,		
		Problema = 
			CASE WHEN	CodCalSbs IN ('1','2','3','4','9') 
						AND cEstCreCon = 'I' THEN 'X' END

INTO #curClientes03		--	 DROP TABLE #curClientes03

FROM #curClientes02 
ORDER BY cCodCliente DESC

-- (92,710 row(s) affected)

------------------------------------------------------------------------------------------------------------------

SELECT  * FROM #curClientes03

SELECT cCodCliente, COUNT(cCodCliente) FROM #curClientes03 GROUP BY cCodCliente HAVING COUNT(cCodCliente) > 1 

SELECT	DISTINCT 
		cCodCliente , CodTipCli ,TipoCliente 
INTO #curClientes04		-- DROP TABLE #curClientes04
FROM #curClientes03
-- (92,682 row(s) affected)

SELECT * FROM #curClientes04 ORDER BY cCodCliente -- (92,682 row(s) affected)
SELECT * FROM #curListDatos03 ORDER BY CodigoCliente	-- (112,567 row(s) affected)


SELECT  A.* ,  B.CodTipCli , B.TipoCliente 
INTO #curListDatos04		-- DROP TABLE #curListDatos04
FROM #curListDatos03 A	
	INNER JOIN #curClientes04 B
		ON B.cCodCliente = A.CodigoCliente
ORDER BY A.CodigoCliente
		
-- (112,567 row(s) affected)


SELECT  * FROM #curListDatos04
WHERE Anio = '2016' --AND Mes = 6
ORDER BY FechaDesembolso

-- (13,952 row(s) affected) 2013
-- (27,214 row(s) affected) 2014
-- (30,960 row(s) affected) 2015
-- (40,441 row(s) affected) 2016

----------------------------------------
-- ( 13,966 row(s) affected) -- 2013
-- ( 27,200 row(s) affected) -- 2014
-- ( 30,960 row(s) affected) -- 2015
-- ( 40,441 row(s) affected) -- 2016

-- (112,567 row(s) affected) -- 