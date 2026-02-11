

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-12-01')								
					

SELECT	
		Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 		
		CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes
		,Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END 
		,TipoCambio = @nTipCambio
		,MontoDesembolsoSoles =	CASE cre.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
									END		
		,MontoDesembSolesInteres = 
		CASE cre.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes + CRE.nMonIntPro
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes + CRE.nMonIntPro * @nTipCambio
		END							
		,SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)				
		,SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END)
		,SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)
		,SaldoRefinanciado = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
										AND CRE.cCodRefina = 'S'
									THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)							
		
		,FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10) 
		,CRE.cCodTipMon 
		,TipoMoneda			=
		CASE CRE.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
		END 	
		,CRE.cEstCreCon
		,D.cCondicCon
		,EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END					
		,TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre
		,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')	
		,TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr	
		,CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson 	
		,Oficina = O.cDesOficin	,Zona = ZON.cDesZona
INTO #curCartera
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI_TARDE.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	LEFT JOIN CMACHYOCLI_TARDE.dbo.CLIMPERNAT P				
		ON P.cCodCliente = CLIM.CCODCLIENTE 	
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 														
	LEFT JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre												
	
WHERE CRE.cEstCreCon = 'F'	
	--AND CRE.cCodUsuAna IN ('KCAROE','JROMER')			 		
	AND D.cCondicCon IN ('01','04')	
	AND (STC.cDesTipCre LIKE '%MEDIANA%EMPRESA%'
			OR STC.cDesTipCre LIKE '%CORP%' OR STC.cDesTipCre LIKE '%EMP%SIST%')																											
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre


/*

	SELECT * FROM #curCartera

	SELECT *
	FROM GENMCreCli 
	WHERE cCodCtaCre = '107002101008500278' 

*/


SELECT cCodCtaCre, cCodUltPla 
INTO #curPlanActual
FROM GENMCreCli 
WHERE cCodCtaCre IN (SELECT CodigoCredito FROM #curCartera) 


/*

	SELECT * 
	FROM [KPYDPLANPAGCRE]
	WHERE cCodCtaCre = '107001101019709749' --AND dFecPagCuo IS NULL
	ORDER BY cCodPlaPag, cNumCuoPla

*/

-------------------------------------------------------------------------------------------------------------------------		
					

SELECT  TOP 1 Anio = YEAR(dFecVenPag), Mes = MONTH(dFecVenPag), NombreMes = DATENAME(MONTH,dFecVenPag),
		cCodCtaCre, cCodPlaPag, cNumCuoPla, dFecVenPag = LEFT(CAST(dFecVenPag AS DATE),10), cCodEstCuo,
		--AmortizacionCapital = SUM(nMonCapPro)
		nMonCapPro
INTO #curAmortizaciones
FROM [KPYDPLANPAGCRE]
WHERE cCodCtaCre IN (SELECT cCodCtaCre FROM #curPlanActual)
	AND cCodPlaPag IN (SELECT cCodUltPla FROM #curPlanActual)
	AND cCodEstCuo = 'E'
	--AND dFecPagCuo IS NULL
--GROUP BY cCodCtaCre, dFecVenPag 
ORDER BY cCodCtaCre, YEAR(dFecVenPag), MONTH(dFecVenPag)

DELETE FROM #curAmortizaciones

-- DROP TABLE #curAmortizaciones


/*
	SELECT * FROM #curPlanActual
	SELECT * FROM #curAmortizaciones
	SELECT * FROM #curCartera
*/

CREATE NONCLUSTERED INDEX #curPlanActual_cCodCtaCre_IXN ON #curPlanActual(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curAmortizaciones_cCodCtaCre_IXN ON #curAmortizaciones(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curCartera_CodigoCliente_IXN ON #curCartera(CodigoCliente)

-------------------------------------------------------------------------------------------------------

DECLARE @cCodUltPla CHAR(3), @cCodCtaCre CHAR(18)			  		
			
DECLARE cCursor89 CURSOR FOR	
		
	SELECT cCodCtaCre, cCodUltPla FROM #curPlanActual				

OPEN cCursor89
FETCH cCursor89 INTO @cCodCtaCre, @cCodUltPla
WHILE (@@FETCH_STATUS=0)
BEGIN	

Insert Into #curAmortizaciones
SELECT  Anio = YEAR(dFecVenPag), Mes = MONTH(dFecVenPag), NombreMes = DATENAME(MONTH,dFecVenPag),
		cCodCtaCre, cCodPlaPag, cNumCuoPla, dFecVenPag = LEFT(CAST(dFecVenPag AS DATE),10), cCodEstCuo,
		AmortizacionCapital = SUM(nMonCapPro)
		--nMonCapPro
FROM [KPYDPLANPAGCRE]
WHERE cCodCtaCre = @cCodCtaCre
	AND cCodPlaPag = @cCodUltPla
	AND cCodEstCuo = 'E'
	--AND dFecPagCuo IS NULL
GROUP BY cCodCtaCre, dFecVenPag ,  cCodPlaPag, cNumCuoPla, cCodEstCuo
ORDER BY cCodCtaCre, YEAR(dFecVenPag), MONTH(dFecVenPag)																	

FETCH cCursor89 INTO @cCodCtaCre, @cCodUltPla
END
CLOSE cCursor89
DEALLOCATE cCursor89

-------------------------------------------------------------------------------------------------------

/*

SELECT * FROM #curAmortizaciones
WHERE cCodCtaCre = '107002101008500278'

SELECT COUNT(DISTINCT cCodCtaCre) FROM #curAmortizaciones  -- 133

SELECT COUNT(DISTINCT CodigoCredito) FROM #curCartera -- 133

SELECT * 
FROM [KPYDPLANPAGCRE]
WHERE cCodCtaCre = '107002101008500278' --AND dFecPagCuo IS NULL
ORDER BY cCodPlaPag, cNumCuoPla

*/

/*

SELECT A.* FROM #curCartera A

SELECT cCondicCon, EstadoCredito
FROM #curCartera 
GROUP BY cCondicCon, EstadoCredito

SELECT B.* FROM #curAmortizaciones B


*/


SELECT  A.NroDocumento, A.CodigoCliente, A.NombreCliente, A.CodigoCredito, A.MontoDesembolso, A.Moneda, 
		A.cCodTipMon, 
		A.TipoCambio, A.MontoDesembolsoSoles, A.MontoDesembSolesInteres, A.SaldoCapital, A.SaldoVencido, A.SaldoJudicial, 
		A.SaldoRefinanciado, A.FechaDesembolso, A.EstadoCredito, A.TipoCredito, A.ProductoCredito, A.SubProductoCredito, 
		A.DestinoCredito, A.TEM, A.CuotasAprobadas, A.CodigoAsesor, A.NombreAsesor, A.Oficina, A.Zona,
		AnioProgramado = B.Anio, MesProgramado = B.Mes, NombreMesProgramado = B.NombreMes, 
		NumeroCuotaProgramada = B.cNumCuoPla , FechaVencimientoPago = B.dFecVenPag, 
		MontoCapitalProgramado =  B.nMonCapPro ,		
		MontoCapitalProgramadoSoles =  CASE A.cCodTipMon 
										WHEN '1' THEN B.nMonCapPro
										WHEN '2' THEN B.nMonCapPro * A.TipoCambio
										END
FROM #curCartera A	
	INNER JOIN #curAmortizaciones B
		ON B.cCodCtaCre = A.CodigoCredito
WHERE -- CodigoAsesor = 'JROMER' -- 'KCAROE' -- 
	cCondicCon IN ('01','04')
	AND B.Anio = 2016
	AND B.Mes = 12
	--AND (A.TipoCredito LIKE '%MEDIANA%EMPRESA%'
	--OR A.TipoCredito LIKE '%CORP%' OR A.TipoCredito LIKE '%EMP%SIST%')

ORDER BY A.Anio, A.Mes


/*
	
	DROP TABLE #curCartera
	DROP TABLE #curAmortizaciones
	DROP TABLE #curPlanActual

*/