

/*

	Se solicita por favor, nos puedan remitir estadísticas de la cartera de créditos según el siguiente detalle:

	-Cartera vigente
	-Cartera vencida
	-Cartera judicial
	-Cartera refinanciada
	-Asesor de negocios
	-Agencia
	-Zona
	-Tipo de crédito
	-Sub producto

	La data solicitada es al 30.09.2016

*/

SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-10-01'				
				)


SELECT	
		Anio =  YEAR(CRE.dFecDesCre), Mes = MONTH(CRE.dFecDesCre), NombreMes = DATENAME(MONTH,CRE.dFecDesCre),
		CLI.cCodCliente AS 'CodigoCliente', NroDocumento = CLIM.cNroDocIde,						
		CLIM.cNomCliente AS 'NombreCliente', CRE.cCodCtaCre,
		STC.cDesTipCre AS 'TipoCredito', STC.cDesSubTip AS 'SubTipoCredito', STC.cDesProCre AS 'ProductoCrediticio', 			 
		STC.cDesSubcRE AS 'SubProductoCrediticio', 	
		MontoDesembolso = CRE.nMonCapDes,
		Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				  END, 		
		TipoCambio = @nTipCambio,
		MontoDesembolsoSoles = 
					case cre.cCodTipMon
					WHEN '1' THEN CRE.nMonCapDes
					WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
					END,
						
		SaldoCapital = (CASE 
							WHEN CRE.cEstCreCon IN ('F', 'H') THEN (CRE.nMonCapDes - CRE.nMonCapPag) * 
									CASE 
										WHEN CRE.cCodTipMon = '2' THEN @nTipCambio 
										ELSE 1 
									END
							ELSE 0 
						 END),
		SaldoVigente = (CASE 
							WHEN CRE.cEstCreCon = 'F' AND CRE.cCodRefina = 'N' THEN CRE.nMonSalNor * 
									CASE 
										WHEN CRE.cCodTipMon = '2' THEN @nTipCambio
										ELSE 1 
									END
							ELSE 0 
						END),
		SaldoVencido = (CASE 
							WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalVen > 0 THEN CRE.nMonSalVen * 
									CASE 
										WHEN CRE.cCodTipMon = '2' THEN @nTipCambio 
										ElSE 1
									END
							ELSE 0 
						END),
		SaldoJudicial = (CASE 
							WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen * 
									CASE 
										WHEN CRE.cCodTipMon = '2' THEN @nTipCambio
										ELSE 1
									END
							ELSE 0 
						END),
		SaldoRefinanciado = (CASE 
								WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 AND CRE.cCodRefina = 'S' 
											THEN CRE.nMonSalNor	* 
									CASE 
										WHEN CRE.cCodTipMon = '2' THEN @nTipCambio 
											ELSE 1
										END
								ELSE 0 
							END),	
																
		TEM = CRE.nTasintCom, TasaMoratoria =  CRE.nTasIntMor,
		PlazoCuotaEnDias = CRE.nNumDiaApr, CuotasAprobadas = CRE.nNumCuoApr,				 														 
		FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10),
		FechaCancelacion = ISNULL(LEFT(CAST(CRE.dFecCulCre AS DATE),10),''), 										
		CRE.cEstCreCon, D.cCondicCon,
		EstadoCredito =
				 CASE CRE.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
		CodigoAsesor = CRE.cCodUsuAna , NombreAsesor = SP.cNomPerson ,	
		CRE.cCodOficin ,Oficina = O.cDesOficin, Zona = ZON.cAbrZona		

INTO #curCredTab00

FROM KPYMCRECONVEN CRE
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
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
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon

WHERE CRE.cEstCreCon IN ('F','H')		
ORDER BY YEAR(CRE.dFecDesCre), MONTH(CRE.dFecDesCre)

-- (278,906 row(s) affected)


CREATE NONCLUSTERED INDEX #curCredTab00_cCodCtaCre_IXN  ON #curCredTab00(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curCredTab00_CodigoCliente_IXN ON #curCredTab00(CodigoCliente)

-- SELECT * FROM #curCredTab00

-- DROP TABLE #curCredTab00

SELECT 
		Zona, Oficina, CodigoAsesor, NombreAsesor, 
		TipoCredito, SubProductoCrediticio,
		SaldoCapital = SUM(SaldoCapital), SaldoVigente =  SUM(SaldoVigente), SaldoVencido = SUM(SaldoVencido),
		SaldoJudicial = SUM(SaldoJudicial), SaldoRefinanciado = SUM(SaldoRefinanciado),
		CodigoCliente =  COUNT(DISTINCT (CodigoCliente)), cCodCtaCre =  COUNT(cCodCtaCre)

INTO #curCredTab01

FROM #curCredTab00
WHERE SaldoCapital > 0
GROUP BY Zona, cCodOficin, Oficina, CodigoAsesor, NombreAsesor, TipoCredito, SubProductoCrediticio
ORDER BY cCodOficin, CodigoAsesor

-- DROP TABLE #curCredTab01

-- 9,905

/*

SELECT 
		SaldoCapital = SUM(SaldoCapital), SaldoVigente =  SUM(SaldoVigente), SaldoVencido = SUM(SaldoVencido),
		SaldoJudicial = SUM(SaldoJudicial), SaldoRefinanciado = SUM(SaldoRefinanciado),
		cCodCtaCre = SUM(cCodCtaCre)
FROM #curCredTab01

*/

SELECT  A.Zona, A.Oficina, A.CodigoAsesor, A.NombreAsesor, Nivel = ISNULL(N.cDesClaSub,B.cDesCarPer),	
		UltimoCargo = B.cDesCarPer, A.TipoCredito, A.SubProductoCrediticio, A.SaldoCapital, 
		A.SaldoVigente, A.SaldoVencido, A.SaldoJudicial, A.SaldoRefinanciado, CantidadCuentas = A.cCodCtaCre
FROM #curCredTab01 A
	LEFT JOIN [SIPDIncAsiPon] P 
		ON P.cCodPerson = A.CodigoAsesor	AND P.cCodPeriodo = '2016/08' 
			AND P.cCodSituac = 'A'													
	LEFT JOIN [SIPTClaSubNiv] N	          
		ON	N.cCodNivel = P.cCodNivel AND N.cCodSubNiv = P.cCodSubNiv 
			AND N.cCodClaSub = P.cCodClaSub AND N.lConEstado = 1 
			AND N.nCodPAPApr = 9	
	INNER JOIN [sipmpersonal] PP 
		ON PP.cCodPerson = A.CodigoAsesor
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = PP.cCodAreaCmac AND R.lConEstado = 1
	INNER JOIN SIPTCARGOPER B
		ON B.cCodGruPer = PP.cCodGruPer 