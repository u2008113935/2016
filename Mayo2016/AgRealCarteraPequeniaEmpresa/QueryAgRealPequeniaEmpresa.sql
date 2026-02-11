/*
	
	Por medio del presente solicito el detalle de la cartera que conforma la mora de pequeña empresa apellidos y 
	nombres de los clientes, dirección, código CIIU, actividad principal, importe otorgado, saldo capital, 
	importe vencido, importe judicial, importe de cartera atrasada. Con la finalidad de identificar quienes 
	están conformando la cartera mencionada

*/

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-05-01')								
					

SELECT	Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, 
		NombreCliente = CLIM.cNomCliente, Direccion = CLIM.cDirCliente, 
		SectorEconomico = ISNULL(SE.cDesSecEco,'NO REGISTRA'),					
		--CodigoCIIUSolicitante = S.cCodCIIUSol, CI1.ccodciiu, 
		ActividadEconomica =  ISNULL(CI1.cdesactivi,''),	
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
		,TipoMoneda			=
		CASE CRE.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
		END 	
		,EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END					
		,TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre,		
		CodigoAsesor =	CRE.cCodUsuAna , NombreAsesor =	SP.cNomPerson , Oficina = O.cDesOficin	,Zona = ZON.cAbrZona

FROM [KPYMCRECONVEN] CRE 		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	LEFT JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.CLIMPERNAT P				
		ON P.cCodCliente = CLIM.CCODCLIENTE 	
	INNER JOIN [KPYTSUBTIPCRE] STC 
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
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
	
	LEFT JOIN KPYMSolicitud S
		ON S.cCodLinCre = CLI.cCodLinCre
	LEFT JOIN GENTCodCiiu CI1
		ON CI1.ccodciiu	= S.cCodCIIUSol 				
	LEFT JOIN Gentsececon SE
		ON SE.cCodSecEco = CLIM.cCodSecEco					

WHERE CRE.cEstCreCon IN ('F','H')	
	AND CRE.cCodTipCre = '13' AND CRE.cCodOficin = '002'
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre

-- 811