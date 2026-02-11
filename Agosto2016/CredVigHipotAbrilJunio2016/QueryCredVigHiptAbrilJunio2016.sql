
/*

	SOLICITO DATA SOBRE 
		
		CREDITOS HIPOTECARIOS VIGENTES OTORGADOS DEL 01 DE ABRIL AL 30 DE JUNIO DEL PRESENTE AÑO.
		CON LOS SIGUIENTES CAMPOS:

	CODIGO DEL CLIENTE, NOMBRE DEL CLIENTE, MONTO OTORGADO, FECHA DE DESEMBOLSO, SUB PRODUCTO, NOMBRE DEL ASESOR, AGENCIA,
	ZONA

*/


-- 01 

SET LANGUAGE spanish;

-- 01 

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij --, LEFT(CAST(dFecTipCam AS DATE),10)
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-08' -- LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij )


SELECT Anio =  YEAR(A.dFecDesCre) , Mes = MONTH(A.dFecDesCre) , NombreMes = DATENAME (MONTH , A.dFecDesCre) , 
	   A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, 
	   nSaldoCapi = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),
		nSaldoVig = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.cCodRefina = 'N' THEN A.nMonSalNor * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					END),
		nSaldoVen = (CASE 
						WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ElSE 1
								END
						ELSE 0 
					END),
		nSaldoJud = (CASE 
						WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1
								END
						ELSE 0 
					END),
		nSaldoRef = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 AND A.cCodRefina = 'S' THEN A.nMonSalNor	* 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1
									END
						ELSE 0 
					 END),			
	
		cCodModCre = 'KPY', A.cCodTipCre, A.cCodProduc, A.cCodSubPro, 	
		TasaInteres =	A.nTasintCom,	
		InteresProgramado = A.nMonIntPro , InteresFechA = A.nMonIntFec , InteresPagado = A.nMonIntPag ,					
		DesembolsoSoles =	CASE A.cCodTipMon
								WHEN '1' THEN A.nMonCapDes
								WHEN '2' THEN @lnTipCambio * A.nMonCapDes
							END,
		FechaDesembolso =  LEFT(CAST(A.dFecDesCre AS DATE),10) ,
		PlazoCuotaEnDias = A.nNumDiaApr , CuotasAprobadas = A.nNumCuoApr , DiasGracia = A.nNumDiaGra ,
		PlazoTotalEnDias = ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra)	 , DiasdeMora = A.nDiaAtrCre , 													
		A.cCodUsuAna , A.cCodOficin	, B.cCondicCon 

INTO #curCredDes00
--SELECT TOP 10 * 
FROM	KPYMCREconven A			
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre	
	
WHERE A.CESTCRECON IN ('F','H')


-- 02

-- SELECT * FROM #curCredDes00

SELECT  
	A.Anio, A.NombreMes, A.cCodCtaCre, A.cCodCliente, C.cNomCliente, C.cCodSbs , NroDocumento = C.cNroDocIde ,
	A.nSaldoCapi, A.nSaldoVig, A.nSaldoVen, A.nSaldoJud,
	A.nSaldoRef,  
	TipoCredito = P.cDesTipCre, ProductoCredito = P.cDesProCre, SubProductoCredito = P.cDesSubCre ,
	A.TasaInteres, A.InteresProgramado, A.InteresFechA, A.InteresPagado, A.DesembolsoSoles, A.FechaDesembolso, 
	PlazoCuotaEnDias = ISNULL(A.PlazoCuotaEnDias,0),
	CuotasAprobadas = ISNULL(A.CuotasAprobadas,0), DiasGracia = ISNULL(A.DiasGracia,0), 
	PlazoTotalEnDias = ISNULL(A.PlazoTotalEnDias,0), DiasdeMora = ISNULL(A.DiasdeMora,0), 
	EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,		
	A.cCodUsuAna, AsesorNegocios = SP.cNomPerson, A.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona	
FROM #curCredDes00 A
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND A.cCodSubPro = P.cCodSubPro AND P.lEstado = '1'
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna	
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon	
	
	INNER JOIN CMACHYOCLI.DBO.[CLIMCLIENTES] C
		ON C.cCodCliente = A.cCodCliente
			 		
WHERE A.cCodTipCre = '04'	AND Anio = 2016 AND Mes BETWEEN 4 AND 6
ORDER BY A.FechaDesembolso

/*

	DROP TABLE #curCredDes00

	SELECT  cCodTipCre,	cCodProduc,	cCodSubPro,	cDesTipCre,	cDesSubTip,	cDesProCre,	cDesSubCre
	FROM [KPYTSUBTIPCRE]
	WHERE lEstado = 1
	GROUP BY cCodTipCre,	cCodProduc,	cCodSubPro,	cDesTipCre,	cDesSubTip,	cDesProCre,	cDesSubCre

*/