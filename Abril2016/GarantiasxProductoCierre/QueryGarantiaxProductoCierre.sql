DECLARE		@lnTipCambio NUMERIC(14,4)		
				
/*
SELECT		-- @lnTipCambio = 
			nTipCamFij
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-04' --LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij 						
*/

SET @lnTipCambio = 3.3260

SELECT A.cCodCtaCre, B.cCodLinCre,B.cCodCliente, A.cEstCreCon, A.cCodRefina, 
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
		Cadena = A.cCodTipCre + A.cCodProduc + A.cCodSubPro, A.cCodOficin			
INTO #curListCartGarant 
FROM	KPYMCREconven A WITH(NOLOCK)
	INNER JOIN GENMCreCli B WITH(NOLOCK)
		ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')		
UNION ALL							
SELECT cCodCtaCre = A.cCodCtaKpr, B.cCodLinCre,B.cCodCliente, cEstCreCon = A.cCodEstKpr, 
	   cCodRefina ='',
	   nSaldoCapi = (A.nMonSalAct * CASE 
										WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
										ELSE 1 
								  END),
	   nSaldoVig = (CASE 
						WHEN A.nDiaAtrCre <= 30 THEN A.nMonSalAct * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
										ELSE 1 
									END
					   ELSE 0
					END),
		nSaldoVen = (CASE 
						WHEN A.nDiaAtrCre > 30 THEN A.nMonSalAct * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1 
									END
						  ELSE 0 
					 END),
		nSaldoJud  = 0, nSaldoRef = 0, cCodModCre = 'KPR', cCodTipCre='03', cCodProduc ='13', cCodSubPro='16',
		Cadena = '031316' , A.cCodOficin
FROM KPRMCrePrenda A WITH(NOLOCK)
		INNER JOIN GENMCreCli B WITH(NOLOCK)		
			ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')
		

CREATE NONCLUSTERED INDEX #curListCartGarant_cCodLinCre_IXN ON #curListCartGarant(cCodLinCre)


SELECT DISTINCT C.cCodCtaKpr, C.cCodGarCli
INTO #curListGarPren
FROM KPRDDetPrenda C
	INNER JOIN #curListCartGarant L 
		ON L.cCodCtaCre = C.cCodCtaKpr

CREATE NONCLUSTERED INDEX #curListGarPren_cCodCtaKpr_IXN ON #curListGarPren(cCodCtaKpr)
CREATE NONCLUSTERED INDEX #curListGarPren_cCodGarCli_IXN ON #curListGarPren(cCodGarCli)


SELECT  B.cCodCtaCre, B.cCodCliente, B.cCodLinCre, B.nSaldoCapi, B.nSaldoVen, B.nSaldoJud,
		CodigoGarantia = A.CCODGARCLI, CodCliente = A.CCODCLIENTE, 
		TipoGarantia = A.CCODTIPGAR, B.cCodOficin , B.cCodTipCre	
INTO #curListGarant		
FROM KPYDGARLINCRE A WITH(NOLOCK)
	INNER JOIN #curListCartGarant B
		ON B.cCodLinCre =	A.cCodLinCre 
WHERE   A.cCodEstGar = 'A' 	AND B.nSaldoCapi > 0								

UNION ALL

SELECT  L.cCodCtaCre, L.cCodCliente, L.cCodLinCre, L.nSaldoCapi, L.nSaldoVen, L.nSaldoJud,
		CodigoGarantia = A.cCodGarCli, CodCliente = A.CCODCLIENTE,
		TipoGarantia = A.cCodTipGar, L.cCodOficin , L.cCodTipCre
FROM #curListCartGarant L
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.CLIMGarCliente A
		ON A.cCodCliente = L.cCodCliente
	INNER JOIN #curListGarPren C					   				
		ON C.cCodCtaKpr	=	L.cCodCtaCre  AND C.cCodGarCli = A.cCodGarCli 
WHERE L.nSaldoCapi > 0  

CREATE NONCLUSTERED INDEX #curListGarant_TipoGarantia_IXN ON #curListGarant(TipoGarantia)


SELECT  DISTINCT cCodCtaCre, nSaldoCapi, nSaldoVen, nSaldoJud, cCodCliente 
INTO #curListCartGarantT
FROM #curListGarant
ORDER BY cCodCtaCre


SELECT  lnSaldoColocT = ISNULL(SUM(nSaldoCapi),0), 
		lnSaldoAtrasT = ISNULL(SUM(nSaldoVen) + SUM(nSaldoJud),0),
		lnRatioMoraT = (SUM(nSaldoVen) + SUM(nSaldoJud)) / SUM(nSaldoCapi), 		
		lnCuentasT = COUNT(DISTINCT (cCodCtaCre)),
		lnClientesT = COUNT(DISTINCT (cCodCliente)) 
INTO #curListCartGarantT01
FROM #curListCartGarantT


SELECT TipoGarantia
INTO #curListGarant02
FROM #curListGarant
GROUP BY TipoGarantia
ORDER BY TipoGarantia


CREATE NONCLUSTERED INDEX #curListGarant02_TipoGarantia_IXN ON #curListGarant02(TipoGarantia)

CREATE TABLE #curListGarant03 (
codgarant CHAR(2), cdetallegar CHAR(50), cTipoGarantia CHAR(6), cdestipgar CHAR(200))


INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPCTS','GARANTÍA SOBRE DEPÓSITO CTS')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPFID','FIDEICOMISO EN GARANTIA')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPHIL','1RA HIPOTECA SOBRE INMUEBLES LEASING')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPHIP','HIPOTECA SOBRE INMUEBLES (NO PREFERIDA)')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPHTE','1RA HIPOTECA SOBRE INMUEBLES (SOLO TERRENOS)')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPHTL','1RA HIPOTECA SOBRE INMUEBLES (SOLO TERRENOS) LEASING')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPIND','GM SOBRE BIENES INDUSTRIALES')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPINL','GM SOBRE BIENES INDUSTRIALES LEASING')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPINV','GM SOBRE INVENTARIOS')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPVEH','GM SOBRE VEHICULOS TERRESTRES (NO PREFERIDA)')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','NPVEL','GM SOBRE VEHICULOS TERRESTRES (NO PREFERIDA) LEASING')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','PECAF','CARTA FIANZA')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','PEFIS','FIANZA SOLIDARIA')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('01','GARANTIA NO PREFERIDA','RPJOY','GM SOBRE JOYAS Y METALES DE ORO CON DESPOSECION (NO PREFERIDA)')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NR2HI','SEGUNDA HIPOTECA SOBRE INMUEBLES')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NRCCC','CESION DE CARTERA CREDITICIA')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NRCDP','CONTRATO DE CESIÓN DE DERECHOS CON PACTO DE OBLIGACION DE HACER')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NRCON','GARANTÍA SIN DOCUMENTO DE INMUEBLE PARA CONVENIOS Y ADMINISTRATIVOS')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NRDIM','DOCUMENTO IMPERFECTO')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NRDOI','DOCUMENTO DE INMUEBLE INSCRITO')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NRDON','DOCUMENTO DE INMUEBLE NO INSCRITO')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NRFSO','CONTRATO DE FIANZA SOLIDARIA')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NRNOG','NO TIENE GARANTIA')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NRTPS','HIPOTECA CON TÍTULO DE PRESENTACIÓN ANTE SUNARP')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('02','GARANTIA NO REAL','NRVEH','GM SOBRE VEHICULOS TERRESTRES (NO PREFERIDA)')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('03','GARANTIA REAL PREFERIDA','RPDCF','GM SOBRE DEPOSITO A PLAZO - PARA CARTAS FIANZA')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('03','GARANTIA REAL PREFERIDA','RPDPF','GM SOBRE DEPOSITO A PLAZO FIJO')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('03','GARANTIA REAL PREFERIDA','RPHIL','1RA HIPOTECA SOBRE INMUEBLES LEASING')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('03','GARANTIA REAL PREFERIDA','RPHIP','1RA HIPOTECA SOBRE INMUEBLES')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('03','GARANTIA REAL PREFERIDA','RPHTE','1RA HIPOTECA SOBRE INMUEBLES (SOLO TERRENOS)')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('03','GARANTIA REAL PREFERIDA','RPVEH','GM SOBRE VEHICULOS TERRESTRES')
INSERT INTO #curListGarant03 (codgarant, cdetallegar, cTipoGarantia, cdestipgar ) VALUES ('03','GARANTIA REAL PREFERIDA','RPVEL','GM SOBRE VEHICULOS TERRESTRES LEASING')


CREATE NONCLUSTERED INDEX #curListGarant03_codgarant_IXN ON #curListGarant03(codgarant)
CREATE NONCLUSTERED INDEX #curListGarant03_cTipoGarantia_IXN ON #curListGarant03(cTipoGarantia)


SELECT  B.codgarant, B.cdetallegar, A.TipoGarantia, B.cdestipgar,
		A.CodigoGarantia, A.cCodLinCre,
		A.nSaldoCapi, A.nSaldoVen, A.nSaldoJud, A.cCodCtaCre, 
		A.CodCliente, A.cCodTipCre		
INTO #curListGarant04
FROM #curListGarant A
	INNER JOIN #curListGarant03 B
		ON B.cTipoGarantia COLLATE SQL_Latin1_General_CP1_CI_AS = A.TipoGarantia
ORDER BY B.codgarant, 
		 A.TipoGarantia


CREATE NONCLUSTERED INDEX #curListGarant04_TipoGarantia_IXN ON #curListGarant04(TipoGarantia)

SELECT  TipoGarantia, NumGarant = COUNT(CodigoGarantia), TipoCredito = cCodTipCre, SalColoc = SUM(nSaldoCapi), 
		SalAtras = SUM(nSaldoVen) + SUM(nSaldoJud), RatioMora = (SUM(nSaldoVen) + SUM(nSaldoJud)) / SUM(nSaldoCapi),
		Cuentas = COUNT( DISTINCT (cCodCtaCre)), Clientes = COUNT( DISTINCT (CodCliente))		
INTO #curListGarant05
FROM #curListGarant04 
GROUP BY TipoGarantia, cCodTipCre
ORDER BY cCodTipCre


SELECT cCodTipCre, cDesTipCre 
INTO #curProducto
FROM  [KPYTSUBTIPCRE] 
WHERE lEstado = '1'
GROUP BY cCodTipCre, cDesTipCre


-- ON A.TipoCredito = STC.cCodTipCre AND STC.lEstado = '1'

SELECT  B.codgarant, A.TipoGarantia, DescripcionGarantia = B.cdestipgar, A.NumGarant, A.TipoCredito, P.cDesTipCre, 
		A.SalColoc, A.SalAtras, A.RatioMora, A.Cuentas, A.Clientes
FROM #curListGarant05 A
	INNER JOIN #curListGarant03 B
		ON B.cTipoGarantia = A.TipoGarantia
	INNER JOIN #curProducto P
		ON A.TipoCredito = P.cCodTipCre
--WHERE A.TipoCredito = '02'
ORDER BY B.codgarant, B.cTipoGarantia


SELECT * FROM #curListGarant03
ORDER BY codgarant, cTipoGarantia


/*
		DROP TABLE #curListGarant
		DROP TABLE #curListGarant01
		DROP TABLE #curListGarant02
		DROP TABLE #curListGarant03
		DROP TABLE #curListGarant04
		DROP TABLE #curListGarant05
		DROP TABLE #curProducto
		DROP TABLE #curListCartGarantT01
		DROP TABLE #curListCartGarantT
		DROP TABLE #curListCartGarant
		
*/
