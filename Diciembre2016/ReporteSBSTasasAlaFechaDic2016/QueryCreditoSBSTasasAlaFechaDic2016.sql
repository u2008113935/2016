

SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
				nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE left(cast(dFecTipCam as date),10) ='2016-12-01'				
				)

SELECT 	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE) , NombreMes =DATENAME(month, CRE.DFECDESCRE), 											
		CRE.cCodCtaCre ,CLI.cCodCliente AS 'CodigoCliente' ,cCodSolCre = ISNULL(CRE.cCodSolCre,''),		
		CRE.cCodTipCre , CRE.cCodProduc , CRE.cCodSubPro 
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
							END, 				
		TEM = CRE.nTasintCom ,PlazoCuotaEnDias = ISNULL(CRE.nNumDiaApr,30) ,CuotasAprobadas = CRE.nNumCuoApr,
		DiasGracia = ISNULL(CRE.nNumDiaGra,0),
		PlazoTotalEnDias = ((ISNULL(CRE.nNumDiaApr,30) * CRE.nNumCuoApr) + ISNULL(CRE.nNumDiaGra,0)),					
		CRE.cEstCreCon ,DiasdeMora = CRE.nDiaAtrCre, LEFT(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso',										
		CRE.cCodUsuAna AS 'CodAsesorActual' ,CRE.cCodDesCre , CRE.cCodOficin , CLI.cCondicCon
			
INTO #curTab01		-- DROP TABLE #curTab01						

FROM [KPYMCRECONVEN] CRE (NOLOCK)
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre											
WHERE   CRE.cEstCreCon IN ('F','H') 
		AND CRE.dFecDesCre >= '20150101' AND CRE.dFecDesCre <= '20161130'	
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)


-- 02


-- SELECT * FROM #curTab01
-- (253,866 row(s) affected)


SELECT * 
INTO #curTab02		-- DROP TABLE #curTab02
FROM #curTab01
WHERE nSaldoCapi > 0
-- (253,812 row(s) affected)



SELECT  		
		A.Anio, A.Mes, A.NombreMes, A.cCodCtaCre, C.cCodSbs , A.CodigoCliente, 
		NombreCliente = C.cNomCliente ,
		A.cCodSolCre, 
		TipoCredito = P.cDesTipCre, ProductoCredito = P.cDesProCre, SubProductoCredito = P.cDesSubCre ,
		A.Moneda, A.TipoCambio, A.MontoDesembolsoenSoles, A.nSaldoCapi, A.nSaldoVen, A.nSaldoJud, A.Interes, A.TEM, 
		A.DiasdeMora, A.FechaDesembolso, 
		A.PlazoCuotaEnDias, A.CuotasAprobadas, A.DiasGracia, A.PlazoTotalEnDias, 
		EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,			
		--CodTasaTarifario = S.cTipTasCom, DetalleTasaTarifario = BB.cDesCorta,  	
		AprobacionTasaEspecial = CONVERT(VARCHAR(12), T.dFecUsuApr,103), TasaEspecial = T.nTasIntApr, 
		CodTasaEspecial = T.cTipTasCom, DetalleTasaEspecial = B.cDesCorta ,			
		--A.cCodDesCre, 
		A.CodAsesorActual, AsesorNegocios = SP.cNomPerson, A.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona	

INTO #curTab03		-- DROP TABLE #curTab03

FROM #curTab02 A
	INNER JOIN KPYMSolicitud S
		ON S.cCodSolCre = A.cCodSolCre	
	LEFT JOIN KPYDSolTasEsp T
		ON T.cCodSolCre = A.cCodSolCre
	LEFT JOIN KPYTTipTasInt B
		ON B.cCodTipTas = T.cTipTasCom AND B.lConEstado = 1	
	LEFT JOIN KPYTTipTasInt BB
		ON BB.cCodTipTas = S.cTipTasCom AND B.lConEstado = 1
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon	

	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.CodAsesorActual	
	INNER JOIN CMACHYOCLI_MANIANA.DBO.[CLIMCLIENTES] C
		ON C.cCodCliente = A.CodigoCliente

WHERE T.cEstSolTas = 'B' -- AND S.cTipTasCom != 'TT'

-- (14,507 row(s) affected)


SELECT * FROM #curTab03
ORDER BY FechaDesembolso


DROP TABLE #curTab01
DROP TABLE #curTab02
DROP TABLE #curTab03


/*

-- SBS

SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		-- DROP TABLE #curSBS00		
FROM HYO00401.CRICMACHYO.dbo.urirccmae A
	INNER JOIN #curTab03 B
		ON B.cCodSbs = A.CCODSBS
ORDER BY A.CCODSBS 


CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)


SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		
FROM #curSBS00 A


CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)

-- SELECT * FROM #curSBS01


SELECT  A.CCODSBS, A.CMESPRO, NumEnt = A.NCANENT, A.CCLAFIN, 
		Calif = CASE A.CCLAFIN 
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END 											 	
		
INTO #curSBS04	
FROM #curSBS01 A
	INNER JOIN #curSBS01 B
		ON B.CCODSBS = A.CCODSBS
ORDER BY A.CCODSBS , A.NCANENT 


-- FINAL

-- SELECT * FROM #curSBS04


SELECT  A.* ,
		B.NumEnt , B.Calif		
FROM #curTab03 A
	LEFT JOIN #curSBS04 B
		ON B.CCODSBS = A.cCodSbs
ORDER BY A.Anio, A.Mes

*/