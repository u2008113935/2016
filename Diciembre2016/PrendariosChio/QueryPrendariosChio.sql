
SET LANGUAGE spanish;
		
DECLARE @lnTipCambio NUMERIC(14,4)

SET @lnTipCambio = ( SELECT nTipCamFij
					 FROM GENTTipCambio
					 WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-12-01')	

SELECT	   cCodCtaCre = A.cCodCtaKpr, C.cCodSbs, CodigoCliente = B.cCodCliente, NombreCliente = C.cNomCliente, 
		   NroDocumento = ISNULL(C.cNroDocIde, C.cNroDocTri) ,PC.CdesCorta ,  
		   nSaldoCapi = (A.nMonSalAct * CASE 
											WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
											ELSE 1 
									  END),
		   SaldoVig = (CASE 
							WHEN A.nDiaAtrCre <= 30 THEN A.nMonSalAct * 
										CASE 
											WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
											ELSE 1 
										END
						   ELSE 0
						END),
			SaldoVen = (CASE 
							WHEN A.nDiaAtrCre > 30 THEN A.nMonSalAct * 
										CASE 
											WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
											ELSE 1 
										END
							  ELSE 0 
						 END),
			SaldoJud  = 0, nSaldoRef = 0, 
			--cCodTipCre='03', cCodProduc ='13', cCodSubPro='16',		
			TasaInteres =	A.nTasIntCom , A.cCodTipMon , MontoDesembolso = A.nMonCreKpr,
			Moneda = CASE A.cCodTipMon
						WHEN '1' THEN 'SOLES'
						WHEN '2' THEN 'DOLARES'
					  END, 				
			MontoDesembolsoSoles = 
						case A.cCodTipMon
						WHEN '1' THEN A.nMonCreKpr
						WHEN '2' THEN @lnTipCambio * A.nMonCreKpr
						END,		
			CuotasAprobadas = A.nNumRenKpr , DiasAtraso = A.nDiaAtrCre , --A.cCodEstKpr,
			EstadoCredito =
				 CASE A.cCodEstKpr
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesEstKpr
				 END,			
			TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre ,
			FecIngrPrenda = LEFT(CAST(A.dFecIngCre AS DATE),10), 
			FecCrea = LEFT(CAST(A.dFecCreKpr AS DATE),10), 
			FecVenc = LEFT(CAST(A.dFecVenKpr AS DATE),10),
			FechaPago = ISNULL(LEFT(CAST(A.dFecPagKpr AS DATE),10),''),
			CodEst = D.cCodEstKpr , A.cCodUsuKpr , NombreAsesor = SP.cNomPerson , 
			A.cCodOficin , Oficina = O.cDesOficin , Zona = ZON.cAbrZona

INTO #curTab01		-- DROP TABLE #curTab01
 
FROM KPRMCrePrenda A WITH(NOLOCK)
	INNER JOIN GENMCreCli B WITH(NOLOCK)
		ON A.cCodCtaKpr = B.cCodCtaCre
	INNER JOIN KPRTEstCredito D
		ON D.cCodEstKpr = A.cCodEstKpr
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente
	LEFT JOIN GENTClaPersona PC
		ON PC.cCodClaPer = C.cCodClaPer AND PC.lConEstado = '1'
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuKpr
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON STC.cCodTipCre = '03' AND STC.cCodProduc = '13' 
			AND STC.cCodSubPro = '16' AND STC.lEstado = '1'	

WHERE A.cCodEstKpr IN ('A','D','G','H','R','C','J','E','K','M','Z','I')

-- 81,030
	
/*
	SELECT * FROM #curTab01
	WHERE Oficina LIKE '%JAUJA%'

*/

SELECT	A.cCodCtaKpr, cCodLote = '          ', cDesTipMon,
		AVG(nMonsalAct) AS nMonsalAct, SUM(nPesGraNet) AS nPesGraNet,
		SUM(nCanPieKpr) AS nCanPieKpr, 'XX' = CASE WHEN MAX(A.cCodEstKpr) = 'C' THEN '2' ELSE '1' END
INTO #curPreExi00		-- DROP TABLE #curPreExi00
FROM KPRMCrePrenda A			     
	INNER JOIN #curTab01 P
		ON P.cCodCtaCre = A.cCodCtaKpr
	INNER JOIN kprddetprenda B
		ON A.cCodCtaKpr = B.cCodCtaKpr
		--AND A.cCodEstKpr IN ('P','D','R','A','H','G','C')
		AND A.cCodEstKpr IN ('A','D','G','H','R','C','J','E','K','M','Z','I')
		--AND A.cFlgCtto = '1'
		--AND A.ccodoficin= @x_cCodOficin
	INNER JOIN GENTMONEDA C
		ON A.cCodTipMon = C.cCodTipMon 
GROUP BY cDesTipMon, A.cCodCtaKpr
ORDER BY A.cCodCtaKpr

-- (71,616 row(s) affected)

SELECT * FROM #curPreExi00

/*
SELECT	A.cCodCtaKpr, '          ' AS cCodLote,	cDesTipMon,
		nMonsalAct, nPesGraNet, npesgrabru, cDetPreKpr, cCodDetPre, nCanPieKpr, ccodkilate
--INTO #curPreExiDet
FROM KPRMCrePrenda A
	INNER JOIN KPRDDetPrenda B
		ON A.cCodCtaKpr = B.cCodCtaKpr
		AND cCodEstKpr IN ('D','A','R','G','H','P','C')
		AND A.cFlgCtto = '1'
		--AND A.ccodoficin = @x_cCodOficin
	INNER JOIN GENTMoneda C
		ON A.cCodTipMon = C.cCodTipMon
*/

SELECT	A.cCodCtaKpr, B.cCodLinCre AS cCodLote, D.cDesTipMon, A.nMonsalAct, C.nPesGraNet, C.npesgrabru, 
		C.cDetPreKpr, C.cCodDetPre, C.nCanPieKpr, C.ccodkilate
INTO #curPreExi0100			-- DROP TABLE #curPreExi0100
FROM KPRMCrePrenda A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaKpr = B.cCodCtaCre	
			AND A.cCodEstKpr IN ('D','A','R','G','H','P','C')
			--AND A.cCodEstKpr IN ('A','D','G','H','R','C','J','E','K','M','Z','I')
			--AND A.cFlgCtto = '0'
			--AND A.ccodoficin = @x_cCodOficin
	INNER JOIN KPRDDetPrenda C
		ON B.cCodLinCre = C.cCodLinCre
	INNER JOIN GENTMoneda D
		ON A.cCodTipMon = D.cCodTipMon
	LEFT JOIN #curTab01 P
		ON P.cCodCtaCre = A.cCodCtaKpr

-- 633


SELECT * FROM #curPreExi00
SELECT * FROM #curPreExi0100


SELECT  
		CodigoCredito = A.cCodCtaCre, CodigoSBS = ISNULL(A.cCodSbs,''), A.CodigoCliente, A.NombreCliente, 
		A.NroDocumento, TipoPersona = A.CdesCorta, SaldoCapital = A.nSaldoCapi, SaldoVigente = A.SaldoVig,
		SaldoVencido = A.SaldoVen, SaldoJudicial = A.SaldoJud, SaldoRefin = A.nSaldoRef, 
		TasaInteres = ISNULL(A.TasaInteres,0), A.MontoDesembolso, A.Moneda, A.MontoDesembolsoSoles,
		A.CuotasAprobadas, DiasAtraso = ISNULL(A.DiasAtraso,0), A.EstadoCredito, A.TipoCredito, 	
		A.ProductoCredito, A.SubProductoCredito, A.FecIngrPrenda, A.FecCrea, A.FecVenc, A.FechaPago, 
		Asesor = A.cCodUsuKpr, A.NombreAsesor, A.cCodOficin, A.Oficina, A.Zona, 
		B.cDesTipMon, B.nMonsalAct, B.nPesGraNet, B.nCanPieKpr,
		nPesGraNet = ISNULL(C.nPesGraNet,0), npesgrabru = ISNULL(C.npesgrabru,0), 
		cDetPreKpr = ISNULL(C.cDetPreKpr,''), cCodDetPre = ISNULL(C.cCodDetPre,''), 
		nCanPieKpr = ISNULL(C.nCanPieKpr,0), ccodkilate = ISNULL(C.ccodkilate,0)
FROM #curTab01 A
	INNER JOIN #curPreExi00 B	
		ON B.cCodCtaKpr = A.cCodCtaCre
	LEFT JOIN #curPreExi0100 C	
		ON  C.cCodCtaKpr = A.cCodCtaCre
--WHERE A.cCodOficin = '009'
ORDER BY A.cCodCtaCre

-- (71,896 row(s) affected)


/*

DROP TABLE #curPreExi00
DROP TABLE #curPreExi0100
DROP TABLE #curTab01

*/
