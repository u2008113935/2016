/*
	
	Se solicita por favor nos puedan enviar data de la campaña escolar 2014, 2015 y 2016 según 
	el archivo adjunto. La información es urgente a fin de estimar las metas de la campaña escolar 2017

*/


SET LANGUAGE SPANISH;

DECLARE @nTipCambio MONEY,	@dFecTipCam DATE, @dFechaInicio DATE, @dFechaFin DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-10-01')	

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

CREATE NONCLUSTERED INDEX ##curListDatos01_CodigoCliente_IXN ON #curListDatos01 (CodigoCliente)
CREATE NONCLUSTERED INDEX ##curListDatos01_cCodCtaCre_IXN ON #curListDatos01 (cCodCtaCre)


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
		Campania = ISNULL(Co.cDesConven,'NO REGISTRA'), DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA'), A.cCodLinCre,
		ModalidadCredito = ISNULL(M.cDesModCre,'NO REGISTRA'), OperacionSolicitada = ISNULL(N.cDesMotSol,'NO REGISTRA')
				
INTO #curListDatos02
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

WHERE Co.cCodConven IN ( SELECT cCodConven FROM KPYMConvenios
							WHERE dFecRegCon IS NOT NULL AND cDesConven LIKE '%cam%escolar%2015%')	
ORDER BY A.Anio, A.Mes

-- (13,966 row(s) affected) -- 2013
-- (27,200 row(s) affected) -- 2014
-- (30,960 row(s) affected) -- 2015

/*
		SELECT cCodConven,* 
		FROM KPYMConvenios
		WHERE dFecRegCon IS NOT NULL AND cDesConven LIKE '%cam%escolar%2013%'
*/

SELECT * FROM #curListDatos02
-- (13,966 row(s) affected) -- 2013
-- (27,200 row(s) affected) -- 2014
-- (30,960 row(s) affected) -- 2015


-- DROP TABLE #curListDatos02


--SELECT  B.*, 
--		CodigoGarantia = A.CCODGARCLI, CodigoGarante = A.CCODCLIENTE, NombreGarante = D.cNomCliente, 
--		TipoGarantia = A.CCODTIPGAR, DescripcionTipoGarantia = C.cdestipgar		
----INTO #curListGarant		
--FROM #curListDatos02 B 
--	INNER JOIN KPYDGARLINCRE A
--		ON A.cCodLinCre = B.cCodLinCre
--	INNER JOIN GENDGARANTIA C
--		ON C.CCODgarant = A.CCODTIPGAR
--	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] D
--		ON D.cCodCliente = A.CCODCLIENTE
--WHERE A.cCodEstGar = 'A' AND C.lconestado = '1'
--ORDER BY B.CodigoCredito


--SELECT * FROM #curListGarant WHERE CodigoCredito = '107011101003882264'

--SELECT CodigoCredito, COUNT(CodigoCredito)
--FROM #curListGarant
--GROUP BY CodigoCredito
--HAVING COUNT(CodigoCredito) > 1



DROP TABLE #curListDatos01
DROP TABLE #curListDatos02
--DROP TABLE #curListGarant

