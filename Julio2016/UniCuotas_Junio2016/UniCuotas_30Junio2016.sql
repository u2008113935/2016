	/*
		CREDITOS UNICUOTA

		Se solicita data de los créditos unicuota con los siguientes campos:  
		POR PRODUCTOS SALDO VIGENTE SALDO VENCIDO RATIO DE MORA así  como 
		la PARTICIPACIÓN DEL SALDO DE CRÉDITOS UNICUOTA SOBRE LA CARTERA 
		TOTAL AL 30/09/2015

	*/	

SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = ( SELECT 	nTipCambio = nTipCamFij
					FROM GENTTipCambio
					WHERE left(cast(dFecTipCam as date),10) ='2016-07-01')		
	
-- Select @fecactual, @nTipCambio			
-- Select @nTipCambio, @fecactual
-- DATOS DE CREDITOS CONVENCIONALES				
-- Drop table #KPYMCreConven


SELECT A.cCodCtaCre, B.cCodCliente,A.cEstCreCon,A.cCodRefina
		,MontoDesembolsoenSoles = 
		case A.cCodTipMon
		WHEN '1' THEN A.nMonCapDes
		WHEN '2' THEN @nTipCambio * A.nMonCapDes
		END,	
		nSaldoCapi = (CASE WHEN A.cEstCreCon IN ('F', 'H')
						THEN (A.nMonCapDes - A.nMonCapPag) * CASE WHEN A.cCodTipMon = '2' 
						THEN @nTipCambio ELSE 1 END
					ELSE 0 END),
		nSaldoVig = (CASE WHEN A.cEstCreCon = 'F' AND A.cCodRefina = 'N'
						THEN A.nMonSalNor * CASE WHEN A.cCodTipMon = '2' 
						THEN @nTipCambio ELSE 1 END
					ELSE 0 END),
		nSaldoVen = (CASE WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0
						THEN A.nMonSalVen * CASE WHEN A.cCodTipMon = '2' 
						THEN @nTipCambio ElSE 1 END
					ELSE 0 END),
		nSaldoJud = (CASE WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * CASE WHEN A.cCodTipMon = '2'
						THEN @nTipCambio ELSE 1 END
					 ELSE 0 END),
		nSaldoRef = (CASE WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 AND A.cCodRefina = 'S'
						THEN A.nMonSalNor	* CASE WHEN A.cCodTipMon = '2' 
						THEN @nTipCambio ELSE 1 END
					 ELSE 0 END),
		cCodModCre = 'KPY'
		,A.cCodTipCre, A.cCodProduc, A.cCodSubPro
		,FechaDesembolso = left(cast(A.dFecDesCre as date),10) 
		,PlazoCuotaEnDias = A.nNumDiaApr
		,CuotasAprobadas = A.nNumCuoApr
		,DiasGracia = A.nNumDiaGra
		,PlazoTotalEnDias = ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra)	
INTO #KPYMCreConven
FROM KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')	
	AND A.nNumCuoApr = 1

-- Select * from #KPYMCreConven		-- drop table #KPYMCreConven
UNION ALL		
			
-- BASE DE DATOS DE CREDITOS PRENDARIOS
SELECT  A.cCodCtaKpr, B.cCodCliente, A.cCodEstKpr,cCodRefina = ''					
		,MontoDesembolsoenSoles = 
		CASE A.cCodTipMon
			WHEN '1' THEN A.nMonNetKpr
			WHEN '2' THEN @nTipCambio * A.nMonNetKpr
		END,	
		nSaldoCapi = (nMonSalAct * CASE WHEN cCodTipMon = '2' THEN  @nTipCambio ELSE 1 END),
		nSaldoVig = (CASE WHEN nDiaAtrCre <= 30
								  THEN nMonSalAct * CASE WHEN cCodTipMon = '2' 
								  THEN  @nTipCambio ELSE 1 END
								  ELSE 0 END),
		nSaldoVen = (CASE WHEN nDiaAtrCre > 30
								  THEN nMonSalAct * CASE WHEN cCodTipMon = '2' 
								  THEN @nTipCambio ELSE 1 END
								  ELSE 0 END),
		nSaldoJud = 0, nSaldoRef = 0, cCodModCre = 'KPR' ,cCodTipCre='03', cCodProduc='13', cCodSubPro='16',							
		FechaDesembolso = left(cast(A.dFecCreKpr as date),10) ,PlazoCuotaEnDias = A.nDiaPlaKpr ,CuotasAprobadas = A.nNumRenKpr,
		DiasGracia = 0, PlazoTotalEnDias = (A.nDiaPlaKpr * A.nNumRenKpr) 				
FROM KPRMCrePrenda A				
	INNER JOIN GENMCreCli B
		ON A.cCodCtaKpr = B.cCodCtaCre
WHERE	A.cCodEstKpr IN ('A','D','G','H','R')						
		AND A.nNumRenKpr = 1			
			
		
CREATE NONCLUSTERED INDEX #KPYMCreConven_cCodCtaCre_IXN ON #KPYMCreConven(cCodCtaCre)	
CREATE NONCLUSTERED INDEX #KPYMCreConven_cCodCliente_IXN ON #KPYMCreConven(cCodCliente)	


/*

SELECT * FROM #KPYMCreConven

SELECT	SaldoCapi =	SUM(nSaldoCapi), SaldoVig = SUM(nSaldoVig), SaldoVen = SUM(nSaldoVen),
			SaldoJud = SUM(nSaldoJud), SaldoRef = SUM(nSaldoRef)
FROM #KPYMCreConven A	 
WHERE A.nSaldoCapi > 0

*/


/*		
-- Consumo
SELECT  A.cCodTipCre , Producto = B.cDesTipCre, SaldoVigente = sum(A.nSaldoVig), SaldoVencido = sum(A.nSaldoVen),
		RatioMora = ((sum(A.nSaldoVen) + sum(A.nSaldoJud)) / sum(A.nSaldoCapi)) * 100
FROM #KPYMCreConven	A
	INNER JOIN [KPYTSUBTIPCRE] B
		ON A.cCodTipCre = B.cCodTipCre AND A.cCodProduc = B.cCodProduc 
			AND A.cCodSubPro = B.cCodSubPro and B.lEstado = '1'			
WHERE A.cCodTipCre = '03' AND A.nSaldoCapi > 0
GROUP BY A.cCodTipCre,B.cDesTipCre


-- MicroEmpresa
SELECT	A.cCodTipCre , Producto = B.cDesTipCre, SaldoVigente = sum(A.nSaldoVig) , SaldoVencido = sum(A.nSaldoVen),
		RatioMora = ((sum(A.nSaldoVen) + sum(A.nSaldoJud)) / sum(A.nSaldoCapi)) * 100
FROM #KPYMCreConven	A
	INNER JOIN [KPYTSUBTIPCRE] B
		ON A.cCodTipCre = B.cCodTipCre AND A.cCodProduc = B.cCodProduc 
			AND A.cCodSubPro = B.cCodSubPro and B.lEstado = '1'			
WHERE A.cCodTipCre = '02' AND A.nSaldoCapi > 0
GROUP BY A.cCodTipCre,B.cDesTipCre
	

-- PequeniaEmpresa
SELECT	A.cCodTipCre, Producto = B.cDesTipCre , SaldoVigente = sum(A.nSaldoVig) , SaldoVencido = sum(A.nSaldoVen),
		RatioMora = ((sum(A.nSaldoVen) + sum(A.nSaldoJud)) / sum(A.nSaldoCapi)) * 100
FROM #KPYMCreConven	A
	INNER JOIN [KPYTSUBTIPCRE] B 
		ON A.cCodTipCre = B.cCodTipCre AND A.cCodProduc = B.cCodProduc 
			AND A.cCodSubPro = B.cCodSubPro and B.lEstado = '1'			
WHERE A.cCodTipCre = '13' AND A.nSaldoCapi > 0
GROUP BY  A.cCodTipCre,B.cDesTipCre
	

-- MedianaEmpresa
SELECT	A.cCodTipCre , Producto = B.cDesTipCre, SaldoVigente = sum(A.nSaldoVig) , SaldoVencido = sum(A.nSaldoVen),
		RatioMora = ((sum(A.nSaldoVen) + sum(A.nSaldoJud)) / sum(A.nSaldoCapi)) * 100
FROM #KPYMCreConven	A
	INNER JOIN [KPYTSUBTIPCRE] B
		ON A.cCodTipCre = B.cCodTipCre AND A.cCodProduc = B.cCodProduc 
		AND A.cCodSubPro = B.cCodSubPro and B.lEstado = '1'			
WHERE A.cCodTipCre = '12' AND A.nSaldoCapi > 0
GROUP BY A.cCodTipCre,B.cDesTipCre


SELECT * FROM #KPYMCreConven


*/

-- TOTAL x producto
		
SELECT	CodTipCre = ISNULL(A.cCodTipCre,'TO') , Producto = ISNULL(B.cDesTipCre,'TOTAL'), NumeroCuentas = COUNT(DISTINCT cCodCtaCre),
		SaldoCapital = SUM(A.nSaldoCapi) , SaldoVigente = SUM(A.nSaldoVig), 
		SaldoVencido = SUM(A.nSaldoVen), SaldoJudicial = SUM(A.nSaldoJud), SaldoRefinanciado = SUM(A.nSaldoRef),
		RatioMora = ((sum(A.nSaldoVen) + sum(A.nSaldoJud)) / sum(A.nSaldoCapi)) * 100
FROM #KPYMCreConven	A
	INNER JOIN [KPYTSUBTIPCRE] B
		ON A.cCodTipCre = B.cCodTipCre AND A.cCodProduc = B.cCodProduc 
					AND A.cCodSubPro = B.cCodSubPro and B.lEstado = '1'			
WHERE A.cCodTipCre in ('02','03','12','13') AND A.nSaldoCapi > 0
--GROUP BY  A.cCodTipCre,B.cDesTipCre
GROUP BY GROUPING SETS((A.cCodTipCre, B.cDesTipCre),())	

	-- TOTAL 

/*		
Select
			--	A.cCodTipCre 
		   -- , Producto = B.cDesTipCre
              SaldoCapital = sum(A.nSaldoCapi) 
			, SaldoVigente = sum(A.nSaldoVig)
			, SaldoVencido = sum(A.nSaldoVen)
			, SaldoJudicial = sum(A.nSaldoJud)
			, SaldoRefinanciado = sum(A.nSaldoRef)
			, RatioMora = ((sum(A.nSaldoVen) + sum(A.nSaldoJud)) / sum(A.nSaldoCapi)) * 100
		From #KPYMCreConven	A
			INNER JOIN [KPYTSUBTIPCRE] B
				ON A.cCodTipCre = B.cCodTipCre AND A.cCodProduc = B.cCodProduc 
					AND A.cCodSubPro = B.cCodSubPro and B.lEstado = '1'			
		Where A.cCodTipCre in ('02','03','12','13') AND A.nSaldoCapi > 0
		-- Group By  A.cCodTipCre,B.cDesTipCre

*/
	----------------------------------------------------------------------------------

	/*

	DROP TABLE #KPYMCreConven
	DROP TABLE #KPYMCreConven01

	*/

	-------------------------------------------------------------------------------------

SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio01 MONEY
SET @nTipCambio01 = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE left(cast(dFecTipCam as date),10) ='2016-07-01')		
	
-- Select @fecactual, @nTipCambio			
-- Select @nTipCambio, @fecactual
-- DATOS DE CREDITOS CONVENCIONALES				
-- Drop table #KPYMCreConven


SELECT  A.cCodCtaCre, B.cCodCliente,A.cEstCreCon,A.cCodRefina
		,MontoDesembolsoenSoles = 
			CASE A.cCodTipMon
			WHEN '1' THEN A.nMonCapDes
			WHEN '2' THEN @nTipCambio01 * A.nMonCapDes
			END,	
		nSaldoCapi = (CASE WHEN A.cEstCreCon IN ('F', 'H')
						THEN (A.nMonCapDes - A.nMonCapPag) * CASE WHEN A.cCodTipMon = '2' 
						THEN @nTipCambio01 ELSE 1 END
					  ELSE 0 END),
		nSaldoVig = (CASE WHEN A.cEstCreCon = 'F' AND A.cCodRefina = 'N'
						THEN A.nMonSalNor * CASE WHEN A.cCodTipMon = '2' 
						THEN @nTipCambio01 ELSE 1 END
			         ELSE 0 END),
		nSaldoVen = (CASE WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0
						THEN A.nMonSalVen * CASE WHEN A.cCodTipMon = '2' 
						THEN @nTipCambio01 ElSE 1 END
		  			ELSE 0 END),
		nSaldoJud = (CASE WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * CASE WHEN A.cCodTipMon = '2'
						THEN @nTipCambio01 ELSE 1 END
					  ELSE 0 END),
		nSaldoRef = (CASE WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 AND A.cCodRefina = 'S'
						THEN A.nMonSalNor	* CASE WHEN A.cCodTipMon = '2' 
						THEN @nTipCambio01 ELSE 1 END
					  ELSE 0 END),
		cCodModCre = 'KPY' ,A.cCodTipCre, A.cCodProduc, A.cCodSubPro ,FechaDesembolso = left(cast(A.dFecDesCre as date),10) 
		,PlazoCuotaEnDias = A.nNumDiaApr,CuotasAprobadas = A.nNumCuoApr,DiasGracia = A.nNumDiaGra
		,PlazoTotalEnDias = ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra)	
INTO #KPYMCreConven01
FROM KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')	
				
			--Select * from #KPYMCreConven		-- drop table #KPYMCreConven
UNION ALL		
			
			-- BASE DE DATOS DE CREDITOS PRENDARIOS
SELECT  A.cCodCtaKpr, B.cCodCliente, A.cCodEstKpr, cCodRefina = ''					
		,MontoDesembolsoenSoles = 
			CASE A.cCodTipMon
			WHEN '1' THEN A.nMonNetKpr
			WHEN '2' THEN @nTipCambio01 * A.nMonNetKpr
			END,	
		nSaldoCapi = (nMonSalAct * CASE WHEN cCodTipMon = '2' THEN  @nTipCambio01 ELSE 1 END),
		nSaldoVig = (CASE WHEN nDiaAtrCre <= 30
						  THEN nMonSalAct * CASE WHEN cCodTipMon = '2' 
						  THEN  @nTipCambio01 ELSE 1 END
					  ELSE 0 END),
		nSaldoVen = (CASE WHEN nDiaAtrCre > 30
						  THEN nMonSalAct * CASE WHEN cCodTipMon = '2' 
						  THEN @nTipCambio01 ELSE 1 END
						  ELSE 0 END),
		nSaldoJud = 0, nSaldoRef = 0, cCodModCre = 'KPR' ,cCodTipCre='03', cCodProduc='13', cCodSubPro='16'							
		,FechaDesembolso = left(cast(A.dFecCreKpr as date),10) ,PlazoCuotaEnDias = A.nDiaPlaKpr ,CuotasAprobadas = A.nNumRenKpr
		,DiasGracia = 0,PlazoTotalEnDias = (A.nDiaPlaKpr * A.nNumRenKpr) 				
FROM KPRMCrePrenda A				
	INNER JOIN GENMCreCli B
		ON A.cCodCtaKpr = B.cCodCtaCre
WHERE	A.cCodEstKpr IN ('A','D','G','H','R')										

			
			
CREATE NONCLUSTERED INDEX #KPYMCreConven01_cCodCtaCre_IXN ON #KPYMCreConven01(cCodCtaCre)	
CREATE NONCLUSTERED INDEX #KPYMCreConven01_cCodCliente_IXN ON #KPYMCreConven01(cCodCliente)	


SELECT		CodTipCre = ISNULL(cCodTipCre,'TO') ,
			NumeroCuentas = COUNT(DISTINCT cCodCtaCre), SaldoCapi =	SUM(nSaldoCapi), SaldoVig = SUM(nSaldoVig), 
			SaldoVen = SUM(nSaldoVen), SaldoJud = SUM(nSaldoJud), SaldoRef = SUM(nSaldoRef),
			RatioMora = ((sum(nSaldoVen) + sum(nSaldoJud)) / sum(nSaldoCapi)) * 100
FROM #KPYMCreConven01
WHERE nSaldoCapi > 0
GROUP BY GROUPING SETS((cCodTipCre),())	


/*

	DROP TABLE #KPYMCreConven
	DROP TABLE #KPYMCreConven01

*/