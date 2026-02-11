
SELECT cCodCtaCre=cCodCtaCre, dFecDesCre=CAST(dFecDesCre AS date), dFecCulCre=CAST(dFecCulCre AS date), cCodTipCre=cCodTipCre, 
	cCodProduc=cCodProduc, cCodSubPro=cCodSubPro, cEstCreCon=cEstCreCon, MESES=DATEDIFF(MONTH,dFecDesCre,ISNULL(dFecCulCre,GETDATE())), 
	cCodFecMes=CAST(YEAR(dFecDesCre) AS char(4))+RIGHT('0'+CAST(MONTH(dFecDesCre) AS VARchar(2)),2), 
	nNumCuoApr=nNumCuoApr, nNumDiaApr=nNumDiaApr, nNumDiaGra=nNumDiaGra, cCodOficin=cCodOficin
INTO #CARETRA01	--	DROP TABLE #CARETRA01
--	SELECT COUNT(*)	--	SELECT TOP 20 CAST(dFecDesCre AS date),*
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.KPYMCRECONVEN
WHERE dFecDesCre BETWEEN '2005.01.01' AND '2010.12.31'--2012
AND cEstCreCon IN ('F','G','H','I')

CREATE NONCLUSTERED INDEX #CARETRA01_cCodCtaCre_cCodFecMes ON #CARETRA01(cCodCtaCre,cCodFecMes)

SELECT B.cCodCliente, A.cCodCtaCre, A.dFecDesCre, A.MESES, MESESOTORGA=DATEDIFF(MONTH,A.dFecDesCre,B.dFecCulCre), A.dFecCulCre, 
dFecPlaOtorga=CAST(B.dFecCulCre AS date), cCodTipCre=ISNULL(B.cCodTipCre,A.cCodTipCre), cCodProduc=ISNULL(B.cCodProduc,A.cCodProduc), 
cCodSubPro=ISNULL(B.cCodSubPro,A.cCodSubPro), cCodOficin=ISNULL(B.cCodOficin,A.cCodOficin), A.cEstCreCon, A.nNumCuoApr, A.nNumDiaApr, A.nNumDiaGra
INTO #CARTERA02	--	DROP TABLE #CARTERA02
FROM #CARETRA01 A
	LEFT JOIN URIMDETCARTERA B
		ON A.cCodCtaCre=B.cCodCtaCre
			AND A.cCodFecMes=B.cCodFecMes

UPDATE #CARTERA02
SET dFecPlaOtorga=DATEADD(DAY,nNumCuoApr*nNumDiaApr+nNumDiaGra,dFecDesCre)
WHERE cCodCliente IS NULL


UPDATE #CARTERA02
SET MESESOTORGA=DATEDIFF(MONTH,dFecDesCre,dFecPlaOtorga)
WHERE cCodCliente IS NULL



SELECT *,DIFERENCIA=MESESOTORGA-MESES
,PLAZO=CASE WHEN MESES < 13 THEN 'CORTO'
		   WHEN MESES BETWEEN 13 AND 60 THEN 'MEDIA'
		   WHEN MESES > 60 THEN 'LARGO'
		   ELSE 'NO DEF'
	END
FROM #CARTERA02
WHERE cCodTipCre='04'
ORDER BY 16 DESC


