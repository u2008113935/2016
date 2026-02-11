
/*
	Relacion de cliente de creditos hipotecarios, discriminados por calificación crediticia: Normal, CPP, Deficiente y Perdida, 
	al cierre del des de Mayo 2016.

*/

SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) = '2016-06'	
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 
)

SELECT  		
	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), Dia = DAY(CRE.DFECDESCRE),
	NombreMes =DATENAME(MONTH, CRE.DFECDESCRE),	
	CodigoCliente = CLI.cCodCliente, CLIM.cCodSbs, CLIM.cNomCliente,
	CodigoCredito = CRE.cCodCtaCre, 
	MontoOtorgado = CRE.nMonCapDes,							 	
	CRE.cCodTipMon,						 	 
	Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
			 END, 		
	MontoOtorgadoSoles = 				
			CASE cre.cCodTipMon
				WHEN '1' THEN CRE.nMonCapDes  
				WHEN '2' THEN CRE.nMonCapDes * @nTipCamb
			 END, 			 	
	SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCamb ELSE 1 END
									ELSE 0 END),				
	SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCamb ElSE 1 END
										ELSE 0 END),
	SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCamb ELSE 1 END
									ELSE 0 END),
	SaldoRefinanciado = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
										AND CRE.cCodRefina = 'S'
									THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCamb ELSE 1 END
									ELSE 0 END),					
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
	AND CRE.cCodTipCre = '04'
	--AND CLI.cCodCliente = '107012504683'			
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), DAY(CRE.DFECDESCRE)

-- (3,134 row(s) affected)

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

-- (3,110 row(s) affected)

CREATE NONCLUSTERED INDEX #curListSbs_CCODSBS_IXN ON #curListSbs (CCODSBS)

SELECT DISTINCT CCODSBS, NCANENT, CCLAFIN, NPORCAL0, NPORCAL1, NPORCAL2, NPORCAL3, NPORCAL4
INTO #curListSbs01
FROM #curListSbs 
--WHERE CCODSBS = '0057921609'
-- (3,081 row(s) affected)

CREATE NONCLUSTERED INDEX #curListSbs01_CCODSBS_IXN ON #curListSbs01 (CCODSBS)

/*
	SELECT CCODSBS, COUNT(CCODSBS)
	FROM #curListSbs01
	GROUP BY CCODSBS
	HAVING COUNT(CCODSBS) > 1
*/

-- SELECT A.* FROM #curTab01 A


SELECT  A.Anio, A.Mes, A.Dia, A.NombreMes, A.CodigoCliente, A.cCodSbs, A.cNomCliente, A.CodigoCredito, A.MontoOtorgado,
		Moneda, A.MontoOtorgadoSoles, A.SaldoCapital, A.SaldoVencido, A.SaldoJudicial, A.SaldoRefinanciado,
		A.FechaDesembolso, A.EstadoCredito, A.TipoCredito, A.SubTipoCredito, A.ProductoCrediticio,
		A.SubProductoCrediticio, A.CodigoAsesor, A.NombreAsesor, A.cCodOficin, A.Oficina, A.Zona, 
		CantidadEntidades = ISNULL(B.NCANENT,0), 
		Calificacion = CASE B.CCLAFIN 
						WHEN 0 THEN 'NORMAL'
						WHEN 1 THEN 'CPP'
						WHEN 2 THEN 'DEFICIENTE'
						WHEN 3 THEN 'DUDOSO'
						WHEN 4 THEN 'PERDIDA'
						ELSE 'NO REGISTRA'
						END,	
		NORMAL = ISNULL(B.NPORCAL0,0), CPP = ISNULL(B.NPORCAL1,0), DEFICIENTE = ISNULL(B.NPORCAL2,0), DUDOSO = ISNULL(B.NPORCAL3,0),
		PERDIDA = ISNULL(B.NPORCAL4,0)
INTO #curTab02  -- DROP TABLE #curTab02
FROM #curTab01 A
	LEFT JOIN #curListSbs01 B
		ON B.CCODSBS = A.cCodSbs
ORDER BY 1,2,3

-- (3,134 row(s) affected)

CREATE NONCLUSTERED INDEX #curTab02_CodigoCredito_IXN ON #curTab02 (CodigoCredito)

/*
	SELECT * FROM #curTab02
	ORDER BY 1,2,3
*/

DROP TABLE #curTab01
DROP TABLE #curTab02
DROP TABLE #curListSbs
DROP TABLE #curListSbs01
