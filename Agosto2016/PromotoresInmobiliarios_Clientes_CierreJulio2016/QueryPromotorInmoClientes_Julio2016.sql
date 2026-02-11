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
				,CLI.cCodCliente AS 'CodigoCliente'		
				,CLIM.cNomCliente AS 'NombreCliente'				
				--Datos del credito	
				,CRE.cCodSolCre		
				,CRE.cCodCtaCre AS 'CodigoCredito'				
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
				,nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END)
				,nSaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)					
				,TEM = CRE.nTasintCom					
				,PlazoCuotaEnDias = CRE.nNumDiaApr
				,CuotasAprobadas = CRE.nNumCuoApr
				,DiasGracia = CRE.nNumDiaGra
				,PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
				,EstadoCredito =
				 Case CRE.cEstCreCon
				 when 'G' then 'CANCELADO' 
				 ELSE D.cDesConCre
				 END
				,DiasdeMora = CRE.nDiaAtrCre 														 
				,LEFT(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso'				
				--,CRE.cEstCreCon
				--,EC.cDescriEst AS 'EstadoCredito'	
				,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')				
				,CRE.cCodUsuAna AS 'CodAsesorActual'
				,SP.cNomPerson AS 'NombreAsesorActual'			
				,Oficina = O.cDesOficin										
				,Zona = ZON.cDesZona
INTO #curTab01		-- DROP TABLE #curTab01						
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
													
WHERE CRE.cEstCreCon IN ('F','H') AND (STC.cDesSubCre LIKE '%PROMOTOR%')
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)
				

/*
	SELECT * FROM #curTab01
	-- 39
	
	SELECT TOP 5 * 
	FROM GENMCRECLI

*/


-- 02 CUOTAS PAGADAS

SELECT  Anio = YEAR(B.dFecVenPag), Mes = MONTH (B.dFecVenPag), NombreMes = DATENAME(MONTH, B.dFecVenPag),
		A.cCodCtaCre, CodigoCliente = A.cCodCliente, NombreCliente = CLIM.cNomCliente, 
		cCodPlaPag, cNumCuoPla,  
		nDiaAtrCuo = CASE WHEN C.cEstCreCon = 'F' THEN  B.nDiaAtrCuo   
						  ELSE D.nDiaAtrIni + D.nNumDiaAtr   
					 END,  
		CapitalPagado = B.nMonCapPag, 
		InteresPagado = B.nMonIntPag, 
		MoraPagada = B.nMonMorPag, 
		GastoPagado = B.nMonGasPag,

		Cuotas = (B.nMonCapPag + B.nMonIntPag + B.nMonMorPag + B.nMonGasPag) ,
			
		cCodEstCuo,  dFecVenPag,  dFecPagCuo,  cEstCreCon,  
		DIA =	CASE WHEN C.cCodJudici = 'S' THEN 
												CASE WHEN B.cNumCuoPla = '001' THEN ISNULL(D.nDiaAtrIni,0) + ISNULL(D.nNumDiaAtr,0)
												ELSE B.nDiaVenCuo 
												END 
				ELSE B.nDiaVenCuo  
				END,
		T.CodigoCredito 
	
--INTO #curTab02	-- DROP TABLE #curTab02
FROM GENMCRECLI  A  
	INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
		AND A.CCODULTPLA = B.CCODPLAPAG   
	--/*
	INNER JOIN KPYMCRECONVEN C  
		ON A.CCODCTACRE = C.CCODCTACRE    
	--*/
	LEFT JOIN KJUMCREJUDICI D  
		ON C.CCODCTACRE = D.CCODCTACRE    	

	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.cCodCliente

	INNER JOIN #curTab01 T
		ON T.CodigoCredito = A.CCODCTACRE

WHERE 
	A.CCODCTACRE = '107002101006566501' AND	
	B.cCodEstPla <> 'X'
	AND B.cCodEstCuo = 'P'
	AND B.cCodClaCuo = 'NO'
	AND C.cEstCreCon IN ('F','H')
	/*
	AND LEFT(CAST(B.dFecVenPag AS DATE),7) >= '2016-01'
	AND LEFT(CAST(B.dFecVenPag AS DATE),7) <= '2016-06'
	AND LEFT(CAST(C.dFecDesCre AS DATE),10) >= '2016-01-01'
	*/
ORDER BY A.cCodCtaCre, B.cCodPlaPag , B.cNumCuoPla

/*
	SELECT *
	FROM KPYDPLANPAGCRE
	WHERE CCODCTACRE = '107002101006566501'
	
*/

SELECT * 
FROM #curTab02
WHERE cCodCtaCre = '107002101007931106'


SELECT  cCodCtaCre, CuotasPagadas = COUNT(cNumCuoPla) , PromedioCuotaPagada =  AVG (Cuotas)
INTO #curTab03	-- DROP TABLE #curTab03
FROM #curTab02
--WHERE cCodCtaCre = '107002101007931106'
GROUP BY cCodCtaCre


SELECT  A.* ,
		B.CuotasPagadas , B.PromedioCuotaPagada
FROM #curTab01 A
	LEFT JOIN #curTab03 B
		ON B.cCodCtaCre = A.CodigoCredito




-- 03 CUOTAS PENDIENTES




/*

--02 DETALLE DE LOS PROMOTORES INMOBILIARIOS


SELECT  A.CCODCLIENT, E.CDESTIPCRE, C.CCODCTACRE, D.CNOMCLIENTE, C.NMONCAPDES, SALCAP = (C.NMONCAPDES-C.NMONCAPPAG), 
		NMONTOCUO = MAX(CASE WHEN CCODESTCUO != 'P' THEN (F.NMONCAPPRO+F.NMONINTPRO+F.NMONMORPRO+F.NMONGASPRO)-
														(F.NMONCAPPAG+F.NMONINTPAG+F.NMONMORPAG+F.NMONGASPAG) ELSE 0 END),
		NNUMCUOAPR, 
		NUMCUOPAG = SUM(CASE WHEN CCODESTCUO = 'P' THEN 1 ELSE 0 END), 
		MONEDA =  CASE WHEN C.CCODTIPMON = '1' 
						THEN 'SOLES' 
						ELSE 'DOLARES' 
				  END,
		C.NDIAATRCRE,
		NMONSALCAP = (C.NMONCAPDES - C.NMONCAPPAG),
		cDesCatCalExt = ISNULL(H.cDesCatCalExt,'SIN CALIFICACIÓN DE RIESGO EXTERNA'),
		dFecDesCre	=	CONVERT(DATE,C.dFecDesCre)
--INTO #curCreGarInt
FROM KPYTCREMULCLI A
		INNER JOIN GENMCRECLI B
			ON A.CCODLINCRE = B.CCODLINCRE
		INNER JOIN KPYMCRECONVEN C
			ON B.CCODCTACRE = C.CCODCTACRE
		INNER JOIN CMACHYOCLI.DBO.CLIMCLIENTES D
			ON B.CCODCLIENTE = D.CCODCLIENTE
		INNER JOIN KPYTSUBTIPCRE E
			ON C.CCODTIPCRE = E.CCODTIPCRE
				AND C.CCODPRODUC = E.CCODPRODUC
				AND C.CCODSUBPRO = E.CCODSUBPRO
				AND E.lEstado=1
		INNER JOIN KPYDPLANPAGCRE F
			ON B.CCODCTACRE = F.CCODCTACRE
			AND B.CCODULTPLA = F.CCODPLAPAG
		LEFT JOIN KPYDCreCatCalExt G
			ON C.cCodCtaCre = G.CCODCTACRE 
			AND lEstCatCalExt = 1
		LEFT JOIN KPYTCatCalExt H
			ON G.cCodCatCalExt = H.cCodCatCalExt
--WHERE A.CCODCLIENT = @x_cCodCliente
WHERE A.CCODCLIENT IN (SELECT CodigoCliente FROM #curTab01)
		AND A.CCODRELCTA = 'G'
		AND A.CCODESTREL = 'A'
		AND C.CESTCRECON IN('F', 'H', 'I')
GROUP  BY A.CCODCLIENT, E.CDESTIPCRE, C.CCODCTACRE, D.CNOMCLIENTE, C.NMONCAPDES, (C.NMONCAPDES-C.NMONCAPPAG), 
		  NNUMCUOAPR, CASE WHEN C.CCODTIPMON = '1' 
						THEN 'SOLES' 
						ELSE 'DOLARES' 
			          END,
			C.NDIAATRCRE,H.cDesCatCalExt,
			CONVERT(DATE,C.dFecDesCre)
ORDER BY A.CCODCLIENT

--03 

/*
	SELECT * FROM FROM #curTab01 A	
	SELECT * FROM #curCreGarInt
*/

SELECT  CodigoPromotor = A.CodigoCliente, NombrePromotor = A.NombreCliente, TipoCredito = B.CDESTIPCRE, CodigoCredito = B.CCODCTACRE, 
		NombreCliente = B.CNOMCLIENTE, MontoOtorgado= B.NMONCAPDES, --Saldo = B.SALCAP, 
		FechaDesembolso = B.dFecDesCre, SaldoCapital = B.NMONSALCAP, Cuota = B.NMONTOCUO, Plazo = B.NNUMCUOAPR, CuotasPagadas = B.NUMCUOPAG, 
		Moneda = B.MONEDA, DiasAtraso = B.NDIAATRCRE, CategoriaCalificacion = B.cDesCatCalExt
FROM #curTab01 A
	INNER JOIN #curCreGarInt B
		ON B.CCODCLIENT = A.CodigoCliente
--WHERE A.CodigoCliente = '107017293348'
ORDER BY A.CodigoCliente


*/

/*

	DROP TABLE #curTab01 
	DROP TABLE #curCreGarInt

*/




