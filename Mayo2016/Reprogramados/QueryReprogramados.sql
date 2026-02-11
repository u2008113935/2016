
SET LANGUAGE spanish;


SELECT AÑO= YEAR(dFecAprCre), MES= MONTH(dFecAprCre),cCtaCreRef
INTO #CURREP
FROM KPYDCreRefina A
       INNER JOIN KPYMSolicitud B
             ON A.cCodSolCre = B.cCodSolCre 
WHERE cMotCamPla = 2 
       AND CIndPrePag = 'N'
       AND cCodEstRef = 'R'

-- (10,350 row(s) affected)

/*
SELECT nTipCambio = nTipCamFij, LEFT(CAST(dFecTipCam AS DATE),10)
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2011-01-01'
*/

SELECT  AÑO,B.CCODCTACRE, --ccodtipmon,
		SaldoCapital = CASE ccodtipmon
						WHEN '1' THEN nmonsalcap
						WHEN '2' THEN nmonsalcap * 2.8090
						END
INTO #cur2010
FROM #CURREP A
       INNER JOIN SOFCMAC_HIST_DIARIO..KPYHSalCarTot_20101231 B
             ON A.cCtaCreRef = B.CCODCTACRE
WHERE AÑO = '2010'        

-- SELECT * FROM #cur2010

/*
SELECT nTipCambio = nTipCamFij, LEFT(CAST(dFecTipCam AS DATE),10)
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2012-01-01'
*/

SELECT  AÑO,B.CCODCTACRE, -- ccodtipmon,
		SaldoCapital = CASE ccodtipmon
						WHEN '1' THEN nmonsalcap
						WHEN '2' THEN nmonsalcap * 2.6960
						END
INTO #cur2011
FROM #CURREP A
       INNER JOIN SOFCMAC_HIST_DIARIO..KPYHSalCarTot_20111231 B
             ON A.cCtaCreRef = B.CCODCTACRE
WHERE AÑO = '2011' 

/*
SELECT nTipCambio = nTipCamFij, LEFT(CAST(dFecTipCam AS DATE),10)
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2013-01-01'
*/

SELECT  AÑO,B.CCODCTACRE, --ccodtipmon,
		SaldoCapital = CASE ccodtipmon
						WHEN '1' THEN nmonsalcap
						WHEN '2' THEN nmonsalcap * 2.5500
						END
INTO #cur2012
FROM #CURREP A
       INNER JOIN SOFCMAC_HIST_DIARIO..KPYHSalCarTot_20121231 B
             ON A.cCtaCreRef = B.CCODCTACRE
WHERE AÑO = '2012' 

/*
SELECT nTipCambio = nTipCamFij, LEFT(CAST(dFecTipCam AS DATE),10)
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2014-01-01'
*/

SELECT  AÑO,B.CCODCTACRE, --ccodtipmon,
		SaldoCapital = CASE ccodtipmon
						WHEN '1' THEN nmonsalcap
						WHEN '2' THEN nmonsalcap * 2.7950
						END
INTO #cur2013
FROM #CURREP A
       INNER JOIN KPYHSalCarTot B
             ON A.cCtaCreRef = B.CCODCTACRE
WHERE AÑO = '2013' 
       AND B.dFecProces = '20131231'

/*
SELECT nTipCambio = nTipCamFij, LEFT(CAST(dFecTipCam AS DATE),10)
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2015-01-01'
*/

SELECT  AÑO,B.CCODCTACRE, --ccodtipmon,nmonsalcap
		SaldoCapital = CASE ccodtipmon
						WHEN '1' THEN nmonsalcap
						WHEN '2' THEN nmonsalcap * 2.9860
						END
INTO #cur2014
FROM #CURREP A
       INNER JOIN KPYHSalCarTot B
             ON A.cCtaCreRef = B.CCODCTACRE
WHERE AÑO = '2014' 
       AND B.dFecProces = '20141231'

/*
SELECT nTipCambio = nTipCamFij, LEFT(CAST(dFecTipCam AS DATE),10)
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-01-01'
*/

SELECT  AÑO,B.CCODCTACRE,--ccodtipmon
		SaldoCapital = CASE ccodtipmon
						WHEN '1' THEN nmonsalcap
						WHEN '2' THEN nmonsalcap * 3.4110
						END
INTO #cur2015
FROM #CURREP A
       INNER JOIN KPYHSalCarTot B
             ON A.cCtaCreRef = B.CCODCTACRE
WHERE AÑO = '2015' 
       AND B.dFecProces = '20151231'

/*
SELECT nTipCambio = nTipCamFij, LEFT(CAST(dFecTipCam AS DATE),10)
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-04-01'
*/

SELECT  AÑO,B.CCODCTACRE, --ccodtipmon
		SaldoCapital = CASE ccodtipmon
						WHEN '1' THEN nmonsalcap
						WHEN '2' THEN nmonsalcap * 3.3260
						END
INTO #cur2016
FROM #CURREP A
       INNER JOIN KPYHSalCarTot B
             ON A.cCtaCreRef = B.CCODCTACRE
WHERE AÑO = '2016' 
       AND B.dFecProces = '20160331'


SELECT SaldoCapital = sum(SaldoCapital)  FROM #cur2016
SELECT SaldoCapital = sum(SaldoCapital)  FROM #cur2015
SELECT SaldoCapital = sum(SaldoCapital)  FROM #cur2014
SELECT SaldoCapital = sum(SaldoCapital)  FROM #cur2013
SELECT SaldoCapital = sum(SaldoCapital)  FROM #cur2012
SELECT SaldoCapital = sum(SaldoCapital)  FROM #cur2011
SELECT SaldoCapital = sum(SaldoCapital)  FROM #cur2010

SELECT SaldoCapital = sum(SaldoCapital)  FROM #cur2016
 
SELECT * FROM #cur2015
SELECT * FROM #cur2014
SELECT * FROM #cur2013
SELECT * FROM #cur2012
SELECT * FROM #cur2011
SELECT * FROM #cur2010


DROP TABLE #CURREP
DROP TABLE #cur2016 
DROP TABLE #cur2015
DROP TABLE #cur2014
DROP TABLE #cur2013
DROP TABLE #cur2012
DROP TABLE #cur2011
DROP TABLE #cur2010