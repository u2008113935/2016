
/*
	
	base de datos, creditos cancelados y vigentes entre los años 2010 al 2016, que regitran garantia NRDOI, NRTPS y RPHIP 
	con 100% Normal en los ultimos 06 Meses, que no tengas mas de 03 entidades con creditos vigentes, que no tengan 
	creditos HIpotecarios vigentes.

*/


SET LANGUAGE SPANISH;

DECLARE @nTipCamb MONEY
SET @nTipCamb = (
SELECT -- dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,
		nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) = '2016-06'	
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 
)


SELECT	
	Anio= YEAR(A.DFECDESCRE), Mes = MONTH (A.DFECDESCRE), NombreMes = DATENAME(MONTH, A.DFECDESCRE), 
	TipoCredito = P.cDesTipCre, SubTipoCredito = P.cDesSubTip, Producto = P.cDesProCre, SubProducto = P.cDesSubcRE,	  
	CodSbs = ISNULL(C.cCodSbs,''), CodigoCliente = B.cCodCliente, NombreCliente = C.cNomCliente, 	
	CodigoCredito = A.cCodCtaCre, 
	EstadoCredito =
			CASE  A.cEstCreCon
				WHEN 'G' then 'CANCELADO' 
				ELSE D.cDesConCre
			END,
	FechaDesembolso = LEFT(CAST(A.DFECDESCRE AS DATE),10), B.cCodLinCre,
	CodigoAsesor = A.cCodUsuAna, NombreAsesor =	SP.cNomPerson, Oficina = O.cDesOficin, Zona = ZON.cDesZona	
INTO #curListDatos01	-- DROP TABLE #curListDatos01
FROM KPYMCRECONVEN A
	INNER JOIN [GENMCRECLI] B
		ON B.cCodCtaCre = A.cCodCtaCre	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente = B.cCodCliente		
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'	
	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna

WHERE	A.cEstCreCon IN ('F','H','I','G')	
		-- AND A.cCodTipCre = '03'
		AND LEFT(CAST(A.DFECDESCRE AS DATE),10) >= '20100101'		
ORDER BY YEAR(A.DFECDESCRE), MONTH (A.DFECDESCRE)	

-- (1,136,995 row(s) affected)

CREATE NONCLUSTERED INDEX #curListDatos01_CodigoCredito_IXN ON #curListDatos01 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curListDatos01_CodigoCliente_IXN ON #curListDatos01 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curListDatos01_CodSbs_IXN ON #curListDatos01 (CodSbs)

-----------------------------------------

SELECT  A.*,
		B.cCodTipGar, B.cCodGarCli ,DescripcionTipoGarantia = C.cdestipgar
INTO #curListDatos02		-- DROP TABLE #curListDatos02
FROM #curListDatos01 A
	INNER JOIN KPYDGarLinCre B	
		ON B.cCodLinCre = A.cCodLinCre
	INNER JOIN GENDGARANTIA C
		ON C.CCODgarant = B.CCODTIPGAR
WHERE B.cCodTipGar IN ('NRDOI', 'NRTPS', 'RPHIP')

-- (78,468 row(s) affected)

CREATE NONCLUSTERED INDEX #curListDatos02_CodigoCredito_IXN ON #curListDatos02 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curListDatos02_CodigoCliente_IXN ON #curListDatos02 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curListDatos02_CodSbs_IXN ON #curListDatos02 (CodSbs)

-----------------------------------------
-- SBS

SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN, A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4
INTO #curSBS00		-- DROP TABLE #curSBS00 
FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curListDatos01 B
		ON B.CodSbs = A.CCODSBS
ORDER BY A.CCODSBS 

-- (998,804 row(s) affected)

CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)

SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN, A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4
INTO #curSBS01		-- DROP TABLE #curSBS01
FROM #curSBS00 A

-- (381,218 row(s) affected)

CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)

--- INSERTANDO LA CALIFICACION

SELECT  A.*, 
		CantidadEnt = B.NCANENT, 
		Calificacion = CASE B.CCLAFIN
						WHEN 0 THEN 'NORMAL'
						ELSE 'SIN CALIFICACION' END,		
		Normal =  ISNULL(B.NPORCAL0,0)
FROM #curListDatos02 A
	LEFT JOIN #curSBS01 B
		ON B.CCODSBS = A.CodSbs
WHERE B.CCLAFIN = 0 AND B.NCANENT <= 3  -- (51,347 row(s) affected)

-- (78,468 row(s) affected)

DROP TABLE #curListDatos01
DROP TABLE #curListDatos02
DROP TABLE #curSBS01
DROP TABLE #curSBS00