USE SOFCMACHYO_DIARIO_TARDE
GO

DECLARE @X_cCodPeriod CHAR(7)='2014/03'
DECLARE @X_dFecProcesI DATE='2014.03.01'
DECLARE @X_dFecProcesF DATE='2014.03.31'
--	'2014/07'

--	SELECCION DE DESEMBOLSOS EN TABLA HISTORICA
SELECT cCodClient, cCodSolCre, cCodCtaCre, cCodTipMon, nMonCapDes, cCodTipCre, cCodProduc, cCodSubPro, dFecDesCre=CAST(dFecHorDes AS DATE)
INTO #CARTERA	--	DROP TABLE #CARTERA	--	SELECT COUNT(*) FROM #CARTERA	--	SELECT TOP 20 *
FROM KpyHTieDes
WHERE cCodPeriod=@X_cCodPeriod

--	creditos resultantes de fusiones
SELECT DISTINCT B.cCodCliente, A.cCodSolCre, A.cCtaCreRef, A.dFecModCta
INTO #FUSIONES	--	DROP TABLE #FUSIONES	--	SELECT * FROM #FUSIONES
FROM KPYDCreRefina A
	INNER JOIN GENMCreCli B
		ON A.cCtaCreRef=B.cCodCtaCre
WHERE A.dFecModCta BETWEEN @X_dFecProcesI AND DATEADD(DAY,-1,@X_dFecProcesF)
AND A.cCodEstRef='R' AND A.cMotCamPla=3 AND A.cIndFusCre='S' 
	INSERT INTO #CARTERA
	SELECT A.cCodCliente, A.cCodSolCre, A.cCtaCreRef, B.cCodMoneda, B.nMonAprCre, B.cCodTipCre, B.cCodProduc, B.cCodSubPro, dFecDesCre=CAST(A.dFecModCta AS DATE)
	FROM #FUSIONES A
		INNER JOIN KPYMSOLICITUD B
			ON A.CCODSOLCRE=B.CCODSOLCRE

--	creditos no considerados
SELECT DISTINCT C.cCodCliente, A.cCodSolCre, A.cCodCtaCre, A.dFecDesCre
INTO #FALTANTES	--	DROP TABLE #FALTANTES	--	SELECT * FROM #FALTANTES
FROM KPYMCRECONVEN A
	LEFT JOIN #CARTERA B
		ON A.cCodCtaCre=B.cCodCtaCre
	INNER JOIN GENMCreCli C
		ON A.cCodCtaCre=C.cCodCtaCre
WHERE A.dFecDesCre BETWEEN @X_dFecProcesI AND DATEADD(DAY,-1,@X_dFecProcesF)
AND B.cCodCtaCre IS NULL

	INSERT INTO #CARTERA
	SELECT A.cCodCliente, A.cCodSolCre, A.cCodCtaCre, B.cCodMoneda, B.nMonAprCre, B.cCodTipCre, B.cCodProduc, B.cCodSubPro, dFecDesCre=CAST(A.dFecDesCre AS DATE)
	FROM #FALTANTES A
		INNER JOIN KPYMSOLICITUD B
			ON A.CCODSOLCRE=B.CCODSOLCRE

DECLARE @X_nTipCamFij MONEY= (SELECT nTipCamFij FROM GENTTipCambio WHERE dFecTipCam=@X_dFecProcesF)

--	SELECCION DE DATOS AL CIERRE
DECLARE @X_valor1 INT=0
SELECT @X_valor1=CASE 
					WHEN @X_cCodPeriod='2014/01' THEN 2 
					WHEN @X_cCodPeriod='2014/08' THEN -1
					--WHEN @X_cCodPeriod='2014/07' THEN 30
					ELSE 0 
				 END

SELECT cCodCtaCre, cCodTipMon, cCodTipCre, cCodProduc, cCodSubPro, cCodOficin, dFecProces --	SELECT MIN(dFecProces)
INTO #HISTORICO01	--	DROP TABLE #HISTORICO01	--	SELECT TOP 20 *
FROM KPYHSalCarTot
WHERE dFecProces BETWEEN @X_dFecProcesI AND DATEADD(DAY,@X_valor1,@X_dFecProcesF)--@X_dFecProcesF
AND cEstCreCon IN ('F','G','H','I')



SELECT ccodctacre, dFecProces=MAX(dFecProces)
INTO #SELECCION01	--	DROP TABLE #SELECCION01	--	SELECT COUNT(*) FROM #SELECCION01
FROM #HISTORICO01
GROUP BY ccodctacre

--	SELECCION DE INFORMACION AL MOMENTO DEL CIERRE
SELECT A.*
INTO #HISTORICO02	--	DROP TABLE #HISTORICO02	--	SELECT COUNT(*) FROM #HISTORICO02	--	208493
FROM #HISTORICO01 A
	INNER JOIN #SELECCION01 B
		ON A.ccodctacre=B.ccodctacre
			AND A.dFecProces=B.dFecProces

SELECT DISTINCT A.cCodClient, A.cCodSolCre, A.cCodCtaCre, A.cCodTipMon, nMonCapDes=CASE WHEN A.cCodTipMon='1' THEN A.nMonCapDes ELSE A.nMonCapDes*@X_nTipCamFij END,
B.cCodTipCre, B.cCodProduc, B.cCodSubPro, B.cCodOficin, A.dFecDesCre
INTO #CARTERA02	--	DROP TABLE #CARTERA02	--	SELECT COUNT(*) FROM #CARTERA02		--15243
FROM #CARTERA A	--	SELECT COUNT(*) FROM #CARTERA
	INNER JOIN #HISTORICO02 B
		ON A.cCodCtaCre=B.ccodctacre

CREATE CLUSTERED INDEX #CARTERA02_cCodCtaCre ON #CARTERA02(cCodCtaCre)

	/* CASOS ESPECIALES ENCONTRADOS */
	UPDATE #CARTERA02
	SET cCodTipCre='12' ,cCodProduc='02', cCodSubPro='01'
	WHERE cCodCtaCre='107002101007582532' AND @X_cCodPeriod ='2013/10'
	--	12	2013-11-04 00:00:00.000	ESTE CREDITO ESTA MAL CLASIFICADO
	
	UPDATE #CARTERA02
	SET cCodProduc='02'
	WHERE cCodTipCre='03' AND cCodProduc='03' AND cCodSubPro='14' AND @X_cCodPeriod='2013/03'
	--	02	2013-04-02 00:00:00.000

	UPDATE #CARTERA02
	SET cCodTipCre='02'
	WHERE cCodCtaCre='107009101004966259' AND @X_cCodPeriod='2014/01'
	--	12	2013-02-02 00:00:00.000	ESTE CREDITO ESTA MAL CLASIFICADO

	UPDATE #CARTERA02
	SET cCodTipCre='02'
	WHERE cCodCtaCre='107042101000898894' AND @X_cCodPeriod='2014/03'
	--	13	2014-04-01 00:00:00.000	ESTE CREDITO ESTA MAL CLASIFICADO

	UPDATE #CARTERA02
	SET nMonCapDes=204783.87
	WHERE cCodCtaCre='107014101003466370' AND @X_cCodPeriod='2014/10'
	--	ESTE CREDITO SE DESEMBOLSO CON MAS SALDO

	UPDATE #CARTERA02
	SET cCodTipCre='12'
	WHERE cCodCtaCre='107010101004698843' AND @X_cCodPeriod='2014/11'
	--	02	2014-11-30 00:00:00.000	ESTE CREDITO ESTA MAL CLASIFICADO
	
	IF @X_cCodPeriod='2014/07'	--	EN ESTE PERIODO HUBIERON MUCHOS CAMBIOS
	BEGIN		
		SELECT cCodCtaCre, cCodTipCre, cCodProduc, cCodSubPro
		INTO #RIESGOS
		FROM [HYO00413\PRUEBAS].SOFCMACHYO_RIESGOS.DBO.URIMDETCARTERA	--	SELECT TOP 20 * FROM [HYO00413\PRUEBAS].SOFCMACHYO_RIESGOS.DBO.URIMDETCARTERA
		WHERE cCodFecMes='201407'

		UPDATE A
		SET A.cCodTipCre=B.cCodTipCre
		FROM #CARTERA02 A
			INNER JOIN #RIESGOS B
				ON A.cCodCtaCre=B.cCodCtaCre
		WHERE A.cCodTipCre!=B.cCodTipCre
	END


	
SELECT cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon, nMonDes=SUM(nMonCapDes), nNumCtaDes=COUNT(*)	--	SELECT TOP 20 *
FROM #CARTERA02	--	SELECT COUNT(*) FROM #CARTERA02
--WHERE cCodTipCre='03'
GROUP BY cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon
HAVING SUM(nMonCapDes)>0
ORDER BY cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon


SELECT A.*, B.cTipTasCom, C.nNumCuoApr, C.nPlaAprCre, C.nTasIntCom	--	SELECT TOP 20 C.*
FROM #CARTERA02 A
	INNER JOIN KPYMCRECONVEN B
		ON A.cCodCtaCre=B.cCodCtaCre
	LEFT JOIN KPYMSolicitud C
		ON B.cCodSolCre=C.cCodSolCre
ORDER BY A.dFecDesCre

--	select top 20 * from kpymcreconven

--SELECT cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon, cCodOficin, nMonDes=SUM(nMonCapDes), nNumCtaDes=COUNT(*)	--	SELECT TOP 20 *
--FROM #CARTERA02
--WHERE cCodTipCre+cCodProduc+cCodSubPro='130201'
--AND cCodTipMon='1'
--GROUP BY cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon, cCodOficin
--HAVING SUM(nMonCapDes)>0
--ORDER BY cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon, cCodOficin

--SELECT nMonCapDes,* FROM KPYMCRECONVEN
--WHERE dFecDesCre BETWEEN '2013.05.01' AND '2013.05.31'
--AND nMonCapDes='337736.5'
--ORDER BY 1

--SELECT cCodCtaCre, cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon, cCodOficin, nMonCapDes
--FROM #CARTERA02
--WHERE cCodTipCre+cCodProduc+cCodSubPro='130201'
--AND cCodTipMon='1'
--AND cCodOficin='014'
----AND nMonCapDes='500'
--AND cCodCtaCre IN (SELECT cCtaCreRef FROM #FUSIONES)
--ORDER BY nMonCapDes, cCodCtaCre


--SELECT nMonCapDes,* FROM KPYMCRECONVEN
--WHERE cCodCtaCre='107014101003466370'


/*
USE G_PEI
GO
DECLARE @X_cCodPeriod CHAR(7)='2014/07'

SELECT cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon, nMonDes, nNumCtaDes	--	SELECT TOP 20 *
FROM RPYHEstCarCre
WHERE cCodPeriodo=@X_cCodPeriod
AND cCodTipCre!='99'
AND cCodProduc!='99'
AND cCodSubPro!='99'
AND cCodOficin='000'
AND cCodTipMon!='3'
AND cCodTipCre+cCodProduc+cCodSubPro!='031316'
AND nMonDes>0
ORDER BY cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon

SELECT cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon, cCodOficin, nMonDes, nNumCtaDes	--	SELECT TOP 20 *
FROM RPYHEstCarCre
WHERE cCodPeriodo='2014/07'
AND cCodTipCre!='99'
AND cCodProduc!='99'
AND cCodSubPro!='99'
AND cCodOficin!='000'
AND cCodTipMon='1'
--AND cCodTipCre+cCodProduc+cCodSubPro='130201'
AND cCodTipCre+cCodProduc+cCodSubPro!='031316'
AND nMonDes>0
ORDER BY cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon, cCodOficin


/*

SELECT cCodTipCre, cCodTipMon, nMonDes, nNumCtaDes	--	SELECT TOP 20 *
FROM RPYHEstCarCre
WHERE cCodPeriodo=@X_cCodPeriod
AND cCodTipCre!='99'
AND cCodProduc='99'
AND cCodOficin='000'
AND cCodTipMon!='3'
AND nMonDes>0
ORDER BY cCodTipCre, cCodTipMon


SELECT cCodTipCre, cCodTipMon, nMonDes, nNumCtaDes	--	SELECT TOP 20 *
FROM RPYHEstCarCre
WHERE cCodPeriodo=@X_cCodPeriod
AND cCodTipCre='03'
AND cCodProduc='13'
AND cCodSubPro='16'
AND cCodOficin='000'

*/

*/
