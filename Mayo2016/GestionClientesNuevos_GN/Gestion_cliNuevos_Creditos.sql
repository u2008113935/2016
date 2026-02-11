
SET LANGUAGE SPANISH;

CREATE TABLE #Fechas (Id INT, FechaIni DATETIME, FechaFin DATETIME)

/*
	DROP TABLE #Fechas
	SELECT * FROM #Fechas
*/

INSERT INTO #Fechas VALUES (1,'20160101','20160131')
INSERT INTO #Fechas VALUES (2,'20160201','20160229')
INSERT INTO #Fechas VALUES (3,'20160301','20160331')
INSERT INTO #Fechas VALUES (4,'20160401','20160430')



SELECT  TOP 1
		DFECPROCES = LEFT(CAST(H.DFECPROCES AS DATE),10),
		Anio = YEAR(H.DFECPROCES), Mes = MONTH (H.DFECPROCES), NombreMes = DATENAME(MONTH, H.DFECPROCES), 
		H.ccodctacre, B.cCodCliente, H.ccodusuana, H.cCodOficin, FechaDesembolso02 =  LEFT(CAST(H.dFecDesCre AS DATE),10),
	    SaldoCapital = ((CASE 
							WHEN H.cEstCreCon IN ('F', 'H') THEN H.nmonsalcap * 
								CASE 
									WHEN H.cCodTipMon = '2' THEN H.nTipCamFij
								ELSE 1 
								END
							ELSE 0 
							END)),
		SaldoVencido = ((CASE 
							WHEN H.CESTCRECON = 'F' AND H.nMonSalVen > 0 THEN H.nMonSalVen * 
								CASE 
									WHEN H.cCodTipMon = '2' THEN H.nTipCamFij 
								ElSE 1
								END
							ELSE 0 
						END)),
		SaldoJudicial = ((CASE 
							WHEN H.CESTCRECON = 'H' THEN H.nMonSalVen * 
								CASE 
									WHEN H.cCodTipMon = '2' THEN H.nTipCamFij 
								ELSE 1
								END
							ELSE 0 
						END))		
INTO #curSaldoCart
--SELECT TOP 5 H.*
FROM KPYHSALCARTOT H	
	INNER JOIN GENMCRECLI B
		ON H.CCODCTACRE = B.CCODCTACRE
WHERE	H.DFECPROCES = '20160131' AND H.CESTCRECON IN ('F','H') 		
ORDER BY YEAR(H.DFECPROCES)


DELETE FROM #curSaldoCart

-- DROP TABLE #curSaldoCart

--------------------------------------------------------------------------------------------------------


DECLARE @dFecha DATETIME
			
DECLARE cCursor70 CURSOR FOR	

	SELECT FechaFin FROM #Fechas ORDER BY Id

OPEN cCursor70
FETCH cCursor70 INTO @dFecha
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #curSaldoCart

	SELECT  
				DFECPROCES = LEFT(CAST(H.DFECPROCES AS DATE),10),
				Anio = YEAR(H.DFECPROCES), Mes = MONTH (H.DFECPROCES), NombreMes = DATENAME(MONTH, H.DFECPROCES), 
				H.ccodctacre, B.cCodCliente, H.ccodusuana, H.cCodOficin, FechaDesembolso00 =  LEFT(CAST(H.dFecDesCre AS DATE),10),
				SaldoCapital = ((CASE 
									WHEN H.cEstCreCon IN ('F', 'H') THEN H.nmonsalcap * 
										CASE 
											WHEN H.cCodTipMon = '2' THEN H.nTipCamFij
										ELSE 1 
										END
									ELSE 0 
									END)),
				SaldoVencido = ((CASE 
									WHEN H.CESTCRECON = 'F' AND H.nMonSalVen > 0 THEN H.nMonSalVen * 
										CASE 
											WHEN H.cCodTipMon = '2' THEN H.nTipCamFij 
										ElSE 1
										END
									ELSE 0 
								END)),
				SaldoJudicial = ((CASE 
									WHEN H.CESTCRECON = 'H' THEN H.nMonSalVen * 
										CASE 
											WHEN H.cCodTipMon = '2' THEN H.nTipCamFij 
										ELSE 1
										END
									ELSE 0 
								END))					
		FROM KPYHSALCARTOT H	
			INNER JOIN GENMCRECLI B
				ON H.CCODCTACRE = B.CCODCTACRE			
		WHERE	H.DFECPROCES = @dFecha AND H.CESTCRECON IN ('F','H')	
		ORDER BY YEAR(H.DFECPROCES)		
													
				
FETCH cCursor70 INTO @dFecha
END
CLOSE cCursor70
DEALLOCATE cCursor70	

---------------------------------------------------------------------------------------------------------

SELECT  CarteraColocaciones = SUM(SaldoCapital), CarteraAtrasada = SUM(SaldoVencido + SaldoJudicial), 
		NroClientes = COUNT(DISTINCT cCodCliente)		
FROM  #curSaldoCart
WHERE Mes = 1 AND SaldoCapital > 0 --AND cCodOficin IN ('002','001')


SELECT * FROM #curSaldoCart WHERE SaldoCapital > 0 AND cCodOficin = '002'

-- DROP TABLE #curSaldoCart

---------------------------------------------------------------------------------------------------------

DECLARE --@x_cCodUsuAna CHAR(6) = '',
		@x_dFecIniPro DATETIME = '20160101',
		@x_dFecFin DATETIME = '20160430'


SELECT      A.cCodOficin, A.cCodUsuAna, A.cCodCtaCre, A.cCodtipMon, A.cCodConven,
            B.cCodCliente, A.cCodTipCre, A.dFecDesCre, A.nMonCapDes, A.cIndNueRep, cIndNueRepCre = A.cIndNueRep, 
			UltimoCargo		= X.cDesCarPer, Categoria = ISNULL(D.cDesClaSub,'NO INDICA')
INTO #CurNueRep -- DROP TABLE #CurNueRep
FROM KPYMCreConven A WITH (NOLOCK)
	INNER JOIN GENMCreCli B WITH (NOLOCK)
		ON A.cCodCtaCre = B.cCodCtaCre
	INNER JOIN sipmpersonal P
		ON P.cCodPerson = A.cCodUsuAna
	INNER JOIN SIPTCARGOPER X
		ON X.cCodGruPer = P.cCodGruPer 	
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	AND C.cCodPeriodo = '2016/03'
			AND C.cCodSituac = 'A'										
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	8	
WHERE A.DFECDESCRE BETWEEN @x_dFecIniPro AND @x_dFecFin


UPDATE #CurNueRep
SET cIndNueRep = 'N'
WHERE cIndNueRep = 'P'
 

SELECT B.cCodCliente, cNumCreVig = COUNT(*)
INTO #curCliNueExp -- DROP TABLE #curCliNueExp
FROM #CurNueRep A
	INNER JOIN GENMCrecli B WITH (NOLOCK)
		ON A.cCodCliente = B.cCodCliente
    INNER JOIN KPYMCRECONVEN C WITH (NOLOCK)
		ON B.cCodCtaCre = C.cCodCtaCre
             AND cEstCreCon IN ('F','H','I')
GROUP BY B.cCodCliente
HAVING COUNT(*) > 1
 
-- SELECT * FROM #curCliNueExp

SELECT B.cCodCliente, dFecUltCre = MAX(dFecCulCre)
INTO #curCliNue -- DROP TABLE #curCliNue
FROM #CurNueRep A
	INNER JOIN GENMCrecli B WITH (NOLOCK)
		ON A.cCodCliente = B.cCodCliente
    INNER JOIN KPYMCRECONVEN C WITH (NOLOCK)
        ON B.cCodCtaCre = C.cCodCtaCre AND cEstCreCon = 'G'
    LEFT JOIN #curCliNueExp D
        ON A.cCodCliente = D.cCodCliente
WHERE D.cCodCliente IS NULL
GROUP BY B.cCodCliente, A.dFecDesCre
HAVING DATEDIFF(DAY,MAX(dFecCulCre),A.dFecDesCre) > 365
      

UPDATE #CurNueRep
SET cIndNueRep = 'N'
FROM #CurNueRep A
	INNER JOIN #curCliNue B
		ON A.cCodCliente = B.cCodCliente
 
-- SELECT * FROM #curCliNue


DECLARE @nValorUIT NUMERIC(14,4)
SET @nValorUIT = 3950 
/*
SELECT      @nValorUIT = CAST(cValVarApl AS NUMERIC(9,4))
FROM ADMMVariable
            WHERE cNomVarApl = 'gnValorUIT'
                  AND cCodOficin = '001' 
*/

DECLARE @x_nTipCamFij NUMERIC(14,4)
SET @x_nTipCamFij = 3.2730
/*
SELECT @x_nTipCamFij= cValVarApl 
FROM admmvariable 
WHERE cNomVarApl = 'GNTIPCAMFIJ'
      AND ccodigoapl = 'ADM'
      AND ccodOficin = '002'
*/
      
UPDATE A
      SET cIndNueRep = 'R'
      FROM #CurNueRep A 
            LEFT JOIN KPYMConvenios B
                  ON    A.cCodConven = B.cCodConven
                        AND B.cCodTipGru = 'A'
                        AND B.cCodEstCon = 'A'
      WHERE A.cCodTipCre = '01'
            AND B.cCodConven IS NULL     
            AND (A.nMonCapDes * CASE WHEN A.cCodTipMon = '1' then 1 else @x_nTipCamFij END) < 10 * @nValorUIT          
 
 
SELECT   A.cCodCtaCre, d.ccodoficin, cdesoficin, Categoria, cCodUsuAna,
         year(dfecdescre)as año  ,month(dfecdescre) as mes ,
         (case when cIndNueRep = 'N' AND cIndNueRepCre = 'n' then 1 else 0 end) as totnue,
         (case when cIndNueRep = 'N' AND cIndNueRepCre = 'p' then 1 else 0 end) as totpre,
         (case when cIndNueRep = 'N' AND cIndNueRepCre = 'r' then 1 else 0 end) as totrep,
         (case when cIndNueRep = 'R' AND cIndNueRepCre = 'N' then 1 else 0 end) as RepNue
INTO #curTotalClientes -- DROP TABLE #curTotalClientes
--SELECT TOP 1 * 
FROM #CurNueRep A
	INNER JOIN CMACHYOCLI_MANIANA..CLIMClientes B
		ON A.cCodCliente = B.cCodCliente
    INNER JOIN GENTMoneda C
        ON A.cCodTipMon = C.cCodTipMon     
    INNER JOIN GENTOficinas d
        ON a.cCodOficin = d.cCodOficin
--GROUP BY d.ccodoficin,cdesoficin,Categoria,cCodUsuAna,year(dfecdescre),month(dfecdescre)
ORDER BY d.ccodoficin,cdesoficin,Categoria,cCodUsuAna,year(dfecdescre),month(dfecdescre)
 

-- VALIDANDO

-- (1,992 row(s) affected)



SELECT * FROM #curTotalClientes
WHERE ccodoficin = '002' --AND mes = 1
ORDER BY mes

-- DESEMBOLSO


SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-04-01'

-- DROP TABLE #curTipoCambio

CREATE TABLE #curTipoCambio (Id INT, TipoCambio DECIMAL (14,4) ,Anio INT, Mes INT, FechaIni DATETIME, FechaFin DATETIME)

INSERT INTO #curTipoCambio VALUES (1, 3.4110, 2016, 1,'20160101','20160131')
INSERT INTO #curTipoCambio VALUES (2, 3.4700, 2016, 2,'20160201','20160229')
INSERT INTO #curTipoCambio VALUES (3, 3.5240, 2016, 3,'20160301','20160331')
INSERT INTO #curTipoCambio VALUES (4, 3.3260, 2016, 4,'20160401','20160430')


SELECT * FROM #curTipoCambio


SELECT  TOP 1
		Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE),
		CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes,
		Moneda = CASE CRE.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END, 
		TipoCambio = 3.4110, 
		MontoDesembolsoSoles =	CASE CRE.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN 3.4110 * CRE.nMonCapDes
									END,
		FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10), 	
		CodigoAsesor		=	CRE.cCodUsuAna , CRE.cCodOficin	
INTO #curDesembolsos
FROM [KPYMCRECONVEN] CRE 		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
WHERE CRE.dFecDesCre >= '20160101' AND CRE.dFecDesCre <= '20160131'

DELETE FROM #curDesembolsos

DROP TABLE #curDesembolsos


----------------------------------------------------------------------------------

DECLARE @TipCambio DECIMAL (14,4) , @Mes INT, @FechaIni DATETIME, @FechaFin DATETIME
			
DECLARE cCursor70 CURSOR FOR	

	SELECT TipoCambio, FechaIni, FechaFin FROM #curTipoCambio ORDER BY Id	
	
OPEN cCursor70
FETCH cCursor70 INTO @TipCambio ,  @FechaIni , @FechaFin
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #curDesembolsos
	SELECT  
		Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE),
		CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes,
		Moneda = CASE CRE.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END, 
		TipoCambio = @TipCambio,
		MontoDesembolsoSoles =	CASE CRE.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @TipCambio * CRE.nMonCapDes
									END,
		FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10),
		CodigoAsesor		=	CRE.cCodUsuAna , CRE.cCodOficin	 			
	FROM [KPYMCRECONVEN] CRE 		
		INNER JOIN [GENMCRECLI] CLI 
			ON CLI.cCodCtaCre = CRE.cCodCtaCre
	WHERE CRE.dFecDesCre >= @FechaIni AND CRE.dFecDesCre <= @FechaFin
																	
				
FETCH cCursor70 INTO @TipCambio ,  @FechaIni , @FechaFin
END
CLOSE cCursor70
DEALLOCATE cCursor70	

---------------------------------------------------------------------------------------------------------

SELECT * FROM #curDesembolsos
WHERE Mes = 1


SELECT SUM(MontoDesembolsoSoles)
FROM #curDesembolsos
WHERE Mes = 3
 

-------------------------------------

-- DESEMBOLSOS

SELECT 	B.Anio, B.Mes, B.CodigoCredito, B.MontoDesembolso, B.Moneda, B.TipoCambio, B.MontoDesembolsoSoles, B.FechaDesembolso, 
		TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre, 
		SubProductoCrediticio = STC.cDesSubcRE,
		B.CodigoAsesor, NombreAsesor	=	SP.cNomPerson , CodOfic = B.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona	
FROM #curDesembolsos B
	INNER JOIN KPYMCRECONVEN C
		ON C.cCodCtaCre = B.CodigoCredito
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON C.cCodTipCre = STC.cCodTipCre AND C.cCodProduc = STC.cCodProduc 
			AND C.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = C.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = C.cCodUsuAna	
ORDER BY B.Mes


-- (94,737 row(s) affected)


-- TOTAL CLIENTES

SELECT	A.año, A.mes, A.cCodCtaCre, TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, 
		ProductoCrediticio = STC.cDesProCre, SubProductoCrediticio = STC.cDesSubcRE,
		A.ccodoficin, A.cdesoficin, A.Categoria, A.cCodUsuAna, A.totnue, A.totpre, A.totrep, A.RepNue

FROM #curTotalClientes A
	INNER JOIN KPYMCRECONVEN C
		ON C.cCodCtaCre = A.cCodCtaCre
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON C.cCodTipCre = STC.cCodTipCre AND C.cCodProduc = STC.cCodProduc 
			AND C.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
ORDER BY A.mes, A.cCodCtaCre

-- (94,737 row(s) affected)


-- SALDO CARTERA

SELECT * FROM #curSaldoCart A

-- (1,015,323 row(s) affected)

SELECT  A.DFECPROCES, A.Anio, MesA = A.Mes, A.NombreMes, A.ccodctacre, A.cCodCliente, 
		A.FechaDesembolso02, A.SaldoCapital, A.SaldoVencido, A.SaldoJudicial,
		TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre, 
		SubProductoCrediticio = STC.cDesSubcRE,
		CodAsesor = A.ccodusuana,  NombreAsesor	=	SP.cNomPerson , A.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona	
FROM #curSaldoCart A
	INNER JOIN KPYMCRECONVEN C
		ON C.cCodCtaCre = A.ccodctacre
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON C.cCodTipCre = STC.cCodTipCre AND C.cCodProduc = STC.cCodProduc 
			AND C.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = C.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = C.cCodUsuAna	


CREATE NONCLUSTERED INDEX #curSaldoCart_ccodctacre_IXN ON #curSaldoCart(ccodctacre)
CREATE NONCLUSTERED INDEX #curTotalClientes_cCodCtaCre_IXN ON #curTotalClientes(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curDesembolsos_CodigoCredito_IXN ON #curDesembolsos(CodigoCredito)



-------------------------------------

/* 

	DROP TABLE #Fechas
	DROP TABLE #curSaldoCart
	DROP TABLE #CurNueRep	
	DROP TABLE #curCliNue
	DROP TABLE #curCliNueExp
	DROP TABLE #curTotalClientes
	DROP TABLE #curTipoCambio
	DROP TABLE #curDesembolsos

*/