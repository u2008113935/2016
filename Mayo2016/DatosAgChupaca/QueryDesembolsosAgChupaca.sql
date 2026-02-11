
SET LANGUAGE spanish;		
DECLARE @nTipCambio MONEY					
SET @nTipCambio = (SELECT nTipCambio = nTipCamFij
					FROM GENTTipCambio
					WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2015-11-01')	

SELECT  Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
		CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes, CRE.cCodTipMon,
		Moneda = CASE CRE.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END, 
		TipoCambio = @nTipCambio,
		MontoDesembolsoSoles =	CASE CRE.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
									END,		
		FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10), CRE.cCodUsuAna, NombreAsesor = SP.cNomPerson,
		CRE.cCodConven, Campania = ISNULL(Co.cDesConven,'NO REGISTRA') 
--INTO #curLisDes
FROM [KPYMCRECONVEN] CRE 
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre		
	LEFT JOIN KPYMConvenios Co
		ON Co.cCodConven = CRE.cCodConven --AND Co.cCodEstCon = 'A'	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna		
WHERE   CRE.cEstCreCon IN ('F','H','G','I') 
		AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) BETWEEN '2015-11-01' AND '2015-11-30'
		AND CRE.cCodOficin = '013'
ORDER BY CRE.DFECDESCRE

-- 473 SEP 2015
-- 479 oct 2015

-- (1,412 row(s) affected)


-- SELECT * FROM GENTOficinas WHERE cDesOficin LIKE '%CHUPACA%'
