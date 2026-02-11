
/*

SELECT * FROM TabCorResCrossSelling

*/

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCamFij
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01')								
					

SELECT	--TOP 20
		Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
		T.ProductoAhorro, T.SubProductoAhorro, T.Cuenta, OficinaAhorro = T.Oficina, ZonaAhorro = T.Zona, T.CodigoCliente, 
		T.NroDocumento, T.NombreCliente, T.DireccionCliente, T.Departamento, T.Provincia, T.Distrito, ZonaCliente = T.NombreZona,

		/*
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 		
		DireccionCliente = C.cDirCliente, Departamento  = DEP.cNomDepart, Provincia = PRO.cNomProvin, Distrito = dis.cNomDistri, 
		*/
		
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
		,EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END					
		,TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre
		,TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr
		,DiasAtraso = CASE WHEN CRE.NDIAATRCRE < 0 THEN 0
						   ELSE CRE.NDIAATRCRE END				    	
		,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')		
		,CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson 	
		,Oficina = O.cDesOficin	,Zona = ZON.cAbrZona	
	
INTO #curTab01
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[KPYMCRECONVEN] CRE 		
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			 
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre			

	INNER JOIN TabCorResCrossSelling T
		ON T.CodigoCliente COLLATE SQL_Latin1_General_CP1_CI_AS = CLI.cCodCliente
				
WHERE CRE.cEstCreCon IN ('F','H')	
	-- AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2016-07-01'			
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre
	


SELECT *
FROM #curTab01
ORDER BY FechaDesembolso ASC

