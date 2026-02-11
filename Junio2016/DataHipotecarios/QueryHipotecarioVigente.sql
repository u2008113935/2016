
/*
	relación de cliente con hipotecarios vigentes de febrero 2013 a mayo 2016, 
	discriminados por numero de entidades, CON 1 ENTIDAD, CON 2 ENTIDADES, CON 3 ENTIDADES, 
	CON 4 ENTIDADES Y CON 5 A MAS ENTIDADES.
*/

SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = 1 

SELECT  		
	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), Dia = DAY(CRE.DFECDESCRE),
	NombreMes =DATENAME(MONTH, CRE.DFECDESCRE),	
	CodigoCliente = CLI.cCodCliente, CLIM.cCodSbs, CLIM.cNomCliente,
	CodigoCredito = CRE.cCodCtaCre, CRE.cCodTipMon,				
	MontoOtorgado = 				
			CASE cre.cCodTipMon
				WHEN '1' THEN CRE.nMonCapDes  
				WHEN '2' THEN CRE.nMonCapDes * @nTipCamb
			 END, 				 			 	 
	FechaDesembolso = LEFT(CAST(CRE.dFecDesCre as date),10),	
	CRE.cCodSolCre, -- CLI.cCondicCon, 
	-- Estado = CRE.cEstCreCon, 
	EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END,		
	--CRE.cCodTipCre, CRE.cCodProduc, CRE.cCodSubPro, 
	TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, 
	ProductoCrediticio = STC.cDesProCre, SubProductoCrediticio = STC.cDesSubcRE, 		
	CodigoAsesor = CRE.cCodUsuAna, NombreAsesor	= SP.cNomPerson, CRE.cCodOficin, Oficina = O.cDesOficin ,Zona = ZON.cAbrZona
	
INTO #curTab01		--	DROP TABLE #curTab01
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 									
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN SOFCMACHYO_201603.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN SOFCMACHYO_201603.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon
WHERE CRE.cEstCreCon IN ('F','H')					
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2013-01-01'
	AND CRE.cCodTipCre = '04'
	--AND CLI.cCodCliente = '107012504683'			
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), DAY(CRE.DFECDESCRE)

-- (2,322 row(s) affected)

-- /*
CREATE NONCLUSTERED INDEX #curTab01_CodigoCredito_IXN ON #curTab01 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curTab01_CodigoCliente_IXN ON #curTab01 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curTab01_cCodSbs_IXN ON #curTab01 (cCodSbs)
-- */


--	SELECT * FROM #curTab01


SELECT	A.CCODSBS, A.NCANENT, A.CCLAFIN, A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4
INTO #curListSbs
FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae A	
	INNER JOIN #curTab01 T
		ON T.cCodSbs = A.CCODSBS
ORDER BY A.CCODSBS

-- (2,300 row(s) affected)

CREATE NONCLUSTERED INDEX #curListSbs_CCODSBS_IXN ON #curListSbs (CCODSBS)

SELECT DISTINCT CCODSBS, NCANENT, CCLAFIN, NPORCAL0, NPORCAL1, NPORCAL2, NPORCAL3, NPORCAL4
INTO #curListSbs01
FROM #curListSbs 
--WHERE CCODSBS = '0057921609'
-- (2,287 row(s) affected)

CREATE NONCLUSTERED INDEX #curListSbs01_CCODSBS_IXN ON #curListSbs01 (CCODSBS)

SELECT CCODSBS, COUNT(CCODSBS)
FROM #curListSbs01
GROUP BY CCODSBS
HAVING COUNT(CCODSBS) > 1


-- SELECT A.* FROM #curTab01 A


SELECT  A.Anio, A.Mes, A.Dia, A.NombreMes, A.CodigoCliente, A.cCodSbs, A.cNomCliente, A.CodigoCredito,
		Moneda = CASE A.cCodTipMon 
					WHEN 1 THEN 'SOLES'
					WHEN 2 THEN 'DOLARES'
				END,
		A.MontoOtorgado, A.FechaDesembolso, A.EstadoCredito, A.TipoCredito, A.SubTipoCredito, A.ProductoCrediticio,
		A.SubProductoCrediticio, A.CodigoAsesor, A.NombreAsesor, A.cCodOficin, A.Oficina, A.Zona, 
		CantidadEntidades = B.NCANENT, 
		Calificacion = CASE B.CCLAFIN 
						WHEN 0 THEN 'NORMAL'
						WHEN 1 THEN 'CPP'
						WHEN 2 THEN 'DEFICIENTE'
						WHEN 3 THEN 'DUDOSO'
						WHEN 4 THEN 'PERDIDA'
						ELSE 'NO REGISTRA'
						END,	
		NORMAL = B.NPORCAL0, CPP = B.NPORCAL1, DEFICIENTE = B.NPORCAL2, DUDOSO =B.NPORCAL3, PERDIDA = B.NPORCAL4
INTO #curTab02
FROM #curTab01 A
	LEFT JOIN #curListSbs01 B
		ON B.CCODSBS = A.cCodSbs
ORDER BY 1,2,3

-- (2,322 row(s) affected)

CREATE NONCLUSTERED INDEX #curTab02_CodigoCredito_IXN ON #curTab02 (CodigoCredito)

 
-- TIPO DE CAMBIO 

SELECT dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,nTipCambio = nTipCamFij
INTO #tc	-- DROP TABLE #tc
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) >='2013-01'
	AND LEFT(CAST(dFecTipCam AS DATE),7) <='2016-05' 
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 

-- AGREGANDO EL TIPO DE CAMBIO

ALTER TABLE #curTab02
ADD nTipCambio MONEY, dFecTipCam CHAR(7)


DECLARE @ccodcred VARCHAR(18), @nTipCambio MONEY, @dFecTipCam CHAR(7), @fecdes CHAR(7)
--Set @ccodcred = '107007101005311781'			
DECLARE cTC11 CURSOR FOR	
	SELECT DISTINCT CodigoCredito FROM #curTab02			
OPEN cTC11
FETCH cTC11 into @ccodcred
WHILE (@@FETCH_STATUS=0)
BEGIN	
						
	SET @fecdes = (SELECT RTRIM(left(cast(FechaDesembolso AS DATE),7)) 
					FROM #curTab01 	
					WHERE CodigoCredito = @ccodcred)			

	SET @nTipCambio = (SELECT RTRIM(nTipCambio) FROM #tc 
						WHERE dFecTipCam = @fecdes)

	SET @dFecTipCam = (SELECT RTRIM(dFecTipCam) FROM #tc 
						WHERE dFecTipCam = @fecdes)				
								
	UPDATE #curTab02
	SET nTipCambio = @nTipCambio, dFecTipCam = @dFecTipCam
	WHERE CodigoCredito = @ccodcred																	
				
FETCH cTC11 INTO @ccodcred
END
CLOSE cTC11
DEALLOCATE cTC11	

-- 05


-- SELECT * FROM #curTab02 


SELECT  A.Anio, A.Mes, A.Dia, A.NombreMes, A.CodigoCliente, A.cCodSbs, A.cNomCliente, A.CodigoCredito, A.Moneda, 
		A.MontoOtorgado, A.nTipCambio, A.dFecTipCam, 
		MontoOtorgadoSoles = CASE A.Moneda
								WHEN 'SOLES' THEN A.MontoOtorgado
								WHEN 'DOLARES' THEN A.MontoOtorgado * A.nTipCambio
							 END,		
		A.FechaDesembolso, A.EstadoCredito, A.TipoCredito, A.SubTipoCredito, A.ProductoCrediticio,
		A.SubProductoCrediticio, A.CodigoAsesor, A.NombreAsesor, A.cCodOficin, A.Oficina, A.Zona, 
		CantidadEntidades = ISNULL(A.CantidadEntidades,0), A.Calificacion, 
		NORMAL = ISNULL(A.NORMAL,0), CPP = ISNULL(CPP,0), DEFICIENTE = ISNULL(DEFICIENTE,0), DUDOSO = ISNULL(DUDOSO,0), 
		PERDIDA =  ISNULL(PERDIDA,0)
FROM #curTab02 A
ORDER BY 1,2,3


DROP TABLE #curTab01
DROP TABLE #curTab02
DROP TABLE #curListSbs
DROP TABLE #curListSbs01
DROP TABLE #tc