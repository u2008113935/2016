
/*
	SELECT *
	FROM [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES]
	WHERE cNroDocIde = '43111949'

	DROP TABLE #curClientes
*/



SELECT  cCodCliente , cNomCliente , cNroDocIde , cCodSbs , dFecIniCmac = LEFT(CAST(dFecIniCmac AS DATE),10) , 
		nMonNivIng = ISNULL( nMonNivIng,0)
INTO #curClientes
FROM [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES]  
WHERE cNroDocIde IN 
(



)


SELECT *
FROM #curClientes

-- (1,833 row(s) affected)


SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
				nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE left(cast(dFecTipCam as date),10) ='2016-08-01'				
				)

SELECT 	Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
				,NombreMes =DATENAME(month, CRE.DFECDESCRE)											
				--Datos del credito	
				,CRE.cCodCtaCre
				,CLI.cCodCliente AS 'CodigoCliente'		
				,CRE.cCodSolCre		
				,CRE.cCodTipCre , CRE.cCodProduc , CRE.cCodSubPro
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
				,nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END)
				,nSaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)	
				,Interes =  CASE cre.cCodTipMon
								WHEN '1' THEN CRE.nMonIntPro
								WHEN '2' THEN CRE.nMonIntPro * @nTipCambio
							END 				
				,TEM = CRE.nTasintCom					
				,PlazoCuotaEnDias = CRE.nNumDiaApr
				,CuotasAprobadas = CRE.nNumCuoApr
				,DiasGracia = CRE.nNumDiaGra
				,PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)					
				,CRE.cEstCreCon				
				,DiasdeMora = CRE.nDiaAtrCre 														 
				,LEFT(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso'										
				,CRE.cCodUsuAna AS 'CodAsesorActual'
				,CRE.cCodDesCre , CRE.cCodOficin

				,B.cCodCliente , B.cNomCliente , B.cNroDocIde , B.cCodSbs , B.dFecIniCmac , B.nMonNivIng

			
INTO #curTab01		-- DROP TABLE #curTab01						

FROM [KPYMCRECONVEN] CRE (NOLOCK)
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre											
	INNER JOIN #curClientes B
		ON B.cCodCliente = CLI.cCodCliente
WHERE CRE.cEstCreCon IN ('F','H') 			
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)


SELECT *
FROM #curTab01
ORDER BY Anio , Mes

-- (758 row(s) affected)

-- 04 detalles

SELECT 	CRE.Anio , CRE.Mes 
		,CRE.NombreMes 	,CRE.CodigoCliente 	,CLIM.cNomCliente AS 'NombreCliente'				
				--Datos del credito	
		,CRE.cNroDocIde , CRE.cCodSbs , CRE.dFecIniCmac , CRE.nMonNivIng
		,CRE.cCodCtaCre AS 'CodigoCredito'	,STC.cDesTipCre AS 'TipoCredito'
		,STC.cDesSubTip AS 'SubTipoCredito'	,STC.cDesProCre AS 'ProductoCrediticio' 			 
		,STC.cDesSubcRE AS 'SubProductoCrediticio' ,CRE.Moneda ,CRE.TipoCambio 	,CRE.MontoDesembolsoenSoles 						
		,CRE.nSaldoCapi  ,CRE.nSaldoVen  ,CRE.nSaldoJud  , CRE.Interes , CRE.TEM   ,CRE.PlazoCuotaEnDias ,CRE.CuotasAprobadas
		,CRE.DiasGracia  ,CRE.PlazoTotalEnDias   
		,EstadoCredito =
				 Case CRE.cEstCreCon
				 when 'G' then 'CANCELADO' 
				 ELSE D.cDesConCre
				 END
		,CRE.DiasdeMora   ,CRE.FechaDesembolso	,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')				
		,CRE.CodAsesorActual ,SP.cNomPerson AS 'NombreAsesorActual' ,Oficina = O.cDesOficin	 ,Zona = ZON.cDesZona
--INTO #curTab03		-- DROP TABLE #curTab03
FROM #curTab01 CRE (NOLOCK)					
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
		ON SP.cCodPerson = CRE.CodAsesorActual	
	--condicion credito 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 		
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre											

ORDER BY CRE.Anio , CRE.Mes 


/*
	
	DROP TABLE #curClientes
	DROP TABLE #curTab01


*/