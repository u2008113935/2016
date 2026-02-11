

/*
	
	MONTOS DESEMBOLSADOS
	
	Información con las siguientes parámetros al 31-07-2016. ( enero a julio , por cada cierre )
	código de créditos menor igual a 3 años
	código del cliente, agencia, zona, tipo de crédito, sub producto, plazo de otorgamiento (días), TEM,
	interés proyectado, interés generado, situación del crédito, estado (vigente - cancelado), tipo de garantía,
	monto desembolsado, saldo capital

*/

/*

SELECT  *		
FROM KPYHSALCARTOT					
WHERE dFecProces = '2016-01-01'

SELECT *
FROM KPYHSALCARANA
WHERE dFecProces = '2016-01-01'

*/


--01

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij --, LEFT(CAST(dFecTipCam AS DATE),10)
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-08' -- LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij )


SELECT  Anio =  YEAR(A.dFecDesCre) , Mes = MONTH(A.dFecDesCre) , NombreMes = MONTH(A.dFecDesCre) , 
		A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, A.cCodRefina, TipoCambio = @lnTipCambio , A.cCodTipMon ,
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
		A.cCodUsuAna , A.cCodOficin	, B.cCondicCon , B.cCodLinCre , A.cCodSolCre

INTO #curLisSalPro00 
--SELECT TOP 10 * 
FROM	[HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYMCREconven A			
			INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENMCreCli B
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H','G')	
		AND A.dFecDesCre >= '20160101' 
		AND A.dFecDesCre <= '20160731'
	

-- SELECT * FROM #curLisSalPro00

CREATE NONCLUSTERED INDEX #curLisSalPro00_cCodCtaCre_IXN ON #curLisSalPro00 (cCodCtaCre)
CREATE NONCLUSTERED INDEX #curLisSalPro00_FechaDesembolso_IXN ON #curLisSalPro00 (FechaDesembolso)	
CREATE NONCLUSTERED INDEX #curLisSalPro00_TipoCambio_IXN ON #curLisSalPro00 (TipoCambio)	


--02 

-- SELECT * FROM #curLisSalPro00


SELECT	dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,
		nTipCambio = nTipCamFij
INTO #curTipoCambio		-- DROP TABLE #curTipoCambio
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) >='2016-01'
	AND LEFT(CAST(dFecTipCam AS DATE),7) <= '2016-07' 
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7), nTipCamFij
		
-- SELECT * FROM #curTipoCambio

-- (168,329 row(s) affected)

--02 ACTUALIZANDO TASA DE INTERES


--------------CURSOR TIPO CAMBIO X FECHA-------------------------------

DECLARE @ccodcred VARCHAR(18), @nTipCambio MONEY, @dFecTipCam CHAR(7), @fecdes CHAR(7)
					
DECLARE cTC11 CURSOR FOR	
		
	SELECT DISTINCT cCodCtaCre FROM #curLisSalPro00

OPEN cTC11
FETCH cTC11 INTO @ccodcred
WHILE (@@FETCH_STATUS=0)
BEGIN	
							
	SET @fecdes = (SELECT RTRIM(LEFT((FechaDesembolso),7)) FROM #curLisSalPro00
				   WHERE cCodCtaCre = @ccodcred)			

	SET @nTipCambio = (SELECT RTRIM(nTipCambio) FROM #curTipoCambio 
					   WHERE dFecTipCam = @fecdes)

	SET @dFecTipCam = (SELECT RTRIM(dFecTipCam) FROM #curTipoCambio 
					   WHERE dFecTipCam = @fecdes)				
								
	UPDATE #curLisSalPro00
	SET TipoCambio = @nTipCambio, FechaDesembolso = @dFecTipCam
	WHERE cCodCtaCre = @ccodcred																	
				
FETCH cTC11 INTO @ccodcred
END
CLOSE cTC11
DEALLOCATE cTC11
				
------------------------------------------------------------

-- SELECT * FROM #curLisSalPro00

--03 VALIDANDO DESEMBOLSO ENERO 

/*
	
	SELECT * 	FROM #curLisSalPro00

*/

SELECT  Anio, Mes, NombreMes, cCodCtaCre, cCodCliente, cEstCreCon, cCodRefina, TipoCambio,	cCodTipMon,	
		nSaldoCapi = CASE cCodTipMon
						WHEN '1' THEN nSaldoCapi
						WHEN '2' THEN nSaldoCapi * TipoCambio
					END,
		nSaldoVig = CASE cCodTipMon
						WHEN '1' THEN nSaldoVig
						WHEN '2' THEN nSaldoVig * TipoCambio
					END,
		nSaldoVen = CASE cCodTipMon
						WHEN '1' THEN nSaldoVen
						WHEN '2' THEN nSaldoVen * TipoCambio
					END,
		nSaldoJud = CASE cCodTipMon
						WHEN '1' THEN nSaldoJud
						WHEN '2' THEN nSaldoJud * TipoCambio
					END,
		nSaldoRef = CASE cCodTipMon
						WHEN '1' THEN nSaldoRef
						WHEN '2' THEN nSaldoRef * TipoCambio
					END,								
		cCodModCre, cCodTipCre, cCodProduc, cCodSubPro, TasaInteres, 
		InteresProgramado = CASE cCodTipMon
								WHEN '1' THEN InteresProgramado
								WHEN '2' THEN InteresProgramado * TipoCambio
						  END,		
		InteresFechA = CASE cCodTipMon
							WHEN '1' THEN InteresFechA
							WHEN '2' THEN InteresFechA * TipoCambio
					  END,	
		InteresPagado = CASE cCodTipMon
							WHEN '1' THEN InteresPagado
							WHEN '2' THEN InteresPagado * TipoCambio
						  END,		
		DesembolsoSoles = CASE cCodTipMon
							WHEN '1' THEN DesembolsoSoles
							WHEN '2' THEN DesembolsoSoles * TipoCambio
						  END,		
		FechaDesembolso, PlazoCuotaEnDias, CuotasAprobadas, DiasGracia, PlazoTotalEnDias, DiasdeMora, cCodUsuAna, 
		cCodOficin, cCondicCon, cCodLinCre, cCodSolCre		
INTO #curLisSalPro01
FROM #curLisSalPro00

-- SELECT * FROM #curLisSalPro01

	DROP TABLE #curLisSalPro01


SELECT  Mes, DesembolsoSoles = SUM(DesembolsoSoles)		
FROM #curLisSalPro01
GROUP BY Mes
ORDER BY Mes 


SELECT  Mes, cCodTipMon , cEstCreCon , DesembolsoSoles = SUM(DesembolsoSoles)
FROM #curLisSalPro01
--WHERE Mes = 1 
GROUP BY Mes, cCodTipMon , cEstCreCon


SELECT * FROM #curLisSalPro01
ORDER BY Mes


/*

SELECT * FROM #curTipoCambio
SELECT Mes , TipoCambio FROM #curLisSalPro00
GROUP BY Mes , TipoCambio

SELECT  Mes, TipoCambio , DesembolsoSoles
FROM #curLisSalPro01
WHERE Mes = 1

*/

/*
	
	DROP TABLE #curLisSalPro00
	DROP TABLE #curLisSalPro01
	DROP TABLE #curTipoCambio

*/

/*

SELECT TOP 5 * FROM #curLisSalPro01

SELECT  SaldoCapital = SUM(nSaldoCapi) , SaldoAtrasado = SUM(nSaldoVen) + SUM(nSaldoJud) , 
		Cuentas = COUNT(DISTINCT (cCodCtaCre))		
FROM #curLisSalPro01

*/


/*
	
	código de créditos menor igual a 3 años
	código del cliente , 	agencia, 	zona, 	tipo de crédito, 	sub producto, 	plazo de otorgamiento (días), 	TEM ,
	interés proyectado ,	interés generado ,	situación del crédito ,	estado (vigente - cancelado) , tipo de garantía ,
	monto desembolsado ,	saldo capital

*/


SELECT  
		Anio ,	Mes , NombreMes,
		CodigoCredito = A.cCodCtaCre , CodigoCliente = A.cCodCliente , 			
		A.DesembolsoSoles , A.FechaDesembolso , TEM = A.TasaInteres , A.InteresProgramado , A.InteresFechA , A.InteresPagado ,		
		SaldoCapital = A.nSaldoCapi	, SaldoAtrasado = A.nSaldoVen + A.nSaldoJud , 		
		PlazoCuotaEnDias = ISNULL(A.PlazoCuotaEnDias,0) , CuotasAprobadas = ISNULL(CuotasAprobadas,0) , 
		DiasGracia = ISNULL(DiasGracia,0) , PlazoTotalEnDias = ISNULL(PlazoTotalEnDias,0) , DiasdeMora = ISNULL(DiasdeMora,0) ,
		TipoCredito = P.cDesTipCre , SubTipoCredito = P.cDesSubTip , ProductoCrediticio = P.cDesProCre , 	 
		SubProductoCrediticio = P.cDesSubcRE , 	
		EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
		A.cCodUsuAna , A.cCodOficin	, Oficina = O.cDesOficin , Zona = ZON.cAbrZona ,
		A.cCondicCon	, A.cCodLinCre , A.cCodSolCre
INTO #curLisSalPro02	-- DROP TABLE #curLisSalPro02
FROM #curLisSalPro01 A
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
		
-- WHERE CuotasAprobadas <= 36

-- (270,048 row(s) affected) SIN WHERE
-- (255,337 row(s) affected) CON WHERE


SELECT * FROM #curLisSalPro02
ORDER BY Mes

SELECT TOP 5 * FROM KPYDGarLinCre A     
SELECT TOP 5 * FROM CMACHYOCLI..CLIMGARCLIENTE B			   
		

-- GARANTIAS

SELECT  --TOP 5 * 
		A.cCodLinCre , A.cCodTipGar
INTO #curGarantia00
FROM KPYDGarLinCre A     
	INNER JOIN CMACHYOCLI..CLIMGARCLIENTE B			   
		ON A.CCODCLIENTE = B.CCODCLIENTE    
			AND A.CCODGARCLI = B.CCODGARCLI 
	INNER JOIN #curLisSalPro02 C
		ON C.cCodLinCre = A.cCodLinCre  
WHERE A.cCodEstGar = 'A'
-- (257,705 row(s) affected)


SELECT * FROM #curGarantia00
-- (257,705 row(s) affected)

SELECT cCodTipGar
FROM #curGarantia00
GROUP BY cCodTipGar		
ORDER BY cCodTipGar


SELECT	cCodLinCre , --cCodTipGar	
		NPCTS = CASE cCodTipGar WHEN 'NPCTS' THEN COUNT(cCodLinCre) ELSE 0 END, --1
		NPDCF = CASE cCodTipGar WHEN 'NPDCF' THEN COUNT(cCodLinCre) ELSE 0 END, --2
		NPDPF = CASE cCodTipGar WHEN 'NPDPF' THEN COUNT(cCodLinCre) ELSE 0 END, --3
		NPFID = CASE cCodTipGar WHEN 'NPFID' THEN COUNT(cCodLinCre) ELSE 0 END,	--4				
		NPHIP = CASE cCodTipGar WHEN 'NPHIP' THEN COUNT(cCodLinCre) ELSE 0 END,	--5					
		NPHTE = CASE cCodTipGar WHEN 'NPHTE' THEN COUNT(cCodLinCre) ELSE 0 END,	--6				
		NPIND = CASE cCodTipGar WHEN 'NPIND' THEN COUNT(cCodLinCre) ELSE 0 END,	--7	
		NPINV = CASE cCodTipGar WHEN 'NPINV' THEN COUNT(cCodLinCre) ELSE 0 END,	--8	
		NPVEH = CASE cCodTipGar WHEN 'NPVEH' THEN COUNT(cCodLinCre) ELSE 0 END,	--9			
		NPVEL = CASE cCodTipGar WHEN 'NPVEL' THEN COUNT(cCodLinCre) ELSE 0 END,	--10								
		NR2HI = CASE cCodTipGar WHEN 'NR2HI' THEN COUNT(cCodLinCre) ELSE 0 END,	--11												
		NRCCC = CASE cCodTipGar WHEN 'NRCCC' THEN COUNT(cCodLinCre) ELSE 0 END,	--12																
		NRCDP = CASE cCodTipGar WHEN 'NRCDP' THEN COUNT(cCodLinCre) ELSE 0 END, --13
		NRCON = CASE cCodTipGar WHEN 'NRCON' THEN COUNT(cCodLinCre) ELSE 0 END, --14
		NRDIM = CASE cCodTipGar WHEN 'NRDIM' THEN COUNT(cCodLinCre) ELSE 0 END, --15
		NRDOI = CASE cCodTipGar WHEN 'NRDOI' THEN COUNT(cCodLinCre) ELSE 0 END,	--16 	
		NRDON = CASE cCodTipGar WHEN 'NRDON' THEN COUNT(cCodLinCre) ELSE 0 END,	--17	
		NRNOG = CASE cCodTipGar WHEN 'NRNOG' THEN COUNT(cCodLinCre) ELSE 0 END,	--18			
		NRTPS = CASE cCodTipGar WHEN 'NRTPS' THEN COUNT(cCodLinCre) ELSE 0 END,	--19					
		NRVEH = CASE cCodTipGar WHEN 'NRVEH' THEN COUNT(cCodLinCre) ELSE 0 END, --20
		RPDCF = CASE cCodTipGar WHEN 'RPDCF' THEN COUNT(cCodLinCre) ELSE 0 END, --21
		RPDPF = CASE cCodTipGar WHEN 'RPDPF' THEN COUNT(cCodLinCre) ELSE 0 END, --22
		RPHIP = CASE cCodTipGar WHEN 'RPHIP' THEN COUNT(cCodLinCre) ELSE 0 END, --23
		RPHTE = CASE cCodTipGar WHEN 'RPHTE' THEN COUNT(cCodLinCre) ELSE 0 END,	--24												
		RPVEH = CASE cCodTipGar WHEN 'RPVEH' THEN COUNT(cCodLinCre) ELSE 0 END,	--25	
		RPVEL = CASE cCodTipGar WHEN 'RPVEL' THEN COUNT(cCodLinCre) ELSE 0 END	--26		
INTO #curGarantia01	 
FROM #curGarantia00
GROUP BY cCodLinCre , cCodTipGar		
ORDER BY cCodLinCre

-- (255,893 row(s) affected)

--

DROP TABLE #curGarantia01


SELECT  cCodLinCre, NPCTS = SUM(NPCTS), NPDCF =  SUM(NPDCF), NPDPF =  SUM(NPDPF), NPFID = SUM(NPFID), NPHIP = SUM(NPHIP), 
		NPHTE =  SUM(NPHTE), NPIND = SUM(NPIND), NPINV = SUM(NPINV), NPVEH = SUM(NPVEH) , NPVEL = SUM(NPVEL) , NR2HI = SUM(NR2HI) ,
		NRCCC = SUM(NRCCC) , NRCDP = SUM(NRCDP) , NRCON = SUM(NRCON) , NRDIM = SUM(NRDIM) , NRDOI = SUM(NRDOI) , NRDON = SUM(NRDON) ,
		NRNOG = SUM(NRNOG), NRTPS = SUM(NRTPS) , NRVEH = SUM(NRVEH)	, RPDCF = SUM(RPDCF) , RPDPF = SUM(RPDPF) , RPHIP = SUM(RPHIP) ,
		RPHTE = SUM(RPHTE) , RPVEH = SUM(RPVEH)	, RPVEL = SUM(RPVEL)		
INTO #curGarantia02
FROM #curGarantia01
--WHERE cCodLinCre = '0030055263'
GROUP BY cCodLinCre



--

SELECT  A.* , 
		B.NPCTS , B.NPDCF , B.NPDPF , B.NPFID , B.NPHIP , B.NPHTE , B.NPIND , B.NPINV, B.NPVEH , B.NPVEL , B.NR2HI ,
		B.NRCCC , B.NRCDP , B.NRCON , B.NRDIM , B.NRDOI	, B.NRDON , B.NRNOG , B.NRTPS , B.NRVEH , B.RPDCF , B.RPDPF ,  B.RPHIP ,
		B.RPHTE , B.RPVEH , B.RPVEL
INTO #curLisSalPro03
FROM #curLisSalPro02 A
	INNER JOIN #curGarantia02 B
		ON B.cCodLinCre = A.cCodLinCre
ORDER BY A.CodigoCredito
-- (255,337 row(s) affected)

-- DROP TABLE #curLisSalPro03

SELECT  CodigoCredito , COUNT(CodigoCredito)		
FROM #curLisSalPro03
GROUP BY CodigoCredito
HAVING COUNT(CodigoCredito) > 1
ORDER BY COUNT(CodigoCredito) ASC


SELECT  *
FROM #curLisSalPro03
--WHERE CodigoCredito = '107003101004505775'
ORDER BY CodigoCredito

SELECT * 
FROM #curGarantia01


/*
	
	DROP TABLE #curLisSalPro
	DROP TABLE #curLisSalPro01
	DROP TABLE #curLisSalPro02
	DROP TABLE #curLisSalPro03
	DROP TABLE #curGarantia00
	DROP TABLE #curGarantia01
	DROP TABLE #curGarantia02

*/