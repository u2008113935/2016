
SET LANGUAGE spanish;
DECLARE		@lnTipCambio NUMERIC(14,4)						
		
/*
SELECT		-- @lnTipCambio = 
			nTipCamFij
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-02' --LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij 						
*/

SET @lnTipCambio = 3.4700
-- 3.4700 FEB 2016
-- 3.4110 ENE 2016
-- 3.411  DIC
-- 3.374  NOV 
-- 3.2850 OCT
-- 3.222  SET


SELECT	Anio= YEAR(A.DFECDESCRE), Mes = MONTH (A.DFECDESCRE) ,NombreMes =DATENAME(MONTH, A.DFECDESCRE),	
		A.cCodCtaCre, B.cCodLinCre,B.cCodCliente, A.cEstCreCon, A.cCodRefina,
		MontoDesembolsadoSoles = 				
		CASE A.cCodTipMon
			WHEN '1' THEN A.nMonCapDes  
			WHEN '2' THEN A.nMonCapDes * @lnTipCambio
		END,  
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
		cCodModCre = 'KPY', A.cCodTipCre, A.cCodProduc, A.cCodSubPro, A.cCodOficin, B.cCondicCon					
INTO #curListCartGarant 
FROM	KPYMCREconven A WITH(NOLOCK)
	INNER JOIN GENMCreCli B WITH(NOLOCK)
		ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H','I','G')	
	--AND LEFT(CAST(A.dFecDesCre AS DATE),10) >= '2013-01-01'
	--AND LEFT(CAST(A.dFecDesCre AS DATE),10) <= '2015-12-31'	

UNION ALL							

SELECT	Anio= YEAR(A.dFecCreKpr), Mes = MONTH (A.dFecCreKpr) ,NombreMes =DATENAME(MONTH, A.dFecCreKpr),	
		cCodCtaCre = A.cCodCtaKpr, B.cCodLinCre,B.cCodCliente, cEstCreCon = A.cCodEstKpr, 
		cCodRefina ='',
		MontoDesembolsadoSoles = 
		CASE A.cCodTipMon
			WHEN '1' THEN A.nMonCreKpr
			WHEN '2' THEN A.nMonCreKpr * @lnTipCambio
		END,							 			 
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
		A.cCodOficin, B.cCondicCon
SELECT TOP 5 *
FROM KPRMCrePrenda A WITH(NOLOCK)
		INNER JOIN GENMCreCli B WITH(NOLOCK)		
			ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')	
		--AND LEFT(CAST(A.dFecCreKpr AS DATE),10) >= '2013-01-01'
		--AND LEFT(CAST(A.dFecCreKpr AS DATE),10) <= '2015-12-31'			
		

CREATE NONCLUSTERED INDEX #curListCartGarant_cCodLinCre_IXN ON #curListCartGarant(cCodLinCre)


SELECT DISTINCT C.cCodCtaKpr, C.cCodGarCli
INTO #curListGarPren
FROM KPRDDetPrenda C
	INNER JOIN #curListCartGarant L 
		ON L.cCodCtaCre = C.cCodCtaKpr

CREATE NONCLUSTERED INDEX #curListGarPren_cCodCtaKpr_IXN ON #curListGarPren(cCodCtaKpr)
CREATE NONCLUSTERED INDEX #curListGarPren_cCodGarCli_IXN ON #curListGarPren(cCodGarCli)


SELECT  B.Anio, B.Mes, B.NombreMes, B.cCodCtaCre, B.cCodCliente, B.cCodLinCre, B.MontoDesembolsadoSoles, B.nSaldoCapi, 
		B.nSaldoVen, B.nSaldoJud, CodigoGarantia = A.CCODGARCLI, CodCliente = A.CCODCLIENTE,  TipoGarantia = A.CCODTIPGAR, 
		B.cCodOficin , B.cCodTipCre, B.cCodProduc, B.cCodSubPro, B.cCondicCon	
INTO #curListGarant		
FROM KPYDGARLINCRE A WITH(NOLOCK)
	INNER JOIN #curListCartGarant B
		ON B.cCodLinCre =	A.cCodLinCre 
WHERE   A.cCodEstGar = 'A' 	AND B.nSaldoCapi > 0								

UNION ALL

SELECT  L.Anio, L.Mes, L.NombreMes, L.cCodCtaCre, L.cCodCliente, L.cCodLinCre, L.MontoDesembolsadoSoles, L.nSaldoCapi, 
		L.nSaldoVen, L.nSaldoJud, CodigoGarantia = A.cCodGarCli, CodCliente = A.CCODCLIENTE, TipoGarantia = A.cCodTipGar, 
		L.cCodOficin , L.cCodTipCre, L.cCodProduc, L.cCodSubPro, L.cCondicCon	
FROM #curListCartGarant L
	INNER JOIN CMACHYOCLI_MANIANA.dbo.CLIMGarCliente A
		ON A.cCodCliente = L.cCodCliente
	INNER JOIN #curListGarPren C					   				
		ON C.cCodCtaKpr	=	L.cCodCtaCre  AND C.cCodGarCli = A.cCodGarCli 
WHERE L.nSaldoCapi > 0  


CREATE NONCLUSTERED INDEX #curListGarant_TipoGarantia_IXN ON #curListGarant(TipoGarantia)

/*

SELECT  DISTINCT cCodCtaCre, MontoDesembolsadoSoles, nSaldoCapi, nSaldoVen, nSaldoJud, cCodCliente 
INTO #curListCartGarantT
FROM #curListGarant
ORDER BY cCodCtaCre


SELECT  lnSaldoColocT = ISNULL(SUM(nSaldoCapi),0),
		lnMontoDesembolsadoSoles =  SUM(MontoDesembolsadoSoles),
		lnSaldoAtrasT = ISNULL(SUM(nSaldoVen) + SUM(nSaldoJud),0),
		lnRatioMoraT = (SUM(nSaldoVen) + SUM(nSaldoJud)) / SUM(nSaldoCapi), 		
		lnCuentasT = COUNT(DISTINCT (cCodCtaCre)),
		lnClientesT = COUNT(DISTINCT (cCodCliente)) 
INTO #curListCartGarantT01
FROM #curListCartGarantT

*/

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


SELECT  B.codgarant, B.cdetallegar, A.TipoGarantia, B.cdestipgar, A.CodigoGarantia, A.cCodLinCre,
		A.MontoDesembolsadoSoles, A.nSaldoCapi, A.nSaldoVen, A.nSaldoJud, A.cCodCtaCre, A.CodCliente,
		A.cCodOficin , A.cCodTipCre, A.cCodProduc, A.cCodSubPro, A.Anio, A.Mes, A.NombreMes, A.cCondicCon		
INTO #curListGarant04
FROM #curListGarant A
	INNER JOIN #curListGarant03 B
		ON B.cTipoGarantia COLLATE SQL_Latin1_General_CP1_CI_AS = A.TipoGarantia
ORDER BY B.codgarant, A.TipoGarantia


CREATE NONCLUSTERED INDEX #curListGarant04_TipoGarantia_IXN ON #curListGarant04(TipoGarantia)

/*
SELECT  TipoGarantia, 
		NumGarant = COUNT(CodigoGarantia), SalColoc = SUM(nSaldoCapi), 
		SalAtras = SUM(nSaldoVen) + SUM(nSaldoJud),
		RatioMora = (SUM(nSaldoVen) + SUM(nSaldoJud)) / SUM(nSaldoCapi),
		Cuentas = COUNT( DISTINCT (cCodCtaCre)), Clientes = COUNT( DISTINCT (CodCliente))		
INTO #curListGarant05
FROM #curListGarant04 
GROUP BY TipoGarantia
ORDER BY TipoGarantia


SELECT	B.codgarant, B.cdetallegar, B.cTipoGarantia, B.cdestipgar,
		A.TipoGarantia, A.NumGarant, A.SalColoc, A.SalAtras, A.RatioMora, A.Cuentas, A.Clientes		
FROM #curListGarant05 A
	INNER JOIN #curListGarant03 B
		ON B.cTipoGarantia COLLATE SQL_Latin1_General_CP1_CI_AS = A.TipoGarantia		
ORDER BY B.codgarant, TipoGarantia

*/

---------------------------------------------------------------------------------------------

/*
	DROP TABLE #curListCartGarant
	DROP TABLE #curListGarPren	
	DROP TABLE #curListGarant
	DROP TABLE #curListGarant02
	DROP TABLE #curListGarant03
	DROP TABLE #curListGarant04
	DROP TABLE #curListGarant05 
	DROP TABLE #curListCredJoyas00


	SELECT * FROM #curListCartGarant
	SELECT * FROM #curListGarPren	
	SELECT * FROM #curListGarant
	SELECT * FROM #curListGarant02
	SELECT * FROM #curListGarant03
	SELECT * FROM #curListGarant04
	SELECT * FROM #curListGarant05 -- total 

*/
---------------------------------------------------------

/*
	SELECT * FROM #curListGarant03
	WHERE cTipoGarantia = 'RPJOY'
*/


SELECT  A.codgarant, A.cdetallegar, A.TipoGarantia, A.cdestipgar, A.CodigoGarantia, A.cCodLinCre, A.MontoDesembolsadoSoles,
		A.cCodCtaCre, A.CodCliente, A.cCodOficin , A.cCodTipCre, A.cCodProduc, A.cCodSubPro, A.Anio, A.Mes, A.NombreMes, 
		A.cCondicCon		
INTO #curListCredJoyas00
FROM #curListGarant04 A
WHERE A.TipoGarantia = 'RPJOY'



SELECT  A.Anio, A.Mes, A.NombreMes, A.cCodCtaCre, A.CodCliente, A.MontoDesembolsadoSoles, A.cdetallegar, A.TipoGarantia, 
		A.cdestipgar, A.CodigoGarantia, A.cCodOficin , A.cCodTipCre, A.cCodProduc, A.cCodSubPro, TipoCredito = STC.cDesTipCre , 
		SubTipoCredito = STC.cDesSubTip, ProductoCrediticio=STC.cDesProCre , SubProductoCrediticio = STC.cDesSubcRE, 
		Oficina = O.cDesOficin, Zona = ZON.cAbrZona, 
		EstadoCredito = CASE A.cCondicCon
							WHEN 'G' THEN 'CANCELADO' 
							ELSE D.cDesConCre
							END	 				 							
FROM #curListCredJoyas00 A
	INNER JOIN KPYTSUBTIPCRE STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
			AND A.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN GENTOficinas O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN Gentofizonas GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN GentZonas ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon
ORDER BY A.Anio, A.Mes




