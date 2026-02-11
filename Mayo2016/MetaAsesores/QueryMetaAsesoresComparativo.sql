/*
	DROP TABLE #curListCartTap00
	DROP TABLE #curListCartTap01				
	DROP TABLE #curListTab
	DROP TABLE #curFinMes01
*/


/*

Metas de los Asesores de Negocios de la Agencia Chupaca – Bruno Terreros. Así como el cumplimiento mensual de estas. 
Desde el 01-04-2014 al 31-03-2015 (Metas versus Ejecución).

*/

CREATE TABLE #curFinMes01 (cCodFinMes01 CHAR(2),cFinMesPri01 CHAR(10))

INSERT INTO #curFinMes01 VALUES
('01','2015-08-31'),
('02','2015-09-30'),
('03','2015-10-31'),
('04','2015-11-30'),
('05','2015-12-31')

-- SELECT * FROM #curFinMes01

SELECT  TOP 1 
		A.cCodOficin, A.ccodusuana, A.ccodctacre, C.cCodTipCre, A.ccodtipmon, A.nmonsalcap, 
		MONEDA = CASE A.ccodtipmon 
					WHEN 1 THEN 'SOLES'
					WHEN 2 THEN 'DOLARES'
				 END,	
		SaldoCapitalSoles =  	
				CASE A.ccodtipmon 
					WHEN 1 THEN A.nmonsalcap
					WHEN 2 THEN A.nmonsalcap * A.nTipCamFij
				 END,
		nSalCarTot   = CASE A.ccodtipmon 
						WHEN 1 THEN A.nMonSalVig + A.nSalCreJud
						WHEN 2 THEN (A.nMonSalVig + A.nSalCreJud) * A.nTipCamFij
						END,
		nSalVen830   = CASE A.ccodtipmon 
						WHEN 1 THEN nSalCreR2 + nSalCreR3
						WHEN 2 THEN nSalCreR2 + nSalCreR3 * A.nTipCamFij
						END,				
		nMonSalVen   = nSalCreVen, 
		nMonSalJud   = nSalCreJud, 		
		nNumCreNue   = nNumCreNueCom, nNumCreRep   = nNumCreRepCom, nNumCliTot   = nNumCliAna, 
		nMonIngGen   = ISNULL(nMonIngGen,0.00), nMonProvCre  = ISNULL(nMonProvCre,0.00),	
		A.nTipCamFij, dFecDesCre = LEFT(CAST(A.dFecDesCre AS DATE),10),
		TasaInteres =	C.nTasintCom,		
		DFECPROCES = LEFT(CAST(A.DFECPROCES AS DATE),10)
INTO #curListCartTap00
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYMCRECONVEN C
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYHSALCARTOT A
		ON A.cCodCtaCre = C.CCODCTACRE
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.GENMCRECLI B
		ON A.CCODCTACRE = B.CCODCTACRE		
WHERE A.DFECPROCES = '2015-10-31'
	AND A.CESTCRECON IN ('F','H')

-- SELECT * FROM #curListCartTap00

DELETE FROM #curListCartTap00

----------------------------------------------------------------------------------------------------------
DECLARE @lcFinMesPri01 CHAR(10)

DECLARE cCursor00 CURSOR FOR	

SELECT cFinMesPri01 FROM #curFinMes01
ORDER BY cCodFinMes01

OPEN cCursor00
FETCH cCursor00 INTO @lcFinMesPri01
WHILE (@@FETCH_STATUS=0)
BEGIN

INSERT INTO #curListCartTap00
SELECT  A.cCodOficin, A.ccodusuana, A.ccodctacre, C.cCodTipCre, A.ccodtipmon, A.nmonsalcap, 
		MONEDA = CASE A.ccodtipmon 
					WHEN 1 THEN 'SOLES'
					WHEN 2 THEN 'DOLARES'
				 END,	
		SaldoCapitalSoles =  	
				CASE A.ccodtipmon 
					WHEN 1 THEN A.nmonsalcap
					WHEN 2 THEN A.nmonsalcap * A.nTipCamFij
				 END,	
		A.nTipCamFij, dFecDesCre = LEFT(CAST(A.dFecDesCre AS DATE),10),
		TasaInteres =	C.nTasintCom,
		TEA	  	    = CAST( ROUND((POWER(((C.nTasintCom / 100 ) + 1 ), 12)-1) * 100 , 6)	 AS NUMERIC(14,6)),
		DFECPROCES = LEFT(CAST(A.DFECPROCES AS DATE),10)
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYMCRECONVEN C
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYHSALCARTOT A
		ON A.cCodCtaCre = C.CCODCTACRE
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.GENMCRECLI B
		ON A.CCODCTACRE = B.CCODCTACRE		
WHERE A.DFECPROCES = @lcFinMesPri01 --'2015-10-31'
	AND A.CESTCRECON IN ('F','H')


FETCH cCursor00 INTO @lcFinMesPri01
END
CLOSE cCursor00
DEALLOCATE cCursor00

/*

SELECT * FROM #curListCartTap00
ORDER BY DFECPROCES

-- ASESORES CON VARIAS AGENCIAS

SELECT  cCodOficin, ccodusuana
INTO #curTab01
FROM #curListCartTap00
--WHERE ccodusuana = 'BALIAG'
GROUP BY cCodOficin,ccodusuana
ORDER BY cCodOficin,ccodusuana

SELECT  ccodusuana,COUNT(ccodusuana) 
FROM  #curTab01
GROUP BY ccodusuana
HAVING COUNT(ccodusuana)  > 1
ORDER BY ccodusuana

-- BALIAG, JUZQUI, JVERDE, KGAMAR, RJURAD
*/
---------------------------------------------------------------------------------------------------------
/*
-- CALCULO MANUAL DEL TAP
SELECT cCodOficin,ccodusuana, SalCapSoles = SUM(SaldoCapitalSoles), DFECPROCES
FROM #curListCartTap00
WHERE ccodusuana = 'BALIAG'
GROUP BY cCodOficin,ccodusuana, DFECPROCES
ORDER BY ccodusuana

SELECT  *
FROM #curListCartTap00
WHERE ccodusuana = 'BALIAG'
	AND cCodOficin = '093'
	AND SaldoCapitalSoles > 0

 -- '2015-08-31', '2015-09-30','2015-10-31','2015-11-30','2015-12-31')

*/

--SELECT cCodOficin, ccodusuana , DFECPROCES	
--FROM #curListCartTap00
--WHERE ccodusuana = 'JVERDE'
--GROUP BY cCodOficin, ccodusuana, DFECPROCES
--ORDER BY DFECPROCES,cCodOficin

--SELECT *
--FROM #curListCartTap00
--WHERE ccodusuana = 'JVERDE' AND DFECPROCES = '2015-12-31' --AND cCodOficin = '011'
--	AND SaldoCapitalSoles > 0
--ORDER BY DFECPROCES,cCodOficin

---------------------------------------------------------------------------------------------------------
/*	
	DROP TABLE #curListTab
	SELECT * FROM #curListTab
*/

CREATE TABLE #curListTab
(Fecha CHAR(10), lcCodOfin CHAR(3), lcCodAse CHAR(6), lnTAP NUMERIC(14,4))

---------------------------------------------------------------------------------------------------------

DECLARE @lnSalCapSol NUMERIC(14,4), @lcCodAse CHAR(6), @lcCodOfin CHAR(3), @lnTAP01 NUMERIC(14,4),
@lcDFECPROCES CHAR(10)  

DECLARE cCur0000 CURSOR FOR	

SELECT cCodOficin, ccodusuana, DFECPROCES 	
FROM #curListCartTap00
--WHERE ccodusuana = 'BALIAG'
GROUP BY cCodOficin, ccodusuana, DFECPROCES
ORDER BY cCodOficin

OPEN cCur0000
FETCH cCur0000 INTO @lcCodOfin, @lcCodAse, @lcDFECPROCES
WHILE (@@FETCH_STATUS=0)
BEGIN

/*
SELECT @lcDFECPROCES = DFECPROCES
FROM  #curListCartTap00
WHERE ccodusuana = @lcCodAse
	AND cCodOficin = @lcCodOfin
	AND SaldoCapitalSoles > 0
*/

SELECT  @lnSalCapSol = SUM(SaldoCapitalSoles) 
FROM #curListCartTap00
WHERE ccodusuana = @lcCodAse
	AND cCodOficin = @lcCodOfin
	AND DFECPROCES = @lcDFECPROCES
	AND SaldoCapitalSoles > 0

SELECT lnTAP00 =(SaldoCapitalSoles / @lnSalCapSol) * CAST(ROUND (TEA,6) AS NUMERIC(14,4)) 
INTO #curListCartTap01
FROM #curListCartTap00
WHERE ccodusuana = @lcCodAse
	AND cCodOficin = @lcCodOfin
	AND DFECPROCES = @lcDFECPROCES
	AND SaldoCapitalSoles > 0

SELECT @lnTAP01 = SUM(lnTAP00) / 100
FROM #curListCartTap01

INSERT INTO #curListTab VALUES
(@lcDFECPROCES,@lcCodOfin,@lcCodAse,@lnTAP01)

DROP TABLE #curListCartTap01

FETCH cCur0000 INTO @lcCodOfin, @lcCodAse, @lcDFECPROCES
END
CLOSE cCur0000
DEALLOCATE cCur0000

-----------------------------------------------------------------------------------------------

/*

SELECT * FROM #curListTab
WHERE lcCodAse = 'JVERDE'
ORDER BY Fecha,lcCodOfin, lcCodAse

-- BALIAG, JUZQUI, JVERDE, KGAMAR, RJURAD

-----------------------------------------------------------------------------------------------

SELECT SUM(SaldoCapitalSoles)
FROM #curListCartTap00
WHERE SaldoCapitalSoles > 0


SELECT	cCodOficin,
		ccodusuana		=	ISNULL(ccodusuana,'CO'),
	   SaldoCapital		=	SUM(SaldoCapitalSoles)	   	   	   
	--INTO #curLisSalProCO01
FROM #curListCartTap00
WHERE SaldoCapitalSoles > 0 AND ccodusuana = 'BALIAG'
GROUP BY GROUPING SETS((cCodOficin,ccodusuana),())	
ORDER BY ccodusuana
*/

-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
/*

SELECT * 
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYHSalCarFin
WHERE LEFT(CAST(dFecProces AS DATE),10) = '2015-12-31'
ORDER BY cCodUsuAna

SELECT *
FROM AgoSetOctDic2015
WHERE Asesores = 'BALIAG' --@lcCodAsesor 
ORDER BY cCodOficin

SELECT * 
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYHSalCarIni
WHERE LEFT(CAST(dFecProces AS DATE),10) = '2015-12-31'
ORDER BY cCodUsuAna

*/


/*
	
	DROP TABLE #curSalCarAna
	DROP TABLE #curCarAnaTot
	DROP TABLE #curListMetAsesor	
	DROP TABLE #curFinMes

	DROP TABLE #curListAsesor

	DROP TABLE #curListAsesor

*/

SELECT  A.cCodOficin, A.Agencia,	A.Asesores, A.Nombres, Tipo = A.Condicion, 
		Nivel = ISNULL(D.cDesClaSub,'NO INDICA'),
		UltimoCargo		= B.cDesCarPer, A.CodigoParaGPI, 
		FecIng			= LEFT(CAST(P.dFecIngIns AS DATE),10), 
		FecCes			= ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),''),		
		EstadoLaboral	= CASE P.cCodEstPer
							WHEN 'C' THEN 'CESADO'
							WHEN 'A' THEN 'VIGENTE'
							ELSE 'NO INDICA'
						  END,		
		MesesLaborados  = DATEDIFF(MONTH,P.dFecIngIns,GETDATE()) 
INTO #curListAsesor
FROM AgoSetOctDic2015 A
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P		
		ON P.cCodPerson COLLATE SQL_Latin1_General_CP1_CI_AS = A.Asesores
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	AND C.cCodPeriodo = '2015/12'
			AND C.cCodSituac = 'A'										
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	8									
-- WHERE A.Asesores = 'BALIAG' -- 'ASALVA'
ORDER BY cCodOficin, CodigoParaGPI

--
/*

SELECT * FROM #curListAsesor


SELECT  C.cCodPeriodo , C.cCodPerson, C.cCodNivel, C.cCodSubNiv, C.cCodClaSub,
		D.cDesClaSub, D.nCodPAPApr, UltimoCargo		= B.cDesCarPer
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPDIncAsiPon C
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P		
		ON P.cCodPerson = C.cCodPerson
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 	
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	8
WHERE C.cCodPerson = 'BALIAG' AND C.cCodPeriodo >= '2015/12'


SELECT C.*
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPDIncAsiPon C
WHERE C.cCodPerson = 'BALIAG'
ORDER BY C.cCodPeriodo


SELECT *
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPDAscRotPer
--FROM [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.SIPDAscRotPer
WHERE cCodPerson = 'BALIAG'


SELECT D.*
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPTClaSubNiv] D 
WHERE D.nCodPAPApr	=	8
ORDER BY D.nCodPAPApr, D.dFecUltMod


SELECT *
FROM AgoSetOctDic2015 A
WHERE Asesores = 'ASALVA'

SELECT *
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P		
		--ON P.cCodPerson COLLATE SQL_Latin1_General_CP1_CI_AS = A.Asesores
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 
WHERE P.cCodPerson = 'ASALVA'								
*/
--

/*

SELECT * FROM #curListAsesor
WHERE Asesores = 'BALIAG'
ORDER BY Asesores, CodigoParaGPI,cCodOficin

DROP TABLE #curFinMes
DROP TABLE #curListMetAsesor

*/
				

CREATE TABLE #curFinMes (cCodFinMes CHAR(2),cFinMesPri CHAR(10),cFinMesSeg CHAR(7))

INSERT INTO #curFinMes VALUES
('01','2015-08-31','2015/08'),
('02','2015-09-30','2015/09'),
('03','2015-10-31','2015/10'),
('04','2015-11-30','2015/11'),
('05','2015-12-31','2015/12')

-- SELECT * FROM #curFinMes

CREATE TABLE #curListMetAsesor (
FecProces CHAR(10),cCodPeriodo CHAR(10), cCodPeriod CHAR(10), cDesOficin CHAR(80),
cCodOficin CHAR(3), cCodUsuAna CHAR(6), cNomPerson CHAR(100), cCodCatego CHAR(100),
nCrecimSal NUMERIC(14,4), nNumCliNue NUMERIC(14,4), nNumCliDes NUMERIC(14,4),
nNumNuevos NUMERIC(14,4), nRedVen23 NUMERIC(14,4), nRedVenJud NUMERIC(14,4),
nCreVigIni NUMERIC(14,4), nSalTotIni NUMERIC(14,4), nSalVigIni NUMERIC(14,4),
nSalJudIni NUMERIC(14,4), nSalV830Ini NUMERIC(14,4), nSalVen1Ini NUMERIC(14,4),
nSalVen2Ini NUMERIC(14,4), nSalVen3Ini NUMERIC(14,4), nSalVenIni NUMERIC(14,4),
nNumCliIni NUMERIC(14,0), nNumCreNue NUMERIC(14,0), nSalCreMet NUMERIC(14,4),
nSalVen23 NUMERIC(14,4), nSalvenJud NUMERIC(14,4), nNumNueMet NUMERIC(14,0),
nNumCliMet NUMERIC(14,4), lIndAsiCar CHAR(2), lHabAsiCar CHAR(20))
---------------------------------------------------------------------------------------------------------

/*
	SELECT * FROM #curListMetAsesor

	SELECT * FROM #curListAsesor

*/
---------------------------------------------------------------------------------------------------------
DECLARE @cFinMesPri CHAR(10), @cFinMesSeg CHAR(7)

DECLARE cCur01 CURSOR FOR	

SELECT cFinMesPri, cFinMesSeg FROM #curFinMes
--WHERE cCodFinMes = '01'
ORDER BY cCodFinMes
			
OPEN cCur01
FETCH cCur01 INTO @cFinMesPri, @cFinMesSeg
WHILE (@@FETCH_STATUS=0)
BEGIN	

SELECT	
	FecProces = LEFT(CAST(dFecProces AS DATE),10), cCodOficin, cCodUsuAna,
	nMonSalVig, nNumCreVig, nMonAprVig,
	nMonCapPag, nNumCrePar, nMonSalPar, nNumCreNueCom AS nNumCreNue, 
	nMonDesNue, nNumCreRepCom AS nNumCreRep,
	nMonDesRep, nNumCreR1,  nSalCreR1,  nnumCreR2,  nSalCreR2, nNumCreR3, 
	nSalCreR3,nNumCreR4,  nSalCreR4,  nNumCreJud, nSalCreJud, nMonAprJud, 
	lEstadoSal, nNumCreVen, nSalCreVen, nNumCliAna, nMonIngGen,nMonProvCre
INTO #curSalCarAna
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYHSalCarIni
WHERE LEFT(CAST(dFecProces AS DATE),10) = @cFinMesPri 
ORDER BY cCodOficin, cCodUsuAna, LEFT(CAST(dFecProces AS DATE),10) 

/*
	SELECT * FROM #curSalCarAna
	WHERE cCodUsuAna = 'ACOAQU'
	ORDER BY FecProces

*/

SELECT	
	FecProces,cCodOficin, cCodUsuAna, nMonSalVig = SUM(ISNULL(nMonSalVig,0)), 
	nNumCreVig = SUM(ISNULL(nNumCreVig,0)), nMonAprVig = SUM(ISNULL(nMonAprVig,0)), 
	nMonCapPag = SUM(ISNULL(nMonCapPag,0)), nNumCrePar = SUM(ISNULL(nNumCrePar,0)), 
	nMonSalPar = SUM(ISNULL(nMonSalPar,0)), nNumCreNue = SUM(ISNULL(nNumCreNue,0)), 
	nMonDesNue = SUM(ISNULL(nMonDesNue,0)), nNumCreRep = SUM(ISNULL(nNumCreRep,0)), 
	nMonDesRep = SUM(ISNULL(nMonDesRep,0)), nNumCreR1 = SUM(ISNULL(nNumCreR1,0)), 
	nSalCreR1 = SUM(ISNULL(nSalCreR1,0)), nnumCreR2 = SUM(ISNULL(nnumCreR2,0)), 
	nSalCreR2 = SUM(ISNULL(nSalCreR2,0)), nNumCreR3 = SUM(ISNULL(nNumCreR3,0)), 
	nSalCreR3 = SUM(ISNULL(nSalCreR3,0)), nNumCreR4 = SUM(ISNULL(nNumCreR4,0)), 
	nSalCreR4 = SUM(ISNULL(nSalCreR4,0)), nNumCreJud = SUM(ISNULL(nNumCreJud,0)), 
	nSalCreJud = SUM(ISNULL(nSalCreJud,0)), nMonAprJud = SUM(ISNULL(nMonAprJud,0)), 
	nNumCreVen = SUM(ISNULL(nNumCreVen,0)), nSalCreVen = SUM(ISNULL(nSalCreVen,0)),
	nNumCliAna = SUM(ISNULL(nNumCliAna,0)),	nMonIngGen = SUM(ISNULL(nMonIngGen,0)),
	nMonProvCre = SUM(ISNULL(nMonProvCre,0)), lEstadoSal = 1
INTO #curCarAnaTot
FROM #curSalCarAna
GROUP BY cCodOficin, cCodUsuAna, FecProces
ORDER BY cCodOficin, cCodUsuAna, FecProces

/*
	SELECT * FROM #curCarAnaTot
*/
INSERT INTO #curListMetAsesor
SELECT	
	A.FecProces, M.cCodPeriodo, F.cCodPeriod,
	D.cDesOficin, A.cCodOficin, A.cCodUsuAna, 
	cNomPerson = ISNULL(P.cnomperson,'USUARIO PRENDARIO'), 
	cCodCatego = ISNULL(S.cDesSubNiv,'SIN CATEGORIA'),
	nCrecimSal = ISNULL(M.nCrecimSal,0.00),	
	nNumCliNue = ISNULL(F.nNumCliNue,0),
	nNumCliDes = ISNULL(F.nNumCliDes,0),	
	nNumNuevos = CONVERT(INT,ISNULL(M.nNumNueMet,ISNULL(F.nNumCliNue,0))),	
	nRedVen23 = ISNULL(M.nRedVen23,0.00),
	nRedVenJud = ISNULL(M.nRedVenJud,0.00),
	nCreVigIni=ISNULL(A.nNumCreVig,0),
	nSalTotIni = ISNULL(A.nMonSalVig,0) + ISNULL(A.nSalCreJud,0),
	nSalVigIni = ISNULL(A.nMonSalVig,0),
	nSalJudIni =ISNULL(A.nSalCreJud,0),
	nSalV830Ini = ISNULL(A.nSalCreR2,0) + ISNULL(A.nSalCreR3,0),
	nSalVen1Ini =ISNULL(A.nSalCreR1,0),
	nSalVen2Ini = ISNULL(A.nSalCreR2,0),
	nSalVen3Ini = ISNULL(A.nSalCreR3,0),
	nSalVenIni = ISNULL(A.nSalCreVen,0), 
	nNumCliIni = ISNULL(A.nNumCliAna,0), 
	A.nNumCreNue,
	nSalCreMet = ISNULL(M.nSalCreMet,ISNULL(A.nMonSalVig,0) + ISNULL(A.nSalCreJud,0)),
	nSalVen23 = ISNULL(M.nSalVen23,ISNULL(A.nSalCreR2,0) + ISNULL(A.nSalCreR3,0)),
	nSalvenJud = ISNULL(M.nSalvenJud,ISNULL(A.nSalCreVen,0)+ ISNULL(A.nSalCreJud,0)),
	nNumNueMet = CONVERT(INT,ISNULL(M.nNumNueMet,0)),
	nNumCliMet = ISNULL(M.nNumCliMet,ISNULL(A.nNumCliAna,0) + ISNULL(F.nNumCliNue,0) - ISNULL(F.nNumCliDes,0)),
	lIndAsiCar	=	ISNULL(lIndAsiCar,0),
	lHabAsiCar = CASE WHEN S.cDesSubNiv = 'AFC 1' OR P.cCodGruPer = '057' THEN 1 ELSE 0 END
FROM #curCarAnaTot A	
	/*
	SELECT * FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYMMETANACRE M
	WHERE cCodUsuAna = 'ACOAQU' AND M.cCodPeriodo = '2015/12'
	*/
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYMMETANACRE M
		ON A.cCodOficin = M.cCodOficin
		AND A.cCodUsuAna = M.cCodUsuAna		
		AND M.cCodPeriodo = @cFinMesSeg --@cMesPerUlt
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.GENTOficinas D
		ON A.cCodOficin = D.cCodOficin
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPMPersonal P
		ON P.cCodperson = A.cCodUsuAna
	
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTSubNivSal S
        ON P.nCodPapApr = S.nCodPapApr
		AND P.cCodSubNiv = S.cCodSubNiv            
		AND P.cCodNivel = S.cCodNivel	
	/*
	SELECT * FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYTMetDefCli F
	WHERE F.cCodPeriod = '2015/12'
	*/	
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYTMetDefCli F
		ON F.nCodPapApr = S.nCodPapApr
		AND F.cCodSubNiv = S.cCodSubNiv
		AND F.cCodNivel  = S.cCodNivel
		AND F.cCodPeriod = @cFinMesSeg 	
--WHERE A.cCodUsuAna = 'ACOAQU'
ORDER BY FecProces, M.cCodPeriodo, F.cCodPeriod,
		 A.cCodOficin, A.cCodUsuAna

DROP TABLE #curSalCarAna 
DROP TABLE #curCarAnaTot

FETCH cCur01 INTO @cFinMesPri, @cFinMesSeg
END
CLOSE cCur01
DEALLOCATE cCur01

-----------------------------------------------------------------------------------------------------

/*

SELECT * FROM #curListMetAsesor
WHERE cCodUsuAna = 'ACOAQU'
ORDER BY cCodOficin, cCodUsuAna, FecProces

DROP TABLE #curListRealMetas
SELECT * FROM #curListRealMetas

SELECT  cCodOficin, ccodusuana, cCodTipCre, SaldoCapitalSoles =  SUM(SaldoCapitalSoles)
    	--DFECPROCES
FROM #curListCartTap00
WHERE ccodusuana = 'BALIAG' AND cCodTipCre = '03' AND cCodOficin = '011'
GROUP BY cCodOficin, ccodusuana, cCodTipCre --, DFECPROCES

02, 03, 04, 13

cCodOficin
093, 011

SELECT  cCodTipCre
FROM #curListCartTap00
GROUP BY cCodTipCre

SELECT * FROM #curListRealMetas

*/

CREATE TABLE #curListRealMetas ( 
cdesZona CHAR(50), ccodOficina CHAR(3), cdesOficina CHAR(100), cCodigoAsesor CHAR(6), cNombreAsesor CHAR(200),
cNivelAsesor CHAR(20), cTipoAsesor CHAR(30), UltimoCargo CHAR(30), 
cFecIng CHAR(10), cFecCes CHAR(10), cEstadoLaboral CHAR(8), 
nMesesLaborados  NUMERIC (14,4),nSaldoCapitalAgo NUMERIC(14,4),
nSaldoCapitalSet NUMERIC(14,4), nSaldoCapitalOct NUMERIC(14,4), nSaldoCapitalNov NUMERIC(14,4),
nSaldoCapitalDic NUMERIC(14,4), nRatioMoraAgost NUMERIC(14,4), nRatioMoraSet NUMERIC(14,4),
nRatioMoraOct NUMERIC(14,4), nRatioMoraNov NUMERIC(14,4), nRatioMoraDic NUMERIC(14,4),
nCarteraAtrasadaAgo NUMERIC(14,4), nCarteraAtrasadaSet NUMERIC(14,4), nCarteraAtrasadaOct NUMERIC(14,4),
nCarteraAtrasadaNov NUMERIC(14,4), nCarteraAtrasadaDic NUMERIC(14,4), TAPAgo NUMERIC(14,4),
TAPSet NUMERIC(14,4), TAPOct NUMERIC(14,4), TAPNov NUMERIC(14,4), TAPDic NUMERIC(14,4),
NumeroClientesAgo NUMERIC(14,0), NumeroClientesSet NUMERIC(14,0), NumeroClientesOct NUMERIC(14,0),
NumeroClientesNov NUMERIC(14,0), NumeroClientesDic NUMERIC(14,0), MetaCarteraTotalAgo NUMERIC(14,4),
MetaCarteraTotalSet NUMERIC(14,4), MetaCarteraTotalOct NUMERIC(14,4), MetaCarteraTotalNov NUMERIC(14,4),
MetaCarteraTotalDic NUMERIC(14,4), MetaCarteraAtrasadaAgo NUMERIC(14,4), MetaCarteraAtrasadaSet NUMERIC(14,4),
MetaCarteraAtrasadaOct NUMERIC(14,4), MetaCarteraAtrasadaNov NUMERIC(14,4), MetaCarteraAtrasadaDic NUMERIC(14,4),
MetaClientesAgo NUMERIC(14,4), MetaClientesSet NUMERIC(14,4), MetaClientesOct NUMERIC(14,4),
MetaClientesNov NUMERIC(14,4), MetaClientesDic NUMERIC(14,4), 
nSaldoMicroEmpresa NUMERIC(14,4), nSaldoConsumo NUMERIC(14,4), nSaldoHipotecario NUMERIC(14,4),
nSaldoEmpSistFinan NUMERIC(14,4), nSaldoMedianaEmpresa NUMERIC(14,4), nSaldoPequeniaEmpresa NUMERIC(14,4))

DECLARE @lcCodAsesor CHAR(6), @lccodOfi CHAR(3),
@lcdesZona CHAR(50), @lccodOficina CHAR(3), @lcdesOficina CHAR(100), @lcCodigoAsesor CHAR(6), 
@lcNombreAsesor CHAR(200),@lcNivelAsesor CHAR(20), @lcTipoAsesor CHAR(30), @lcUltimoCargo CHAR(30), 
@lcFecIng CHAR(10), @lcFecCes CHAR(10), @lcEstadoLaboral CHAR(8), @lnMesesLaborados  NUMERIC (14,4),
@lnSaldoCapitalAgo NUMERIC(14,4),@lnSaldoCapitalSet NUMERIC(14,4), @lnSaldoCapitalOct NUMERIC(14,4),
@lnSaldoCapitalNov NUMERIC(14,4),@lnSaldoCapitalDic NUMERIC(14,4), @lnRatioMoraAgo NUMERIC(14,4), 
@lnRatioMoraSet NUMERIC(14,4),@lnRatioMoraOct NUMERIC(14,4), @lnRatioMoraNov NUMERIC(14,4), 
@lnRatioMoraDic NUMERIC(14,4),@lnCarteraAtrasadaAgo NUMERIC(14,4), @lnCarteraAtrasadaSet NUMERIC(14,4),
@lnCarteraAtrasadaOct NUMERIC(14,4),@lnCarteraAtrasadaNov NUMERIC(14,4), @lnCarteraAtrasadaDic NUMERIC(14,4),
@lnTAPAgo NUMERIC(14,4),@lnTAPSet NUMERIC(14,4), @lnTAPOct NUMERIC(14,4), @lnTAPNov NUMERIC(14,4), 
@lnTAPDic NUMERIC(14,4), @lnNumeroClientesAgo NUMERIC(14,0), @lnNumeroClientesSet NUMERIC(14,0), 
@lnNumeroClientesOct NUMERIC(14,0),@lnNumeroClientesNov NUMERIC(14,0), @lnNumeroClientesDic NUMERIC(14,0), 
@lnMetaCarteraTotalAgo NUMERIC(14,4),@lnMetaCarteraTotalSet NUMERIC(14,4), @lnMetaCarteraTotalOct NUMERIC(14,4),
@lnMetaCarteraTotalNov NUMERIC(14,4), @lnMetaCarteraTotalDic NUMERIC(14,4), @lnMetaCarteraAtrasadaAgo NUMERIC(14,4),
@lnMetaCarteraAtrasadaSet NUMERIC(14,4),@lnMetaCarteraAtrasadaOct NUMERIC(14,4), @lnMetaCarteraAtrasadaNov NUMERIC(14,4), 
@lnMetaCarteraAtrasadaDic NUMERIC(14,4),@lnMetaClientesAgo NUMERIC(14,4), @lnMetaClientesSet NUMERIC(14,4), 
@lnMetaClientesOct NUMERIC(14,4),@lnMetaClientesNov NUMERIC(14,4), @lnMetaClientesDic NUMERIC(14,4),
@lnSaldoMicroEmpresa NUMERIC(14,4), @lnSaldoConsumo NUMERIC(14,4), @lnSaldoHipotecario NUMERIC(14,4),
@lnSaldoEmpSistFinan NUMERIC(14,4), @lnSaldoMedianaEmpresa NUMERIC(14,4), 
@lnSaldoPequeniaEmpresa NUMERIC(14,4)


DECLARE cCursor02 CURSOR FOR	

SELECT cCodOficin,Asesores FROM AgoSetOctDic2015 --WHERE Asesores = 'BALIAG' -- 'ACOAQU'  
GROUP BY cCodOficin,Asesores ORDER BY Asesores
			
OPEN cCursor02
FETCH cCursor02 into @lccodOfi, @lcCodAsesor
WHILE (@@FETCH_STATUS=0)
BEGIN	


SET @lcdesZona	= (SELECT TOP 1 Zona FROM AgoSetOctDic2015 
				   WHERE Asesores = @lcCodAsesor AND cCodOficin = @lccodOfi)
SET @lccodOficina = (SELECT TOP 1 cCodOficin FROM AgoSetOctDic2015 
					 WHERE Asesores = @lcCodAsesor AND cCodOficin = @lccodOfi)
SET	@lcdesOficina = (SELECT TOP 1 Agencia FROM AgoSetOctDic2015 
					 WHERE Asesores = @lcCodAsesor AND cCodOficin = @lccodOfi)
SET @lcCodigoAsesor	= (SELECT TOP 1 Asesores FROM AgoSetOctDic2015 
					   WHERE Asesores = @lcCodAsesor AND cCodOficin = @lccodOfi)
SET @lcNombreAsesor	= (SELECT  TOP 1 Nombres FROM AgoSetOctDic2015 
					   WHERE Asesores = @lcCodAsesor AND cCodOficin = @lccodOfi)

SET @lcNivelAsesor	= ISNULL((SELECT TOP 1 Nivel FROM #curListAsesor WHERE Asesores = @lcCodAsesor
							  AND cCodOficin = @lccodOfi ),'')
SET @lcTipoAsesor	= ISNULL((SELECT TOP 1 Tipo FROM #curListAsesor WHERE Asesores = @lcCodAsesor
							  AND cCodOficin = @lccodOfi ),'')

SET @lcUltimoCargo  = ISNULL((SELECT TOP 1 UltimoCargo FROM #curListAsesor WHERE Asesores = @lcCodAsesor
							  AND cCodOficin = @lccodOfi ),'')
	
SET @lcFecIng			= ISNULL((SELECT TOP 1 FecIng FROM #curListAsesor WHERE Asesores = @lcCodAsesor
							      AND cCodOficin = @lccodOfi),'')
SET @lcFecCes			= ISNULL((SELECT TOP 1 FecCes FROM #curListAsesor WHERE Asesores = @lcCodAsesor
							      AND cCodOficin = @lccodOfi),'') 
SET @lcEstadoLaboral	= ISNULL((SELECT TOP 1 EstadoLaboral FROM #curListAsesor WHERE Asesores = @lcCodAsesor
							      AND cCodOficin = @lccodOfi),'')
SET @lnMesesLaborados   = ISNULL((SELECT TOP 1 MesesLaborados FROM #curListAsesor WHERE Asesores = @lcCodAsesor
								  AND cCodOficin = @lccodOfi),'')

SET @lnSaldoCapitalAgo =	ISNULL((SELECT SaldoTotal FROM AgoSetOctDic2015 
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/08'
									AND cCodOficin = @lccodOfi),0)
SET @lnSaldoCapitalSet =	ISNULL((SELECT SaldoTotal FROM AgoSetOctDic2015 
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/09'
									AND cCodOficin = @lccodOfi),0)
SET @lnSaldoCapitalOct =	ISNULL((SELECT SaldoTotal FROM AgoSetOctDic2015 
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/10'
									AND cCodOficin = @lccodOfi),0)
SET @lnSaldoCapitalNov =	ISNULL((SELECT SaldoTotal FROM AgoSetOctDic2015 
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/11'
									AND cCodOficin = @lccodOfi),0)
SET @lnSaldoCapitalDic = 	ISNULL((SELECT SaldoTotal FROM AgoSetOctDic2015 
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/12'
									AND cCodOficin = @lccodOfi),0)		
		
SET @lnRatioMoraAgo = 	ISNULL((SELECT Mora FROM AgoSetOctDic2015 
								WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/08'
								AND cCodOficin = @lccodOfi),0)
SET @lnRatioMoraSet =	ISNULL((SELECT Mora FROM AgoSetOctDic2015 
								WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/09'
								AND cCodOficin = @lccodOfi),0)
SET @lnRatioMoraOct = 	ISNULL((SELECT Mora FROM AgoSetOctDic2015 
								WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/10'
								AND cCodOficin = @lccodOfi),0)
SET @lnRatioMoraNov = 	ISNULL((SELECT Mora FROM AgoSetOctDic2015 
								WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/11'
								AND cCodOficin = @lccodOfi),0)
SET @lnRatioMoraDic = 	ISNULL((SELECT Mora FROM AgoSetOctDic2015 
								WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/12'
								AND cCodOficin = @lccodOfi),0)

SET @lnCarteraAtrasadaAgo =	ISNULL((SELECT SaldoVencido + SaldoJudicial FROM AgoSetOctDic2015 
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/08'
									AND cCodOficin = @lccodOfi),0)
SET @lnCarteraAtrasadaSet =	ISNULL((SELECT SaldoVencido + SaldoJudicial FROM AgoSetOctDic2015 
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/09'
									AND cCodOficin = @lccodOfi),0)
SET @lnCarteraAtrasadaOct =	ISNULL((SELECT SaldoVencido + SaldoJudicial FROM AgoSetOctDic2015 
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/10'
									AND cCodOficin = @lccodOfi),0)
SET @lnCarteraAtrasadaNov = ISNULL((SELECT SaldoVencido + SaldoJudicial FROM AgoSetOctDic2015
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/11'
									AND cCodOficin = @lccodOfi),0)
SET @lnCarteraAtrasadaDic = ISNULL((SELECT SaldoVencido + SaldoJudicial FROM AgoSetOctDic2015 
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/12'
									AND cCodOficin = @lccodOfi),0)

SET @lnTAPAgo = ISNULL((SELECT lnTAP FROM #curListTab WHERE lcCodAse = @lcCodAsesor AND  Fecha = '2015-08-31'
					    AND lcCodOfin = @lccodOfi),0)				    
SET @lnTAPSet = ISNULL((SELECT lnTAP FROM #curListTab WHERE lcCodAse = @lcCodAsesor AND  Fecha = '2015-09-30'
					    AND lcCodOfin = @lccodOfi),0)					    
SET @lnTAPOct = ISNULL((SELECT lnTAP FROM #curListTab WHERE lcCodAse = @lcCodAsesor AND  Fecha = '2015-10-31'
					    AND lcCodOfin = @lccodOfi),0)					    
SET @lnTAPNov = ISNULL((SELECT lnTAP FROM #curListTab WHERE lcCodAse = @lcCodAsesor AND  Fecha = '2015-11-30'
					    AND lcCodOfin = @lccodOfi),0)					    
SET @lnTAPDic = ISNULL((SELECT lnTAP FROM #curListTab WHERE lcCodAse = @lcCodAsesor AND  Fecha = '2015-12-31'
					    AND lcCodOfin = @lccodOfi),0)					    

SET @lnNumeroClientesAgo = ISNULL((SELECT NumClientes FROM AgoSetOctDic2015 
							       WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/08'
								   AND cCodOficin = @lccodOfi),0)
SET @lnNumeroClientesSet = ISNULL((SELECT NumClientes FROM AgoSetOctDic2015 
							       WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/09'
								   AND cCodOficin = @lccodOfi),0)
SET @lnNumeroClientesOct = ISNULL((SELECT NumClientes FROM AgoSetOctDic2015 
							       WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/10'
								   AND cCodOficin = @lccodOfi),0)
SET @lnNumeroClientesNov = ISNULL((SELECT NumClientes FROM AgoSetOctDic2015 
								   WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/11'
								   AND cCodOficin = @lccodOfi),0)
SET @lnNumeroClientesDic = ISNULL((SELECT NumClientes FROM AgoSetOctDic2015 
									WHERE Asesores = @lcCodAsesor AND CodigoParaGPI = '2015/12'
									AND cCodOficin = @lccodOfi),0)

SET @lnMetaCarteraTotalAgo = ISNULL((SELECT nSalCreMet FROM #curListMetAsesor 
									 WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
									 AND FecProces = '2015-08-31'),0)
SET @lnMetaCarteraTotalSet = ISNULL((SELECT nSalCreMet FROM #curListMetAsesor 
									 WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
									 AND FecProces = '2015-09-30'),0)
SET @lnMetaCarteraTotalOct = ISNULL((SELECT nSalCreMet FROM #curListMetAsesor 
									 WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
									 AND FecProces = '2015-10-31'),0)
SET @lnMetaCarteraTotalNov = ISNULL((SELECT nSalCreMet FROM #curListMetAsesor 
									 WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
									 AND FecProces = '2015-11-30'),0)
SET @lnMetaCarteraTotalDic = ISNULL((SELECT nSalCreMet FROM #curListMetAsesor 
									 WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
									 AND FecProces = '2015-12-31'),0)

SET @lnMetaCarteraAtrasadaAgo = ISNULL((SELECT nSalvenJud FROM #curListMetAsesor 
									    WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
										AND FecProces = '2015-08-31'),0)
SET @lnMetaCarteraAtrasadaSet = ISNULL((SELECT nSalvenJud FROM #curListMetAsesor 
									    WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
										AND FecProces = '2015-09-30'),0)
SET @lnMetaCarteraAtrasadaOct = ISNULL((SELECT nSalvenJud FROM #curListMetAsesor 
									    WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
										AND FecProces = '2015-10-31'),0)
SET @lnMetaCarteraAtrasadaNov = ISNULL((SELECT nSalvenJud FROM #curListMetAsesor 
									    WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
										AND FecProces = '2015-11-30'),0)		 	
SET @lnMetaCarteraAtrasadaDic = ISNULL((SELECT nSalvenJud FROM #curListMetAsesor 
									    WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
										AND FecProces = '2015-12-31'),0)		 	

SET @lnMetaClientesAgo = ISNULL((SELECT nNumCliMet FROM #curListMetAsesor 
								 WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
								 AND FecProces = '2015-08-31'),0)		 	
SET @lnMetaClientesSet = ISNULL((SELECT nNumCliMet FROM #curListMetAsesor 
								 WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
								 AND FecProces = '2015-09-30'),0)		 	
SET @lnMetaClientesOct = ISNULL((SELECT nNumCliMet FROM #curListMetAsesor 
								 WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
								 AND FecProces = '2015-10-31'),0)		 	
SET @lnMetaClientesNov = ISNULL((SELECT nNumCliMet FROM #curListMetAsesor 
								 WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
								 AND FecProces = '2015-11-30'),0)		 	
SET @lnMetaClientesDic = ISNULL((SELECT nNumCliMet FROM #curListMetAsesor 
								 WHERE cCodUsuAna = @lcCodAsesor AND cCodOficin = @lccodOfi
								 AND FecProces = '2015-12-31'),0)
		
SET @lnSaldoMicroEmpresa = ISNULL((SELECT  SUM(SaldoCapitalSoles) 
								   FROM #curListCartTap00
								   WHERE ccodusuana = @lcCodAsesor 
										AND cCodTipCre = '02' 
										AND cCodOficin = @lccodOfi
										AND DFECPROCES = '2015-12-31'),0)
SET @lnSaldoConsumo = ISNULL((SELECT  SUM(SaldoCapitalSoles) 
							  FROM #curListCartTap00
							  WHERE ccodusuana = @lcCodAsesor 
									AND cCodTipCre = '03' 
									AND cCodOficin = @lccodOfi
									AND DFECPROCES = '2015-12-31'),0)
SET @lnSaldoHipotecario = ISNULL((SELECT  SUM(SaldoCapitalSoles) 
							      FROM #curListCartTap00
							      WHERE ccodusuana = @lcCodAsesor 
										AND cCodTipCre = '04' 
										AND cCodOficin = @lccodOfi
										AND DFECPROCES = '2015-12-31'),0)
SET @lnSaldoEmpSistFinan = ISNULL((SELECT  SUM(SaldoCapitalSoles) 
							   FROM #curListCartTap00
							   WHERE ccodusuana = @lcCodAsesor 
									 AND cCodTipCre = '09' 
									 AND cCodOficin = @lccodOfi
									 AND DFECPROCES = '2015-12-31'),0)
SET @lnSaldoMedianaEmpresa = ISNULL((SELECT  SUM(SaldoCapitalSoles) 
							   FROM #curListCartTap00
							   WHERE ccodusuana = @lcCodAsesor 
									 AND cCodTipCre = '12' 
									 AND cCodOficin = @lccodOfi
									 AND DFECPROCES = '2015-12-31'),0)
SET @lnSaldoPequeniaEmpresa = ISNULL((SELECT  SUM(SaldoCapitalSoles) 
							   FROM #curListCartTap00
							   WHERE ccodusuana = @lcCodAsesor 
									 AND cCodTipCre = '13' 
									 AND cCodOficin = @lccodOfi
									 AND DFECPROCES = '2015-12-31'),0)							 
	
INSERT INTO #curListRealMetas VALUES 
(@lcdesZona,  @lccodOficina , @lcdesOficina , @lcCodigoAsesor, 
@lcNombreAsesor ,@lcNivelAsesor , @lcTipoAsesor , @lcUltimoCargo,
@lcFecIng , @lcFecCes , @lcEstadoLaboral , @lnMesesLaborados,  
@lnSaldoCapitalAgo ,@lnSaldoCapitalSet , @lnSaldoCapitalOct ,
@lnSaldoCapitalNov ,@lnSaldoCapitalDic , @lnRatioMoraAgo, 
@lnRatioMoraSet ,@lnRatioMoraOct , @lnRatioMoraNov , 
@lnRatioMoraDic ,@lnCarteraAtrasadaAgo , @lnCarteraAtrasadaSet ,
@lnCarteraAtrasadaOct ,@lnCarteraAtrasadaNov , @lnCarteraAtrasadaDic ,
@lnTAPAgo ,@lnTAPSet , @lnTAPOct , @lnTAPNov , 
@lnTAPDic , @lnNumeroClientesAgo , @lnNumeroClientesSet , 
@lnNumeroClientesOct ,@lnNumeroClientesNov , @lnNumeroClientesDic , 
@lnMetaCarteraTotalAgo ,@lnMetaCarteraTotalSet , @lnMetaCarteraTotalOct ,
@lnMetaCarteraTotalNov , @lnMetaCarteraTotalDic , @lnMetaCarteraAtrasadaAgo ,
@lnMetaCarteraAtrasadaSet ,@lnMetaCarteraAtrasadaOct , @lnMetaCarteraAtrasadaNov , 
@lnMetaCarteraAtrasadaDic ,@lnMetaClientesAgo , @lnMetaClientesSet , 
@lnMetaClientesOct ,@lnMetaClientesNov , @lnMetaClientesDic, @lnSaldoMicroEmpresa, @lnSaldoConsumo, 
@lnSaldoHipotecario, @lnSaldoEmpSistFinan, @lnSaldoMedianaEmpresa, @lnSaldoPequeniaEmpresa) 

FETCH cCursor02 INTO @lccodOfi, @lcCodAsesor
END
CLOSE cCursor02
DEALLOCATE cCursor02

------------------------------------------------------------------------------------------------------------

SELECT * 
FROM #curListRealMetas
--WHERE cCodigoAsesor = 'BALIAG'
ORDER BY ccodOficina, cCodigoAsesor


/*

DROP TABLE #curListRealMetas
DROP TABLE #curListCartTap00
DROP TABLE #curListCartTap01
DROP TABLE #curListMetAsesor
DROP TABLE #curListTab
DROP TABLE #curCarAnaTot
DROP TABLE #curSalCarAna
DROP TABLE #curFinMes 		   


SELECT * FROM #curListMetAsesor

SELECT * FROM AgoSetOctDic2015 

SELECT * FROM #curListCartTap00

SELECT *
FROM AgoSetOctDic2015
WHERE Asesores = 'BALIAG' --@lcCodAsesor 
ORDER BY cCodOficin

SELECT * FROM #curListRealMetas 
WHERE cCodigoAsesor = 'BALIAG'
ORDER BY cCodigoAsesor 

DELETE FROM #curListRealMetas


SELECT *
FROM AgoSetOctDic2015
WHERE Asesores = @lcCodAsesor 


SELECT cCodOficin,Agencia, Asesores, COUNT(Asesores) 
FROM AgoSetOctDic2015
GROUP BY cCodOficin,Agencia, Asesores
--HAVING COUNT(Asesores)  > 1
ORDER BY Asesores
-- (1,109 row(s) affected)

-- BALIAG, CLLERE, DLLACZ, EAPARI, ECABAL, EJANAM, HQUINT, JCAMPO


SELECT  cCodOficin,Agencia,Asesores,Nombres,Condicion,SaldoTotal,
		SaldoVencido0107,SaldoVencido0815,SaldoVencido1630,SaldoVencido30MAS,
		SaldoVencido,SaldoJudicial,FechaProc,NumClientes,CarteraPromedioAsesor,
		Mora,CodigoParaGPI,Zona
FROM AgoSetOctDic2015
WHERE Asesores = @lcCodAsesor -- AND CodigoParaGPI = '2015/08'
ORDER BY FechaProc

*/