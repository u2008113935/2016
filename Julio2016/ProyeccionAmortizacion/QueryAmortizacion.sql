
SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01')								
					

SELECT	Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 		
		CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes
		,Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END 
		,TipoCambio = @nTipCambio
		,CRE.cCodTipMon
		,MontoDesembolsoSoles =	CASE CRE.cCodTipMon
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
		,Oficina = O.cDesOficin	,Zona = ZON.cAbrZona
INTO #curCartera	-- DROP TABLE #curCartera
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	LEFT JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.CLIMPERNAT P				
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
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre


/*

	SELECT * FROM #curCartera

	DROP TABLE #curCartera

	SELECT *
	FROM GENMCreCli 
	WHERE cCodCtaCre = '107002101008500278' 

*/


SELECT cCodCtaCre, cCodUltPla 
INTO #curPlanActual  -- DROP TABLE #curPlanActual
FROM GENMCreCli 
WHERE cCodCtaCre IN (SELECT CodigoCredito FROM #curCartera) 

CREATE NONCLUSTERED INDEX #curPlanActual_cCodCtaCre_IXN ON #curPlanActual(cCodCtaCre)	

/*

	SELECT * 
	FROM [KPYDPLANPAGCRE]
	WHERE cCodCtaCre = '107001101019709749' --AND dFecPagCuo IS NULL
	ORDER BY cCodPlaPag, cNumCuoPla

*/

-------------------------------------------------------------------------------------------------------------------------		
					

SELECT  TOP 1 Anio = YEAR( A.dFecVenPag), Mes = MONTH( A.dFecVenPag), NombreMes = DATENAME(MONTH, A.dFecVenPag),
		A.cCodCtaCre, A.cCodPlaPag, A.cNumCuoPla, dFecVenPag = LEFT(CAST(A.dFecVenPag AS DATE),10), A.cCodEstCuo,
		-- AmortizacionCapital = SUM(nMonCapPro)
		-- C.cCodTipMon,	
		nMonCapPro = 
			CASE C.cCodTipMon	
				WHEN 1 THEN A.nMonCapPro 
				WHEN 2 THEN A.nMonCapPro * C.TipoCambio
			END
		-- C.EstadoCredito
INTO #curAmortizaciones		-- DROP TABLE #curAmortizaciones
FROM [KPYDPLANPAGCRE] A
	INNER JOIN #curPlanActual B	
		ON B.cCodCtaCre = A.cCodCtaCre AND B.cCodUltPla = A.cCodPlaPag
	INNER JOIN #curCartera C	
		ON C.CodigoCredito = A.cCodCtaCre
WHERE A.cCodEstCuo = 'E'
	--AND dFecPagCuo IS NULL
--GROUP BY cCodCtaCre, dFecVenPag 
ORDER BY A.cCodCtaCre, YEAR(A.dFecVenPag), MONTH(A.dFecVenPag)

DELETE FROM #curAmortizaciones

-- DROP TABLE #curAmortizaciones

-------------------------------------------------------------------------------------------------------

DECLARE @cCodUltPla CHAR(3), @cCodCtaCre CHAR(18)			  		
			
DECLARE cCursor49 CURSOR FOR	
		
	SELECT cCodCtaCre, cCodUltPla FROM #curPlanActual				

OPEN cCursor49
FETCH cCursor49 INTO @cCodCtaCre, @cCodUltPla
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

FETCH cCursor49 INTO @cCodCtaCre, @cCodUltPla
END
CLOSE cCursor49
DEALLOCATE cCursor49

-------------------------------------------------------------------------------------------------------

SELECT *
FROM [KPYDPLANPAGCRE]
WHERE cCodCtaCre = '107003101006939893'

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


SELECT A.* FROM #curCartera A

SELECT cCondicCon, EstadoCredito
FROM #curCartera 
GROUP BY cCondicCon, EstadoCredito


SELECT B.* FROM #curAmortizaciones B


CREATE NONCLUSTERED INDEX #curAmortizaciones_cCodCtaCre_IXN ON #curAmortizaciones(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curCartera_CodigoCredito_IXN ON #curCartera(CodigoCredito)


SELECT  A.NroDocumento, A.CodigoCliente, A.NombreCliente, A.CodigoCredito, A.MontoDesembolso, A.Moneda, A.TipoCambio, 
		A.MontoDesembolsoSoles, A.MontoDesembSolesInteres, A.SaldoCapital, A.SaldoVencido, A.SaldoJudicial, A.SaldoRefinanciado,
		A.FechaDesembolso, A.EstadoCredito, A.TipoCredito, A.ProductoCredito, A.SubProductoCredito, A.DestinoCredito,
		A.TEM, A.CuotasAprobadas, A.CodigoAsesor, A.NombreAsesor, A.Oficina, A.Zona,
		AnioProgramado = B.Anio, MesProgramado = B.Mes, NombreMesProgramado = B.NombreMes, 
		NumeroCuotaProgramada = B.cNumCuoPla , FechaVencimientoPago = B.dFecVenPag, MontoCapitalProgramado =  B.nMonCapPro		
INTO #Final
FROM #curCartera A	
	INNER JOIN #curAmortizaciones B
		ON B.cCodCtaCre = A.CodigoCredito
WHERE -- CodigoAsesor = 'JROMER' -- 'KCAROE' -- 
		A.cCondicCon IN ('01','04')
ORDER BY A.Anio, A.Mes


-- (2,914,095 row(s) affected)

CREATE NONCLUSTERED INDEX #Final_CodigoCredito_IXN ON #Final(CodigoCredito)


SELECT *
FROM #Final


SELECT  AnioProgramado,MesProgramado,	NombreMesProgramado,
		TipoCredito, MontoCapitalProgramado =  SUM(MontoCapitalProgramado)
FROM #Final
GROUP BY TipoCredito, AnioProgramado, MesProgramado,	NombreMesProgramado
HAVING MesProgramado = 7 AND AnioProgramado = 2016
ORDER BY TipoCredito


/*
	
	DROP TABLE #curCartera
	DROP TABLE #curAmortizaciones
	DROP TABLE #curPlanActual
	DROP TABLE #Final

*/