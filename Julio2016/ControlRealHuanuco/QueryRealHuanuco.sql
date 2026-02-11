
/*

SELECT * FROM RealHuanuco	-- (409 row(s) affected)

SELECT * FROM RealHuanuco WHERE DNI IS NULL	-- (51 row(s) affected)
SELECT * FROM RealHuanuco WHERE DNI IS NOT NULL	-- (358 row(s) affected)

*/

-- DROP TABLE AgRealHuanuco



SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01')								
					

SELECT	TOP 10
		R.CodigoAsesor, R.Fecha, R.Mes, R.Anio, R.NombreCliente, R.DNI,
		Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), CodSBS = CLIM.cCodSbs,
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
		,TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre
		,TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr	
		,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')		
		,CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson 	
		,Oficina = O.cDesOficin	,Zona = ZON.cAbrZona --, CodigoSolicitud = AA.cCodSolCre																															

FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			 
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre			

	INNER JOIN RealHuanuco R
		ON R.DNI COLLATE SQL_Latin1_General_CP1_CI_AS = CLIM.cNroDocIde

WHERE CRE.cEstCreCon IN ('F','H')	
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2016-04-01'
	AND R.DNI IS NOT NULL
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre