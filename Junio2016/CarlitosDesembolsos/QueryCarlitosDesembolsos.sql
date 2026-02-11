/*
	monto desembolsado de acuerdo a lo señalado en el archivo adjunto de los meses de enero, febrero, marzo, abril y 
	mayo del 2016.
	
	cDesTipCre, cDesSubCre,	cCodCliente, cCodCtaCre,	cNomCliente,	nNumCuoApr,	Plazo del credito en días,	nMonCapDes,
	nTasIntCom,	nMonIntPro,	cNroDocIde,	cDesClaCar,	dFecDesCre,	cDesConven

*/


SET LANGUAGE SPANISH;

DECLARE @nTipCamb MONEY
SET @nTipCamb = 1 


SELECT	
	Anio= YEAR(A.DFECDESCRE), Mes = MONTH (A.DFECDESCRE), NombreMes = DATENAME(MONTH, A.DFECDESCRE), 
	A.cCodTipCre, TipoCredito = P.cDesTipCre, SubTipoCredito = P.cDesSubTip, A.cCodProduc, Producto = P.cDesProCre, 
	A.cCodSubPro, SubProducto = P.cDesSubcRE,	  
	CodigoCliente = B.cCodCliente, NombreCliente = C.cNomCliente, 
	NroDocumento = ISNULL(C.cNroDocIde, C.cNroDocTri), C.cCodSbs,
	A.cCodCtaCre, CuotasAprobadas = A.nNumCuoApr, PlazoInicial = A.nNumDiaApr, 
	DiasGracia = A.nNumDiaGra, FormaPago= ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra), MontoOtorgado = A.nMonCapDes, 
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
	MontoInteresAprobado = A.nMonIntPro, MontoInteresAlaFecha =	A.nMonIntFec, MontoInteresPagado = A.nMonIntPag,	 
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
	A.cCodConven, Campania = ISNULL(Co.cDesConven, 'SIN CAMPAÑA'),
	FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10),				
	FechaCancelacion = ISNULL(LEFT(CAST(A.dFecCulCre AS DATE),10),''), 	
	DiasdeMora = A.nDiaAtrCre, 
	B.cCondicCon, 
	EstadoCredito =
			CASE  A.cEstCreCon
				WHEN 'G' then 'CANCELADO' 
				ELSE D.cDesConCre
			END,	
	A.cCodDesCre, DestinoCredito = ISNULL(D2.cDescriDes,'SIN DESTINO'),
	CodAsesor = A.cCodUsuAna, NombreAsesor = SP.cNomPerson,  	 	 	
	A.cCodOficin, NombreAgencia = O.cDesOficin, Zona = ZON.cAbrZona	
INTO #curListDatos01
FROM KPYMCRECONVEN A
	INNER JOIN [GENMCRECLI] B
		ON B.cCodCtaCre = A.cCodCtaCre	
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente = B.cCodCliente	
	LEFT JOIN KPYMConvenios Co
		ON Co.cCodConven = A.cCodConven
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = A.cCodDesCre
	LEFT JOIN GENTOficinas O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'
	LEFT JOIN SOFCMACHYO_201603.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	LEFT JOIN SOFCMACHYO_201603.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona		
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna	
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'	
WHERE	A.dFecDesCre >= '20160101'  AND A.dFecDesCre <= '20160531'
		AND A.cEstCreCon IN ('F','H','G','I')	
ORDER BY YEAR(A.DFECDESCRE), MONTH (A.DFECDESCRE)	

-- (119,275 row(s) affected)

-- SELECT TOP 5 * FROM #curListDatos01


SELECT	A.CCODSBS, A.NCANENT, A.CCLAFIN, A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4
INTO #curListSbs  -- DROP TABLE #curListSbs
FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae A	
	INNER JOIN #curListDatos01 T
		ON T.cCodSbs = A.CCODSBS
ORDER BY A.CCODSBS

-- (112,577 row(s) affected)

CREATE NONCLUSTERED INDEX #curListSbs_CCODSBS_IXN ON #curListSbs (CCODSBS)

SELECT DISTINCT CCODSBS, NCANENT, CCLAFIN, NPORCAL0, NPORCAL1, NPORCAL2, NPORCAL3, NPORCAL4
INTO #curListSbs01		-- DROP TABLE #curListSbs01
FROM #curListSbs 
--WHERE CCODSBS = '0057921609'
-- (102,808 row(s) affected)

CREATE NONCLUSTERED INDEX #curListSbs01_CCODSBS_IXN ON #curListSbs01 (CCODSBS)

SELECT * FROM #curListSbs01

-------------------------------------------------------------------
-- CALIFICACION SBS

SELECT  A.* , 	
		CantidadEntidades = ISNULL(B.NCANENT,0), 
		Calificacion = CASE B.CCLAFIN 
						WHEN 0 THEN 'NORMAL'
						WHEN 1 THEN 'CPP'
						WHEN 2 THEN 'DEFICIENTE'
						WHEN 3 THEN 'DUDOSO'
						WHEN 4 THEN 'PERDIDA'
						ELSE 'SIN REGISTRO'
						END,		
		NORMAL = ISNULL(B.NPORCAL0,0), CPP = ISNULL(B.NPORCAL1,0), DEFICIENTE = ISNULL(B.NPORCAL2,0), 
		DUDOSO = ISNULL(B.NPORCAL3,0), PERDIDA = ISNULL(B.NPORCAL4,0)
INTO #curListDatos02
FROM #curListDatos01 A
	LEFT JOIN #curListSbs01 B
		ON B.CCODSBS = A.cCodSbs

-- (119,275 row(s) affected)

-- SOLES
SELECT  Anio, Mes, NombreMes, TipoCredito, SubTipoCredito, Producto, SubProducto, CodigoCliente, NombreCliente, NroDocumento, 
		CodigoCredito = cCodCtaCre, CuotasAprobadas, PlazoInicial, DiasGracia, FormaPago, MontoOtorgado, Moneda, MontoOtorgadoSoles,
		MontoInteresAprobado, MontoInteresAlaFecha, MontoInteresPagado, TEM, TipoTasa, DetalleTipoTasa, Campania, FechaDesembolso,
		FechaCancelacion, DiasdeMora, EstadoCredito, DestinoCredito, CodAsesor, NombreAsesor, NombreAgencia, Zona, CantidadEntidades,
		Calificacion, NORMAL, CPP, DEFICIENTE, DUDOSO, PERDIDA
FROM #curListDatos02 
WHERE cCodTipMon = 1


-- DOLARES

SELECT  Anio, Mes, NombreMes, TipoCredito, SubTipoCredito, Producto, SubProducto, CodigoCliente, NombreCliente, NroDocumento, 
		CodigoCredito = cCodCtaCre, CuotasAprobadas, PlazoInicial, DiasGracia, FormaPago, MontoOtorgado, Moneda, 
		MontoOtorgadoSoles,
		MontoInteresAprobado, 
		MontoInteresAlaFecha, 
		MontoInteresPagado, 
		TEM, TipoTasa, DetalleTipoTasa, Campania, FechaDesembolso,
		FechaCancelacion, DiasdeMora, EstadoCredito, DestinoCredito, CodAsesor, NombreAsesor, NombreAgencia, Zona, CantidadEntidades,
		Calificacion, NORMAL, CPP, DEFICIENTE, DUDOSO, PERDIDA
FROM #curListDatos02 
WHERE cCodTipMon = 2

---

-- TIPO DE CAMBIO 

SELECT dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,nTipCambio = nTipCamFij
INTO #tc	-- DROP TABLE #tc
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) >='2016-01'
	AND LEFT(CAST(dFecTipCam AS DATE),7) <='2016-05' 
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 

-------------------------------------------------------------------------------------------

-- AGREGANDO EL TIPO DE CAMBIO

ALTER TABLE #curListDatos02
ADD nTipCambio MONEY, dFecTipCam CHAR(7)


DECLARE @ccodcred VARCHAR(18), @nTipCambio MONEY, @dFecTipCam CHAR(7), @fecdes CHAR(7)
		
DECLARE cTC11 CURSOR FOR	
	SELECT DISTINCT cCodCtaCre FROM #curListDatos02 WHERE cCodTipMon = 2		
OPEN cTC11
FETCH cTC11 into @ccodcred
WHILE (@@FETCH_STATUS=0)
BEGIN	
						
	SET @fecdes = (SELECT RTRIM(left(cast(FechaDesembolso AS DATE),7)) 
					FROM #curListDatos02 	
					WHERE cCodCtaCre = @ccodcred)			

	SET @nTipCambio = (SELECT RTRIM(nTipCambio) FROM #tc 
						WHERE dFecTipCam = @fecdes)

	SET @dFecTipCam = (SELECT RTRIM(dFecTipCam) FROM #tc 
						WHERE dFecTipCam = @fecdes)				
								
	UPDATE #curListDatos02
	SET nTipCambio = @nTipCambio, dFecTipCam = @dFecTipCam
	WHERE cCodCtaCre = @ccodcred																	
				
FETCH cTC11 INTO @ccodcred
END
CLOSE cTC11
DEALLOCATE cTC11	

-------------------------------------------------------------------------------------------

SELECT  Anio, Mes, NombreMes, TipoCredito, SubTipoCredito, Producto, SubProducto, CodigoCliente, NombreCliente, NroDocumento, 
		CodigoCredito = cCodCtaCre, CuotasAprobadas, PlazoInicial, DiasGracia, FormaPago, MontoOtorgado, Moneda, 
		MontoOtorgadoSoles = CASE cCodTipMon
								WHEN 1 THEN MontoOtorgado 
								WHEN 2 THEN MontoOtorgado * nTipCambio
								END,
		MontoInteresAprobado = CASE cCodTipMon
								WHEN 1 THEN MontoInteresAprobado 
								WHEN 2 THEN MontoInteresAprobado * nTipCambio
								END, 
		MontoInteresAlaFecha = CASE cCodTipMon
								WHEN 1 THEN MontoInteresAlaFecha 
								WHEN 2 THEN MontoInteresAlaFecha * nTipCambio
								END, 
		MontoInteresPagado = CASE cCodTipMon
								WHEN 1 THEN MontoInteresPagado 
								WHEN 2 THEN MontoInteresPagado * nTipCambio
								END, 
		TEM, TipoTasa, DetalleTipoTasa, Campania, FechaDesembolso,
		FechaCancelacion, DiasdeMora, EstadoCredito, DestinoCredito, CodAsesor, NombreAsesor, NombreAgencia, Zona, CantidadEntidades,
		Calificacion, NORMAL, CPP, DEFICIENTE, DUDOSO, PERDIDA,
		nTipCambio, dFecTipCam 
FROM #curListDatos02 
WHERE cCodTipMon = 2


-----------------------------------------------------------------------------------------

DROP TABLE #curListDatos01
DROP TABLE #curListDatos02
DROP TABLE #tc
DROP TABLE #curListSbs
DROP TABLE #curListSbs01