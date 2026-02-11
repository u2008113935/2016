

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-09-01')								
					

SELECT	Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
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
		,TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre ,
		Destino = ISNULL(D2.cDescriDes,'NO REGISTRA') , DetalleDestino = DD.cDesTipDes , MontoTipoDestino = DET.nMonTipDes 
		-- , DET.* , D2.* ,DD.*
		/*
		,MontoProductoEcologico = X.nMonSolSubTipDes			
		,DetalleSubDestino = Y.cDesCorSubTipDes		
		*/
		,TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr	
		,CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson 	
		,Oficina = O.cDesOficin	,Zona = ZON.cAbrZona, CodigoSolicitud = AA.cCodSolCre																															
-- INTO #curListWatCred	-- DROP TABLE #curListWatCred
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	LEFT JOIN CMACHYOCLI.dbo.CLIMPERNAT P				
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
	INNER JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre														
	INNER JOIN KPYMSolicitud AA
		ON AA.cCodSolCre		=	CRE.cCodSolCre
	INNER JOIN KPYDTipDesCre DET 						   
		ON DET.ccodsolcre = AA.ccodsolcre				             				
	INNER JOIN KPYTTipDesCre DD				   
		ON DD.cCodTipDes	=   DET.cCodTipDes		
			AND DD.cCodDesCre = CRE.cCodDesCre
			AND DD.lEstTipDes = 1	
	/*
	--INNER JOIN KPYDSubTipDes X			   
	LEFT JOIN KPYDSubTipDes X			   
			ON X.cCodSolCre = CRE.cCodSolCre AND X.lConEstado = 1
	LEFT JOIN KPYTSolSubTipDes Y			  
		ON Y.cCodSubTipDes = X.cCodSubTipDes AND Y.cCodSolSubTipCre = X.cCodSolSubTipCre AND Y.lConEstado = 1
	*/

WHERE CRE.cEstCreCon IN ('F','H')	
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10)  >= '2016-01-01' 
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10)  <= '2016-08-31'  
	--AND CRE.cCodCtaCre = '107002101011195323'
	AND DD.cDesTipDes LIKE '%COMPRA%DEUDA%'
	-- AND CLI.cCodCliente = '107014877129' -- '107013054578'
	-- AND CLIM.cNomCliente LIKE 'ANCO%ALDERET%EDWIN%'
	-- AND AA.cCodSolCre = '0020114614'
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre


/*

SELECT *
FROM KPYTTipDesCre DD
WHERE cDesTipDes LIKE '%COMPRA%'

SELECT * FROM KPYTDesCreCon D2 	WHERE D2.lConEstado = 1
	
SELECT * FROM KPYDTipDesCre DET 
WHERE cCodSolcre = '0020114614'

*/