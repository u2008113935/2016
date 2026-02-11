
--SELECT	FechaProceso = LEFT(CAST(A.dFecProces AS DATE),10),
--	B.CCODCLIENTE,	A.ccodctacre, A.ccodtipmon, 
--	SaldoCarteraVigente = 
--	CASE 
--		WHEN A.ccodtipmon = '1' THEN A.nmonsalcap 
--		WHEN A.ccodtipmon = '2' THEN A.nmonsalcap * A.nTipCamFij
--	END,	
--	A.nTipCamFij,	A.nDiaAtrCre,	A.cEstCreCon, A.cCodTipCre,	A.cCodProduc,	
--	A.cCodSubPro,	A.cCodModCre, A.cCodConven,	A.cCodOficin,	
--	FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10), A.ccodusuana
--INTO #curListDatos00
--FROM KPYHSALCARTOT A
--	INNER JOIN GENMCRECLI B
--		ON A.CCODCTACRE = B.CCODCTACRE	
--WHERE A.DFECPROCES = '20150131'
--	AND A.CESTCRECON IN ('F','H')
--ORDER BY A.DFECPROCES

/*
	DROP TABLE #curListDatos00
*/
-----------------------------------------------------

--SELECT COUNT(DISTINCT ccodctacre)
--FROM #curListDatos00 
---- (208,231 row(s) affected)


--SELECT	SaldoCarteraVigente = SUM(SaldoCarteraVigente)
--FROM #curListDatos00

--DROP TABLE #curListDatos00

-----------------------------------------------------

SET LANGUAGE spanish;
DECLARE @dFechaInicio DATE, @dFechaFin DATE

SET @dFechaInicio = '2015-01-01'
SET @dFechaFin = '2016-02-29'

SELECT dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,nTipCambio = nTipCamFij
INTO #curListTasa
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) >= LEFT(@dFechaInicio,7) --'2015-01'
	AND LEFT(CAST(dFecTipCam AS DATE),7) <= LEFT(@dFechaFin,7) -- '2016-03' 
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7), nTipCamFij 

/*
	SELECT * FROM #curListTasa

	DROP TABLE #curListTasa
	DROP TABLE #curListDatos01

*/


SELECT	
	Anio= YEAR(A.DFECDESCRE), Mes = MONTH (A.DFECDESCRE),
	NombreMes = DATENAME(MONTH, A.DFECDESCRE),	
	CodigoCliente = B.cCodCliente, 	A.cCodCtaCre, A.cCodSolCre,
	A.cCodTipMon, MontoDesembolsado = A.nMonCapDes, A.cCodConven,  				
	FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10),				
	FechaCancelacion = ISNULL(LEFT(CAST(A.dFecCulCre AS DATE),10),''),
	A.cCodTipCre, A.cCodProduc, A.cCodSubPro,
	TEM = A.nTasintCom ,TipoTasa = A.cTipTasCom,
	DetalleTipoTasa =
	Case A.cTipTasCom
		When 'TM' THEN 'ESPECIAL MAYOR'
		When 'TT' THEN 'DE TABLA'
		When 'TM' THEN 'DE ADMINISTRAC'
		When 'TJ' THEN 'DE JEFATURA'
		When 'TG' THEN 'DE GERENCIA'
		When 'ES' THEN 'GER OPE/FINAN'
		ELSE A.cTipTasCom END,			
	PlazoInicial = A.nNumDiaApr,
	CuotasAprobadas = A.nNumCuoApr,
	DiasGracia = A.nNumDiaGra,
	FormaPago= ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra),			
	PlazoHastaLaCanc=
	ISNULL(
	DATEDIFF(DAY,LEFT(CAST(A.dFecDesCre AS DATE),10),LEFT(CAST(A.dFecCulCre AS DATE),10)),''),		 		
	Estado = A.cEstCreCon, B.cCondicCon, A.cCodOficin	 	 	
INTO #curListDatos01
FROM KPYMCRECONVEN A
	INNER JOIN [GENMCRECLI] B
		ON B.cCodCtaCre = A.cCodCtaCre		
WHERE 	A.dFecDesCre >= @dFechaInicio
	AND A.dFecDesCre <= @dFechaFin
	AND A.cEstCreCon IN ('F','H','G','I')					

/*
	SELECT A.* 
	FROM #curListDatos01 A
	ORDER BY A.FechaDesembolso

	-- (297,837 row(s) affected)
*/

SELECT  
	A.Anio, A.Mes, A.NombreMes, A.CodigoCliente, C.cNomCliente, 
	Genero = ISNULL(PP.cCodSexo,'0'), PersonasCargo =  isnull(PP.cNroPerCar,'0'),		
	CodigoCredito = A.cCodCtaCre, A.cCodSolCre, A.cCodTipMon, A.MontoDesembolsado,
	A.TEM, A.TipoTasa, A.DetalleTipoTasa, A.cCodTipCre, A.cCodProduc, A.cCodSubPro,
	TipoCredito = P.cDesTipCre, SubTipoCredito = P.cDesSubTip, Producto = P.cDesProCre, 
	SubProducto = P.cDesSubcRE, A.cCodConven, Campania = ISNULL(Co.cDesConven,'NO REGISTRA'),
	A.FechaDesembolso, A.FechaCancelacion, A.PlazoInicial, A.CuotasAprobadas, A.DiasGracia,
	A.FormaPago, A.PlazoHastaLaCanc, 
	EstadoCredito =
		CASE  A.Estado
			WHEN 'G' then 'CANCELADO' 
			ELSE D.cDesConCre
		END,
	A.cCodOficin, O.cDesOficin, ZON.cAbrZona		
INTO #curListDatos02
FROM #curListDatos01 A
	LEFT JOIN KPYMConvenios Co
		ON Co.cCodConven = A.cCodConven --AND Co.cCodEstCon = 'A'
	INNER JOIN GENTOficinas O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = A.CodigoCliente	
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'
	LEFT JOIN CMACHYOCLI_MANIANA.dbo.CLIMPERNAT PP				
		ON PP.cCodCliente = C.CCODCLIENTE
	INNER JOIN [KPYTEstCreCon] EC 
		ON EC.cEstCreCon = A.Estado
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
WHERE A.cCodTipMon = 1
	AND Co.cCodConven IN ( SELECT cCodConven FROM KPYMConvenios
							WHERE dFecRegCon IS NOT NULL)	
ORDER BY A.FechaDesembolso

-- (297,794 row(s) affected)
-- (178,203 row(s) affected)


SELECT * FROM #curListDatos02
SELECT *  FROM #curListTasa


DROP TABLE #curListTasa
DROP TABLE #curListDatos01
DROP TABLE #curListDatos02

