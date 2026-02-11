

/*
	Se solicita información sobre N° de desembolsos diarios por asesor y agencia, montos desembolsados y amortizaciones. 
	Periodo 2015 a la fecha.

*/

SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = 1 

SELECT  		
	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), Dia = DAY(CRE.DFECDESCRE)
	,NombreMes =DATENAME(MONTH, CRE.DFECDESCRE)	
	,CodigoCliente = CLI.cCodCliente, CodigoCredito = CRE.cCodCtaCre, CRE.cCodTipMon				
	,MontoDesemb = 				
			CASE cre.cCodTipMon
				WHEN '1' THEN CRE.nMonCapDes  
				WHEN '2' THEN CRE.nMonCapDes * @nTipCamb
			 END, 				 			 	 
	FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10),
	FechaCancelacion = ISNULL(LEFT(CAST(CRE.dFecCulCre AS DATE),10),''),
	Estado = CRE.cEstCreCon , cCodModCre = 'KPY', CRE.cCodOficin, CodigoAsesor = CRE.cCodUsuAna
--INTO #curTab01			
FROM [KPYMCRECONVEN] CRE
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre										
WHERE CRE.cEstCreCon IN ('F','H','G','I')					
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2015-01-01'
	AND CRE.cCodUsuAna IN ('KCAROE','JROMER')				
		

/*
	SELECT * FROM #curTab01	
	ORDER BY Anio,Mes, Dia

	SELECT * FROM sipmpersonal WHERE cNomPerson LIKE '%Caro%Katty%'
	SELECT * FROM sipmpersonal WHERE cNomPerson LIKE '%Romero%Jorge%'

	SELECT * FROM sipmpersonal WHERE cNomPerson LIKE '%MUNI%ISAB%'


	SELECT NroDesembolso = COUNT(CodigoCredito)
	FROM #curTab01
	WHERE Anio = 2016 AND Mes = 3

	DROP TABLE #curTab01

*/

ALTER TABLE #curTab01
ADD nTipCambio MONEY, dFecTipCam CHAR(7)

--Drop column nTipCambio , dFecTipCam 
------------------------------------------------------

-- Drop table #tc
SELECT * INTO #tc FROM (
SELECT dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) >='2015-01'
	AND LEFT(CAST(dFecTipCam AS DATE),7) <='2016-04' 
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 
) AS tmp

/*
	SELECT * FROM #tc
	SELECT * FROM #curTab01
	ORDER BY Anio, Mes
*/
			
CREATE NONCLUSTERED INDEX #curTab01_CodigoCredito_IXN ON #curTab01 (CodigoCredito)

---------------------------------------------------------------------------------------------
DECLARE @ccodcred VARCHAR(18), @nTipCambio MONEY, @dFecTipCam CHAR(7), @fecdes CHAR(7)
--Set @ccodcred = '107007101005311781'			
DECLARE cTC11 CURSOR FOR	
	SELECT DISTINCT CodigoCredito FROM #curTab01 			
OPEN cTC11
FETCH cTC11 into @ccodcred
WHILE (@@FETCH_STATUS=0)
BEGIN	
						
	SET @fecdes = (SELECT RTRIM(left(cast(FechaDesembolso AS DATE),7)) 
					FROM #curTab01 	
					WHERE CodigoCredito = @ccodcred)			

	SET @nTipCambio = (SELECT RTRIM(nTipCambio) FROM #tc 
						WHERE dFecTipCam = @fecdes)

	SET @dFecTipCam = (SELECT RTRIM(dFecTipCam) FROM #tc 
						WHERE dFecTipCam = @fecdes)				
								
	UPDATE #curTab01
	SET nTipCambio = @nTipCambio, dFecTipCam = @dFecTipCam
	WHERE CodigoCredito = @ccodcred																	
				
FETCH cTC11 INTO @ccodcred
END
CLOSE cTC11
DEALLOCATE cTC11	
			
------------------------------------------------------------

SELECT	A.Anio, A.Mes, A.Dia ,A.NombreMes, A.CodigoCliente, A.CodigoCredito,
		A.MontoDesemb,  A.nTipCambio,	A.dFecTipCam,
		MontoDesembolsadoSoles =	
			CASE 
				WHEN A.cCodTipMon = '1' THEN A.MontoDesemb
				WHEN A.cCodTipMon = '2' THEN A.MontoDesemb * A.nTipCambio
			END,
		A.FechaDesembolso,	A.FechaCancelacion,	CodigoAsesor,		 
		A.cCodOficin		
INTO #curTab02 
FROM #curTab01 A
ORDER BY A.Anio, A.Mes, A.Dia



/*

SELECT *
FROM #curTab02
ORDER BY Anio, Mes, Dia

SELECT Mes, NroDesembolso = COUNT(CodigoCredito)
FROM #curTab02
WHERE Anio = 2015 --AND Mes IN 3
GROUP BY Mes
--ORDER BY Anio, Mes, Dia

*/

SELECT  Anio =  ISNULL(Anio,'9999'), Mes = ISNULL(Mes,'99'), Dia = ISNULL(Dia, 99), cCodOficin = ISNULL(cCodOficin,999), 
		CodigoAsesor = ISNULL(CodigoAsesor,'ZZ99ZZ'), MontoDesembolso = SUM(MontoDesemb), NroDesembolso = COUNT(CodigoCredito),
		NroClientes = COUNT(DISTINCT CodigoCliente)
INTO #curTab03
FROM #curTab02
--WHERE Anio = 2015 AND Mes = 1
GROUP BY GROUPING SETS  ((Anio, Mes, Dia, cCodOficin, CodigoAsesor),(Anio,Mes),())
ORDER BY Anio, Mes, Dia


/*
SELECT A.* 
FROM #curTab03 A
ORDER BY Anio, Mes, Dia, cCodOficin
*/

SELECT  A.Anio, A.Mes, A.Dia, Oficina = ISNULL(A.cCodOficin + ' - ' + O.cDesOficin, '999 - ZZZZ' ),
		A.CodigoAsesor, NombreAsesor = ISNULL(P.cNomPerson,'ZZZZZZZ'), Cargo = B.cDesCarPer,
		A.MontoDesembolso, A.NroDesembolso, A.NroClientes		
INTO #curTabMontoDesembolsado
FROM #curTab03 A
	LEFT JOIN GENTOficinas O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'
	LEFT JOIN [sipmpersonal] P 
		ON P.cCodPerson = A.CodigoAsesor	
	LEFT JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = P.cCodAreaCmac
	LEFT JOIN SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer				
ORDER BY A.Anio, A.Mes, A.Dia, A.cCodOficin

-- (202,298 row(s) affected)

SELECT * FROM #curTabMontoDesembolsado




/*
	
	DROP TABLE #tc
	DROP TABLE #curTab03
	DROP TABLE #curTab01
	DROP TABLE #curTab02

*/


-- SALDOS POR AÑO

SELECT TOP 1
	   Anio= YEAR(A.dFecProces), Mes = MONTH (A.dFecProces), Dia = DAY(A.dFecProces), A.ccodctacre, B.cCodCliente,
	   SaldoCapital = ((CASE 
							WHEN A.cEstCreCon IN ('F', 'H') THEN A.nmonsalcap * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN A.nTipCamFij
								ELSE 1 
								END
							ELSE 0 
							END)),
		SaldoVencido = ((CASE 
							WHEN A.CESTCRECON = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN A.nTipCamFij 
								ElSE 1
								END
							ELSE 0 
						END)),
		SaldoJudicial = ((CASE 
							WHEN A.CESTCRECON = 'H' THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN A.nTipCamFij 
								ELSE 1
								END
							ELSE 0 
						END)),		
		A.cEstCreCon, A.ccodusuana, A.cCodOficin --, FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10)
INTO #curSal00
--SELECT TOP 20 * 
FROM KPYHSALCARTOT A 
	INNER JOIN GENMCRECLI B
		ON A.CCODCTACRE = B.CCODCTACRE		
WHERE   --A.dFecDesCre >= '20150101' AND A.dFecDesCre <= '20150131'
		A.dFecProces = '2015-01-31'
		AND A.cEstCreCon IN ('F','H') 
		--AND A.cCodUsuAna IN ('KCAROE','JROMER')	
ORDER BY YEAR(A.DFECPROCES)

/*
	SELECT *
	FROM #curSal00
	WHERE ccodusuana = 'KCAROE'
	ORDER BY Anio, Mes
*/

DELETE FROM #curSal00

-- 219
--	109
--	110

/*
	
	DELETE FROM #curSal00
	DROP TABLE #curSal00

*/
-------------------------------------------------------------------

CREATE TABLE #curFechaCierre (Id INT, FecCierre DATE)

INSERT INTO #curFechaCierre VALUES 
(1, '20150131'),
(2, '20150228'),
(3, '20150331'),
(4, '20150430'),
(5, '20150531'),
(6, '20150630'),
(7, '20150731'),
(8, '20150831'),
(9, '20150930'),
(10,'20151031'),
(11,'20151130'),
(12,'20151231'),
(13,'20160131'),
(14,'20160229'),
(15,'20160331'),
(16,'20160430')

-- SELECT * FROM #curFechaCierre

-- DROP TABLE #curFechaCierre

-- SELECT * FROM #curSal00

-------------------------------------------------------------------

DECLARE @dFecCierre DATE
		
DECLARE cCursor11 CURSOR FOR	

	SELECT FecCierre FROM #curFechaCierre ORDER BY Id

OPEN cCursor11
FETCH cCursor11 INTO @dFecCierre
WHILE (@@FETCH_STATUS=0)
BEGIN	
			
	INSERT INTO #curSal00 		
	SELECT Anio= YEAR(A.dFecProces), Mes = MONTH (A.dFecProces), Dia = DAY(A.dFecProces), A.ccodctacre, B.cCodCliente,
		   SaldoCapital = ((CASE 
								WHEN A.cEstCreCon IN ('F', 'H') THEN A.nmonsalcap * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN A.nTipCamFij
									ELSE 1 
									END
								ELSE 0 
								END)),
			SaldoVencido = ((CASE 
								WHEN A.CESTCRECON = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN A.nTipCamFij 
									ElSE 1
									END
								ELSE 0 
							END)),
			SaldoJudicial = ((CASE 
								WHEN A.CESTCRECON = 'H' THEN A.nMonSalVen * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN A.nTipCamFij 
									ELSE 1
									END
								ELSE 0 
							END)),		
			A.cEstCreCon, A.ccodusuana, A.cCodOficin --, FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10)	
	FROM KPYHSALCARTOT A
		INNER JOIN GENMCRECLI B
			ON A.CCODCTACRE = B.CCODCTACRE		
	WHERE   A.DFECPROCES = @dFecCierre AND A.cEstCreCon IN ('F','H') AND A.cCodUsuAna IN ('KCAROE','JROMER')	
												
				
FETCH cCursor11 INTO @dFecCierre
END
CLOSE cCursor11
DEALLOCATE cCursor11	
			
------------------------------------------------------------

SELECT * FROM #curSal00
ORDER BY Anio, Mes


CREATE NONCLUSTERED INDEX #curSal00_ccodctacre_IXN ON #curSal00(ccodctacre)
CREATE NONCLUSTERED INDEX #curSal00_cCodCliente_IXN ON #curSal00(cCodCliente)



/*

SELECT * FROM #curSal00

SELECT COUNT(ccodctacre) FROM #curSal00
WHERE FechaDesembolso >= '2016-03-01' 
	 AND FechaDesembolso <= '2016-03-31' 


DROP TABLE #curSal00

*/

SELECT  Anio, Mes, cCodOficin, ccodusuana, 
		CarteraColocaciones = SUM(SaldoCapital), CarteraAtrasada = SUM(SaldoVencido + SaldoJudicial),		
		Mora =  SUM(SaldoVencido + SaldoJudicial) / SUM(SaldoCapital),
		NroClientes = COUNT(DISTINCT cCodCliente), Cuentas = COUNT(DISTINCT ccodctacre)		
FROM #curSal00
WHERE SaldoCapital > 0 -- AND Anio = 2016 AND Mes = 4 
GROUP BY GROUPING SETS  ((Anio, Mes, ccodusuana, cCodOficin),())
-- ORDER BY cCodOficin, ccodusuana
ORDER BY Anio, Mes
