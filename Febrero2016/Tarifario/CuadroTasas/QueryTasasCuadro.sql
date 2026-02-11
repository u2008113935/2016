
/*
SELECT * FROM [KPYTSUBTIPCRE] 
WHERE lEstado = '1'

SELECT *
FROM KPYMLinFinCre
WHERE cCodTipCre = '03'
       AND cCodProduc = '01'      
       AND cCodSubPro = '01'


SELECT *
FROM KPYDTasLinFin
WHERE nNroLinFin = '267'
       AND cCodOficin = '002'
       AND cCodConven = 'xxxxxx'

SELECT TOP 10 * FROM KPYMLinFinCre WHERE lConEstado = '1'
SELECT TOP 10 * FROM KPYDTasLinFin WHERE lConEstado = '1'

*/
-----------------------------------------------------------------------

SELECT 
	A.*
FROM KPYMLinFinCre A
WHERE A.lConEstado = '1'


SELECT  
	A.nNroLinFin, A.cDesLinFin, A.cCodTipMon, A.cCodTipCre, A.cCodProduc, A.cCodSubPro,
	A.cCodModCre, A.cCodTipRec, A.cCodRecurs
FROM KPYMLinFinCre A
WHERE A.lConEstado = '1'


SELECT  
	A.nNroLinFin, A.nNroTasApl, A.cCodConven, A.cCodTipTas, A.nTasMorato, A.nTasCompen,
		A.nTasIntMin, A.nTasIntMax,	A.cCodOficin, A.nNumRanMon, A.nGruRanMon, A.nDetRanMon, 
		A.nNumRanPla, A.nGruRanPla,	A.nDetRanPla, A.dFecVigenc, A.dFecModifi
FROM KPYDTasLinFin A
WHERE A.lConEstado = '1' 
	AND A.nNroLinFin = '251'


SELECT * FROM KPYTModCredit
SELECT * FROM KPYTTipRecurs
SELECT * FROM KPYDRecurso


SELECT 	
	A.nNroLinFin, A.cDesLinFin, A.cCodTipMon, A.cCodTipCre, A.cCodProduc, A.cCodSubPro,
	A.cCodModCre, M.cDesModCre, A.cCodTipRec, T.cDesTipRec, A.cCodRecurs, R.cDesRecurs, 
	--D.cCodTipCre, D.cCodProduc, D.cCodSubPro, 
	D.cDesTipCre, D.cDesSubTip, D.cDesProCre,
	D.cDesSubCre		
INTO #curListTari01				 -- DROP TABLE #curListTari01
FROM KPYMLinFinCre A
	INNER JOIN [KPYTSUBTIPCRE] D
		ON D.cCodTipCre = A.cCodTipCre 
		AND D.cCodProduc = A.cCodProduc 
		AND D.cCodSubPro = A.cCodSubPro 
		AND D.lEstado = '1'
	INNER JOIN KPYTModCredit M
		ON M.cCodModCre = A.cCodModCre
		AND M.lConEstado = '1'
	INNER JOIN KPYTTipRecurs T
		ON T.cCodTipRec = A.cCodTipRec
		AND T.lConEstado = '1'
	INNER JOIN KPYDRecurso R
		ON R.cCodRecurs = A.cCodRecurs
		AND R.cCodTipRec = A.cCodTipRec
		AND R.lConEstado = '1'
WHERE   A.lConEstado = '1'
ORDER BY A.cCodTipCre

			
SELECT * FROM #curListTari01
-- 248
		   
---------------------------------------------------------

/*

SELECT * FROM #curListTari01

SELECT A.*
FROM #curListTari01 A  -- 250
	INNER JOIN KPYDTasLinFin B
		ON B.nNroLinFin = A.nNroLinFin
*/	

/*
SELECT  nNroLinFin, nNroTasApl, cCodConven, cCodTipTas, nTasMorato, nTasCompen,
		nTasIntMin,	nTasIntMax,	cCodOficin 
FROM KPYDTasLinFin
WHERE nNroLinFin = '376' AND lConEstado = '1' AND cCodOficin = '001'
ORDER BY cCodOficin
*/

/*
SELECT * FROM #curListTari01
ORDER BY nNroLinFin
-- 250
*/

SELECT TOP 20 * FROM KPYDTasLinFin

SELECT * FROM #curListTari01

--------------------------------------------------------------------------------------------

SELECT  A.nNroLinFin, A.nNroTasApl, A.cCodConven, A.cCodTipTas, A.nTasMorato, A.nTasCompen,
		A.nTasIntMin, A.nTasIntMax,	A.cCodOficin, A.nNumRanMon, A.nGruRanMon, A.nDetRanMon, 
		A.nNumRanPla, A.nGruRanPla,	A.nDetRanPla,		 
		B.cDesLinFin, B.cCodTipMon, 
		--B.cCodTipCre, B.cCodProduc, B.cCodSubPro, B.cCodModCre, B.cCodTipRec, B.cCodRecurs, 
		B.cDesTipCre, B.cDesSubTip, B.cDesProCre,
		B.cDesSubCre,
		A.dFecVigenc, A.dFecModifi
INTO #curListTari02				-- DROP TABLE #curListTari02
FROM KPYDTasLinFin A
	INNER JOIN #curListTari01 B
		ON B.nNroLinFin = A.nNroLinFin
WHERE A.lConEstado = '1' 
	AND cCodOficin IN ('051','002','025')
	--AND B.nNroLinFin = '251' 	
	--AND A.dFecVigenc >= '2017-01-01'
ORDER BY A.nNroLinFin, A.nNumRanMon,A.cCodOficin

-- (256,318 row(s) affected)

SELECT * FROM #curListTari02

/*
SELECT * FROM #curListTari02
WHERE nNumRanMon = '572'

SELECT nNumRanMon,nGruRanMon,nNumDetRan,nValMinMon,nValMaxMon
FROM KPYDRanMonTasCre
WHERE lEstDetMon = '1' AND nNumRanMon = '572'

SELECT nNumRanPla,	nGruRanPla,	nNumDetRan,	nValMinPla, nValMaxPla
FROM KPYDRanPlaTasCre 
WHERE nNumRanPla = '12075' AND nNumDetRan = '24150'
*/

--****************************************************************

/*
SELECT TOP 20 * FROM KPYDRanMonTasCre
SELECT TOP 20 * FROM KPYDRanPlaTasCre WHERE lEstDetPla = 1
*/

SELECT * FROM KPYDRanMonTasCre WHERE lEstDetMon = '1'
SELECT * FROM KPYDRanPlaTasCre WHERE lEstDetPla = '1'




SELECT  A.nNroLinFin, A.nNroTasApl, A.cCodConven, A.cCodTipTas, A.nTasMorato, A.nTasCompen,
		A.nTasIntMin, A.nTasIntMax, A.cCodOficin, A.nNumRanMon, A.nGruRanMon, A.nDetRanMon,
		A.nNumRanPla, A.nGruRanPla, A.nDetRanPla, A.cDesLinFin, A.cCodTipMon, A.cDesTipCre,
		A.cDesSubTip, A.cDesProCre, A.cDesSubCre,
		B.nValMinMon, B.nValMaxMon,
		C.nValMinPla, C.nValMaxPla
--INTO #curListTari03				-- DROP TABLE #curListTari03
FROM #curListTari02 A
	INNER JOIN KPYDRanMonTasCre B
		ON B.nNumRanMon =  A.nNumRanMon 
		AND B.lEstDetMon = '1'
	INNER JOIN KPYDRanPlaTasCre C
		ON C.nNumRanPla = A.nNumRanPla  
		AND C.nNumDetRan = A.nDetRanPla
		AND C.lEstDetPla = '1'
--WHERE A.nNumRanMon = '572'
--WHERE A.cCodOficin = '002' --AND A.nNroLinFin = '251'
ORDER BY A.nNroLinFin, A.nNroTasApl

-- 1,519,352

------------------------------------------------------------

-- SELECT * FROM #curListTari03

CREATE NONCLUSTERED INDEX #curListTari03_cCodOficin_IXN ON #curListTari03 (cCodOficin)

SELECT 
	A.cCodOficin, O.cDesOficin,
	A.cDesLinFin, A.cCodTipMon, A.cDesTipCre, A.cDesSubTip,	A.cDesProCre, A.cDesSubCre,
	A.cCodTipTas, A.nTasMorato,	A.nTasCompen, A.nTasIntMin,	A.nTasIntMax,
	A.nValMinMon, A.nValMaxMon, A.nValMinPla, A.nValMaxPla
FROM #curListTari03 A
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin 
		AND O.lConEstado = '1'	
ORDER BY A.cCodOficin


--===============================================================
/*
	
	DROP TABLE #curListTari02
	DROP TABLE #curListTari01	

*/

/* 
SELECT TOP 100  *
FROM KPYDRanMonTasCre
 
SELECT TOP 100  *
FROM KPYDRanPlaTasCre
 */