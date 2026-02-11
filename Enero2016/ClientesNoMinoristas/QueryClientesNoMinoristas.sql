/*

Solicito la Data de todos los clientes no minoristas

Datos que requerimos:
1.Nombre del cliente
2.Monto
3.Moneda 
4.Fecha de desembolso
5.Destino del crédito
6.CIIU
7.Agencia

*/


SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
	SELECT --dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)),
		nTipCambio = nTipCamFij
	FROM GENTTipCambio
	WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-01-01')

SELECT 	
	Anio = YEAR(A.DFECDESCRE),
	Mes  = MONTH(A.DFECDESCRE),
	NombreMes =	DATENAME(month, A.DFECDESCRE),	
	CodigoCliente		=	B.cCodCliente,	
	CodigoSBS			=	C.cCodSbs,
	NombreCliente		=	C.cNomCliente,
	CodigoSolicitud		=	A.cCodSolCre,																				
	CodigoCredito		=	A.cCodCtaCre,																				
	MontoDesembolso		=   A.nMonCapDes,
	TipoMoneda =
		CASE A.cCodTipMon
			WHEN '1' THEN 'SOLES'
			WHEN '2' THEN 'DOLARES'
		END, 	
	MontoDesembolsadoSoles	= 
		CASE A.cCodTipMon
			WHEN '1' THEN A.nMonCapDes
			WHEN '2' THEN CAST (ROUND (A.nMonCapDes * @nTipCambio , 2) AS NUMERIC (14,2))
		END,							
	FechaDesembolso	= LEFT(CAST(A.dFecDesCre AS DATE),10),	  											 																														
	-- A.cEstCreCon,	
	nSaldoCapi = (CASE 
					WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
					  CASE 
						WHEN A.cCodTipMon = '2' THEN @nTipCambio 
					    ELSE 1 
					  END
					ELSE 0 
				  END),
	nSaldoVig = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.cCodRefina = 'N' THEN A.nMonSalNor * 
							CASE 
								WHEN A.cCodTipMon = '2' THEN @nTipCambio 
								ELSE 1 
							END
						ELSE 0 
					END),
	nSaldoVen = (CASE 
						WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
							CASE 
								WHEN A.cCodTipMon = '2' THEN @nTipCambio 
								ElSE 1
							END
						ELSE 0 
					 END),
	nSaldoJud = (CASE 
						WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * 
							CASE 
								WHEN A.cCodTipMon = '2' THEN @nTipCambio 
								ELSE 1
							END
						ELSE 0 
					 END),
	nSaldoRef = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 AND A.cCodRefina = 'S' THEN A.nMonSalNor	* 
							CASE 
								WHEN A.cCodTipMon = '2' THEN @nTipCambio 
								ELSE 1
							END
						ELSE 0 
					  END),
	A.cCodTipCre, 
	TipoCredito	= D.cDesTipCre, 	  
	SubTipoCredito	= D.cDesSubTip, 			 
	A.cCodProduc,
	ProductoCrediticio = D.cDesProCre,  			 
	A.cCodSubPro,
	SubProductoCrediticio = D.cDesSubcRE,
	PlazoInicial = A.nNumDiaApr,
	CuotasAprobadas = A.nNumCuoApr,
	DiasGracia = A.nNumDiaGra,
	FormaPago= ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra),			
	EstadoCredito	=  CASE A.cEstCreCon
						 WHEN 'G' THEN 'CANCELADO' 
						 ELSE H.cDesConCre
					   END,		
	DestinoCredito = ISNULL(I.cDescriDes,'NO REGISTRA'),
	CIUU = ISNULL(C.cCodCiiu,'9999'), 
	DetalleCIUU = ISNULL(cdesactivi,'OTRAS ACTIVIDADES NO ESPECIFICADAS'),
	Oficina = O.cDesOficin,	
	Zona = G.cDesZona
INTO #curListCredNoMino	
FROM [KPYMCRECONVEN] A 
	INNER JOIN [GENMCRECLI] B 
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] D
		ON D.cCodTipCre = A.cCodTipCre AND D.cCodProduc = A.cCodProduc 
			AND D.cCodSubPro = A.cCodSubPro AND D.lEstado = '1'
	INNER JOIN KPYTEstCreCon E 
		ON E.cEstCreCon = A.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] F
		ON F.cCodOficin = O.cCodOficin and F.lEstZonOfi = '1'
	INNER JOIN [GentZonas] G
		ON G.nCodZona = F.nCodZona		
	INNER JOIN [KPYTConCredit] H
		ON H.cCondicCon = B.cCondicCon			 														
	LEFT join KPYTDesCreCon I
		ON I.cCodDesCre = A.cCodDesCre	AND I.lConEstado = 1									
	INNER JOIN GENTCodCiiu L
		ON L.ccodciiu	=	C.ccodciiu	
WHERE A.cEstCreCon IN ('F','H','G','I')
	AND A.cCodTipCre IN ('05','06','07','08','09','10','11','12')	
ORDER BY A.dFecDesCre 

-- (1,221 row(s) affected)

CREATE NONCLUSTERED INDEX #curListCredNoMino_CodigoCliente_IXN ON #curListCredNoMino(CodigoCliente)
CREATE NONCLUSTERED INDEX #curListCredNoMino_CodigoSBS_IXN ON #curListCredNoMino(CodigoSBS)
CREATE NONCLUSTERED INDEX #curListCredNoMino_CodigoCredito_IXN ON #curListCredNoMino(CodigoCredito)

/*
	SELECT * FROM GENDCodCiiu
	SELECT * FROM GENTCodCiiu WHERE ccodciiu = '9999'

	SELECT cCodTipCre,cDesTipCre
	FROM KPYTSUBTIPCRE
	WHERE lEstado = '1'
	GROUP BY cCodTipCre,cDesTipCre
	ORDER BY cCodTipCre	
*/

/*

DROP TABLE #curListCredNoMino

SELECT *
FROM #curListCredNoMino

*/


SELECT	A.CCODSBS, A.CAPEPAT, A.CAPEMAT, A.CAPECAS,A.CPRINOM,A.CSEGNOM, A.CNUDOTR, A.CNUDOCI, A.NCANENT,
		A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4, A.CCLAFIN ,B.CCODEMP, B.CTIPCRE, 
		B.CCTACON, B.NSALDOS, B.CCALEMP, C.cCodIFI, C.cNomIFI
INTO #curListSbs
FROM CRICMACHYO_DIARIO.dbo.urirccmae A	
	INNER JOIN CRICMACHYO_DIARIO.dbo.urirccsal B	
		ON A.CCODSBS = B.CCODSBS
	inner join CRICMACHYO_DIARIO.dbo.URIRCCMIFI C	
		ON C.cCodIFI = B.cCodEmp and C.lConEstado = 1	
WHERE LEFT(B.Cctacon, 4) 
		in ('1411','1413', '1414','1415','1416','1421','1423','1424','1425','1426')					
		and A.CCODSBS in (SELECT DISTINCT (CodigoSBS) FROM #curListCredNoMino )								
ORDER BY A.CCODSBS

/*
	DROP TABLE #curListSbs

	SELECT * FROM #curListSbs	

*/

CREATE NONCLUSTERED INDEX #curListSbs_CCODSBS_IXN ON #curListSbs(CCODSBS)

--  DROP TABLE #curListSbs02
SELECT * INTO #curListSbs02 FROM 
		(SELECT TOP 1 CCODSBS, NCANENT, CCLAFIN, NPORCAL0,NPORCAL1,NPORCAL2,NPORCAL3,NPORCAL4, NSALDOS
		 FROM #curListSbs) AS tmp
DELETE FROM #curListSbs02


/*

SELECT  CCODSBS,CAPEPAT,CAPEMAT,CAPECAS,CPRINOM,CSEGNOM,CNUDOTR,CNUDOCI,NCANENT,NPORCAL0,NPORCAL1,
		NPORCAL2,NPORCAL3,NPORCAL4,CCLAFIN, NSALDOS,CCALEMP,cCodIFI,cNomIFI
FROM #curListSbs
WHERE CCODSBS = '0000249122'

SELECT  CCODSBS, NCANENT,NPORCAL0,NPORCAL1,NPORCAL2,NPORCAL3,NPORCAL4,CCLAFIN, SALDOS = SUM(NSALDOS)		
FROM #curListSbs
WHERE CCODSBS = '0000249122'
GROUP BY CCODSBS, NCANENT,NPORCAL0,NPORCAL1,NPORCAL2,NPORCAL3,NPORCAL4,CCLAFIN

*/

------------------------CURSOR SOLO UN CREDITO -----------------------------------
DECLARE @CCODSBS CHAR(10)			  		
			
DECLARE cCursor001 CURSOR FOR	
			
SELECT DISTINCT CCODSBS FROM #curListSbs

OPEN cCursor001
FETCH cCursor001 into @CCODSBS
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #curListSbs02					
	SELECT  CCODSBS, NCANENT, CCLAFIN, NPORCAL0,NPORCAL1,NPORCAL2,NPORCAL3,NPORCAL4, SALDOS = SUM(NSALDOS)		
	FROM #curListSbs
	WHERE CCODSBS = @CCODSBS --'0000249122'
	GROUP BY CCODSBS, NCANENT,NPORCAL0,NPORCAL1,NPORCAL2,NPORCAL3,NPORCAL4,CCLAFIN																		
				
FETCH cCursor001 INTO @CCODSBS
END
CLOSE cCursor001
DEALLOCATE cCursor001

-----------------------------------------------------------------------------
			
CREATE NONCLUSTERED INDEX #sbs02_#curListSbs02_IXN ON #curListSbs02(CCODSBS)

/*
SELECT * FROM  #curListSbs02
*/

SELECT  CCODSBS, NumeroEntidades = NCANENT,
		CalificacionSBS = 
			CASE CCLAFIN 
				WHEN '0' THEN 'NORMAL'
				WHEN '1' THEN 'CPP'
				WHEN '2' THEN 'DEFICIENTE'
				WHEN '3' THEN 'DUDOSO'
				WHEN '4' THEN 'PERDIDA'
				ELSE 'NO REGISTRA'
		END,
		NPORCAL0,NPORCAL1,NPORCAL2,NPORCAL3,NPORCAL4,NSALDOS 
INTO #curListSbs03
FROM  #curListSbs02

/*

SELECT *
FROM #curListSbs03

DROP TABLE #curListCredNoMino02

*/

SELECT  A.*, 
		NumeroEntidades =  ISNULL(B.NumeroEntidades,0), 
		CalificacionSBS =  ISNULL(B.CalificacionSBS,'NO REGISTRA'),
		Normal = ISNULL(B.NPORCAL0,0), CPP = ISNULL(B.NPORCAL1,0), Deficiente = ISNULL(B.NPORCAL2,0),
		Dudoso = ISNULL(B.NPORCAL3,0), Perdida = ISNULL(B.NPORCAL4,0), 
		SaldoConsolidadoSBS = ISNULL(B.NSALDOS,0) 
INTO #curListCredNoMino02
FROM #curListCredNoMino A
	LEFT JOIN #curListSbs03 B
		ON A.CodigoSBS = B.CCODSBS

/*

SELECT *
FROM #curListCredNoMino02


SELECT CodigoSolicitud, COUNT(CodigoSolicitud)
FROM #curListCredNoMino02
GROUP BY CodigoSolicitud
HAVING COUNT(CodigoSolicitud) > 1
ORDER BY COUNT(CodigoSolicitud) DESC

Kpy_lisPlantiCtaBal_SP
Kpy_lisPlantiCta1Bal_SP
Kpy_lisPlantiCta2Bal_SP
Kpy_lisPlantiCta3Bal_SP
Kpy_lisPlantiCta4Bal_SP

*/

-----------------------------------------------------------------------------------------------------------

/*

SELECT *
FROM #curListCredNoMino02

*/

SELECT * FROM #curListCredNoMino02


SELECT A.*, NumEvaMes = ISNULL(B.nNumEvaMes,0) 
INTO #curListCredNoMino03
FROM #curListCredNoMino02 A
	LEFT JOIN KpyDEvaSolici B
		ON A.CodigoSolicitud = B.cCodSolCre

SELECT * FROM #curListCredNoMino03


SELECT  A.*, Liquidez = ISNULL(B.nLiqActPas,0), Solvencia = ISNULL(B.nSolPat,0), 
		RotCapitalTrab = ISNULL(B.nRotCapTra,0), RentabActivo = ISNULL(B.nRenAct,0), 
		RotInvent = ISNULL(B.nRotInv,0), ApalFinan = ISNULL(B.nAplFin,0)	
INTO #curListCredNoMino04
FROM #curListCredNoMino03 A
	LEFT JOIN KpyMEvaSolMes B
		ON B.nNumEvaMes = A.NumEvaMes

SELECT * FROM #curListCredNoMino04


SELECT --*
		nNumEvaMes, cCodCtaBal, cCodSubCta1,cDesSubCta1, nMonSubCta1
--INTO #cur
FROM KpyDBalCta1Sol
WHERE -- B.nNumEvaMes IN (SELECT NumEvaMes FROM #curListCredNoMino04)
		-- AND
		 nNumEvaMes  = '1347996'
		 AND cCodCtaBal + cCodSubCta1 IN ('A3B1','A1B1','A1B2')		 
GROUP BY nNumEvaMes, cCodCtaBal, cCodSubCta1, cDesSubCta1, nMonSubCta1

-- DROP TABLE #curEstResul

CREATE TABLE #curEstResul (
cCodCtaBal CHAR(2), cCodSubCta1 CHAR(2), cDesSubCta1 CHAR(100), nMonSubCta1	NUMERIC(14,4),
nNumEvaMes NUMERIC(14,0))

SELECT * FROM #curEstResul


SELECT  A.*, 
		Patrimonio = (SELECT  FROM WHERE cDesSubCta1 = '' )
		B.*
FROM #curListCredNoMino04 A
	INNER JOIN KpyDBalCta1Sol B
		ON B.nNumEvaMes =  A.NumEvaMes
WHERE A.CodigoSolicitud = '0220032687'


SELECT * FROM KpyDBalCta1Sol B
WHERE nNumEvaMes  = '1347996'
	

/*			

DROP TABLE #curListSbs
DROP TABLE #curListSbs02
DROP TABLE #curListSbs03
DROP TABLE #curListCredNoMino		   
DROP TABLE #curListCredNoMino02

DROP TABLE #curEvaSolici
DROP TABLE #curEvaSolMes


*/
