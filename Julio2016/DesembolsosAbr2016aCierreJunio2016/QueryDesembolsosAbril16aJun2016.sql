

-- SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01')		


SELECT  B.cCodCtaCre, CodigoCliente = B.cCodCliente, 
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri),  NombreCliente = CLIM.cNomCliente 				
		,MontoDesembolso = C.nMonCapDes
		,Moneda = CASE C.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END 
		,TipoCambio = @nTipCambio
		,MontoDesembolsoSoles =	CASE C.cCodTipMon
									WHEN '1' THEN C.nMonCapDes
									WHEN '2' THEN @nTipCambio * C.nMonCapDes
									END		
		,FechaDesembolso	=	LEFT(CAST(C.dFecDesCre AS DATE),10) 
		--,A.dFecKardex 
		,SaldoCapital = (CASE WHEN C.cEstCreCon IN ('F', 'H')
						THEN (C.nMonCapDes - C.nMonCapPag) 
							* CASE WHEN C.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)				
		,SaldoVencido = (CASE WHEN C.cEstCreCon = 'F' AND C.nMonSalVen > 0
									THEN C.nMonSalVen * CASE WHEN C.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END)
		,SaldoJudicial = (CASE WHEN C.cEstCreCon = 'H' THEN C.nMonSalVen 
										* CASE WHEN C.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)
		,SaldoRefinanciado = (CASE WHEN C.cEstCreCon = 'F' AND C.nMonSalNor > 0 
										AND C.cCodRefina = 'S'
									THEN C.nMonSalNor	* CASE WHEN C.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)	
		,TEM = C.nTasintCom, CuotasAprobadas	= C.nNumCuoApr
		,DiasAtraso = CASE WHEN C.NDIAATRCRE < 0 THEN 0
						   ELSE C.NDIAATRCRE END				
		--,C.cEstCreCon
		,EstadoCredito			=
		 CASE C.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END
		,TipoCredito = T.cDesTipCre, ProductoCredito = T.cDesProCre, SubProductoCredito = T.cDesSubCre		    			
		,CodigoAsesor = C.cCodUsuAna, NombreAsesor =	SP.cNomPerson 	
		,Oficina = O.cDesOficin	,Zona = ZON.cAbrZona 
--INTO #curCreDsemb
FROM GENMKardex A
       INNER JOIN GENMCreCli B
             ON A.cCodCuenta = B.cCodCtaCre
       INNER JOIN KPYMCRECONVEN C
             ON A.cCodCuenta = C.cCodCtaCre
	   INNER JOIN KPYTEstCreCon EC 
			ON EC.cEstCreCon = C.cEstCreCon
	   INNER JOIN [GENTOficinas] O 
			ON O.cCodOficin = C.cCodOficin and O.lConEstado = '1'			
	   INNER JOIN [Gentofizonas] GOZ
			ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	   INNER JOIN [GentZonas] ZON
			ON ZON.nCodZona = GOZ.nCodZona	
	   INNER JOIN [sipmpersonal] SP 
			ON SP.cCodPerson = C.cCodUsuAna			 
	   LEFT JOIN [KPYTConCredit] D
			ON D.cCondicCon = b.cCondicCon	
	   INNER JOIN [KPYTSUBTIPCRE] T
			ON C.cCodTipCre = T.cCodTipCre AND C.cCodProduc = T.cCodProduc 
			AND C.cCodSubPro = T.cCodSubPro AND T.lEstado = '1'
		INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
			ON CLIM.cCodCliente = B.cCodCliente

WHERE cCodTipKar = 'KPY'
       AND cCodTipOpe = '1001'
       AND cCodEstTrx = 'N'
       AND dFecKardex >= '20160401'
       AND C.cEstCreCon <> 'G'

ORDER BY YEAR(C.DFECDESCRE), MONTH(C.DFECDESCRE), C.cCodCtaCre

--================================


	--CRE.cCodCtaCre = '107034101002885124'	
	CRE.cCodOficin = '078'
	AND CRE.cEstCreCon IN ('F','H')
	

SELECT   
	--*
	cCODCUENTA , cCodTipOpe, cHorKardex , dFecHorSis, dFecKardex, cCodTipPro, cCodTipKar, cCodTipMon, nMonTotKar 
INTO #curTab00				-- DROP TABLE #curTab00
FROM GENMKardex
WHERE cCodTipOpe = '1001'
	AND dFecKardex >= '2017-04-01'
	AND dFecKardex <= '2017-04-30'
ORDER BY cCODCUENTA

SELECT 
FROM #curTab00

SELECT * 
FROM GENTTipOperac
WHERE lConEstado = 1 
	AND cCodTipKar = 'KPY'
