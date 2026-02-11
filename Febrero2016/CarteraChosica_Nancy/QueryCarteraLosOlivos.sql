
SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
	nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE left(cast(dFecTipCam as date),10) ='2016-02-01' )

SELECT  							
	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
	,NombreMes = DATENAME(MONTH, CRE.DFECDESCRE)	
	,CLI.cCodCliente AS 'CodigoCliente'	
	,CLIM.cCodSbs	
	,CLIM.cNomCliente AS 'NombreCliente'				
	--Datos del credito	
	,CRE.cCodSolCre		
	,CRE.cCodCtaCre AS 'CodigoCredito'
	,NumeroExpediente = E.cCodExpCli 				
	,NumeroSolicitud = CRE.cCodSolCre
	,STC.cDesTipCre AS 'TipoCredito'
	,STC.cDesSubTip AS 'SubTipoCredito'			 
	,STC.cDesProCre AS 'ProductoCrediticio' 			 
	,STC.cDesSubcRE AS 'SubProductoCrediticio' 										
	,case cre.cCodTipMon
		when '1' then 'SOLES'
		when '2' then 'DOLARES'
	end AS 'Moneda'	
	,TipoCambio = @nTipCambio
	,MontoDesembolsoenSoles = 
	case cre.cCodTipMon
		WHEN '1' THEN CRE.nMonCapDes
		WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
	END						
	,nSaldoCapi = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ELSE 1 END
							ELSE 0 END)
	,nSaldoVig = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.cCodRefina = 'N'
							THEN CRE.nMonSalNor * CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ELSE 1 END
							ELSE 0 END)
	,nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
							THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ElSE 1 END
					ELSE 0 END)
	,nSaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
							* CASE WHEN CRE.cCodTipMon = '2'
							THEN @nTipCambio ELSE 1 END
					ELSE 0 END)
	,nSaldoRef = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
									AND CRE.cCodRefina = 'S'
							THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ELSE 1 END
					ELSE 0 END)					
	,TEM = CRE.nTasintCom					
	,PlazoCuotaEnDias = CRE.nNumDiaApr
	,CuotasAprobadas = CRE.nNumCuoApr
	,DiasGracia = CRE.nNumDiaGra
	,PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
	,EstadoCredito =
	CASE CRE.cEstCreCon
		WHEN 'G' THEN 'CANCELADO' 
		ELSE D.cDesConCre
	END
	,DiasdeMora = CRE.nDiaAtrCre 														 
	,LEFT(CAST(CRE.dFecDesCre as date),10) as 'FechaDesembolso'					
	,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')				
	,CRE.cCodUsuAna AS 'CodAsesorActual'
	,SP.cNomPerson AS 'NombreAsesorActual'			
	,Oficina = O.cDesOficin										
	,Zona = ZON.cDesZona
INTO #curList 	
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	LEFT JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna	
		--condicion credito 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 		
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre
	LEFT JOIN [HYO00402].CMACHYOCLI_MANIANA.DBO.CLIDExpediente E
		ON E.cCodClient = CLI.cCodCliente								
WHERE CRE.cEstCreCon in ('F','H')	
	AND E.CTIPEXPCLI = 'K' AND E.lconEstado = 1 	
	--AND  CRE.cCodOficin = '037' 				
	AND  CRE.cCodOficin = '039' 	
	--AND CLIM.cCodSbs = '0014239308'			
	--AND CRE.cCodCtaCre = '107002101006894694'
ORDER BY left(cast(CRE.dFecDesCre as date),10) ASC

/*
	DROP TABLE #curList

	SELECT * FROM [GENTOficinas]  WHERE cDesOficin LIKE '%OLIVOS%'

*/

SELECT  DISTINCT A.CCODSBS, A.NCANENT, A.CCLAFIN
		/*
		A.CCODSBS, A.CAPEPAT, A.CAPEMAT, A.CAPECAS,A.CPRINOM,A.CSEGNOM,A.CNUDOCI, A.NCANENT,
		A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4, A.CCLAFIN,
		B.CCODEMP, B.CTIPCRE, B.CCTACON, B.NSALDOS, B.CCALEMP, C.cCodIFI, C.cNomIFI
		*/
INTO #curListCalSBS 
FROM [HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae A	
	INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.urirccsal B	
		ON A.CCODSBS = B.CCODSBS
	INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.URIRCCMIFI C	
		ON C.cCodIFI = B.cCodEmp and C.lConEstado = 1	
WHERE LEFT(B.Cctacon, 4) IN ('1411','1413', '1414','1415','1416','1421','1423','1424','1425','1426')					
	AND A.CCODSBS IN (SELECT DISTINCT (cCodSbs) FROM #curList )	
	AND A.NCANENT >= 5
	AND cCodIFI = '00107'
	--AND A.CCODSBS = '0030071549'
ORDER BY A.CCODSBS

/*
	
	DROP TABLE #curList
	DROP TABLE #curListCalSBS

	SELECT TOP 2 * FROM #curList
	SELECT TOP 2 * FROM #curListCalSBS
	SELECT * FROM #curListCalSBS WHERE cCodSbs = '0032470467'

*/


SELECT	A.*, CantidadEntidades = B.NCANENT, 
		CalificacionSBS =
		CASE B.CCLAFIN 
			WHEN '0' THEN 'NORMAL'
			WHEN '1' THEN 'CPP'
			WHEN '2' THEN 'DEFICIENTE'
			WHEN '3' THEN 'DUDOSO'
			WHEN '4' THEN 'PERDIDA'
			ELSE 'NO REGISTRA'
		END
FROM #curList A
	INNER JOIN #curListCalSBS B
		ON B.CCODSBS = A.cCodSbs
-- WHERE A.cCodSbs = '0032470467'


