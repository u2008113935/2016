SELECT * FROM ComCartera


DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
	SELECT nTipCambio = nTipCamFij
	FROM [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.GENTTipCambio
	WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2015-12-31')

SELECT  C.ccodctacre, C.cCodTipCre, C.ccodtipmon, SaldoCapital = (C.nMonCapDes - C.nMonCapPag),
		MONEDA = CASE C.ccodtipmon 
					WHEN 1 THEN 'SOLES'
					WHEN 2 THEN 'DOLARES'
				 END,	
		SaldoCapitalenSoles = 
				CASE C.cCodTipMon
					WHEN '1' THEN (C.nMonCapDes - C.nMonCapPag)
					WHEN '2' THEN @nTipCambio * (C.nMonCapDes - C.nMonCapPag)
				END,		
		FecDesCre = LEFT(CAST(C.dFecDesCre AS DATE),10),
		TasaInteres =	C.nTasintCom,
		TEA	  	    = CAST( ROUND((POWER(((C.nTasintCom / 100 ) + 1 ), 12)-1) * 100 , 6)	 AS NUMERIC(14,6)),
		C.cCodUsuAna, C.cCodOficin, Oficina = O.cDesOficin,
		EstadoCredito =
			CASE C.cEstCreCon
			 WHEN 'G' THEN 'CANCELADO' 
			 ELSE D.cDesConCre
			END				
INTO #curListCartTap00
FROM [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.KPYMCRECONVEN C	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.GENMCRECLI B
		ON C.CCODCTACRE = B.CCODCTACRE	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.[GENTOficinas] O 
		ON O.cCodOficin = C.cCodOficin and O.lConEstado = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.[KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon			 	
WHERE C.cCodUsuAna COLLATE SQL_Latin1_General_CP1_CI_AS IN (SELECT DISTINCT ccodperson FROM ComCartera)
	AND C.CESTCRECON IN ('F','H')
ORDER BY LEFT(CAST(C.dFecDesCre AS DATE),10)


SELECT cCodOficin,Oficina
FROM #curListCartTap00
WHERE cCodUsuAna = 'BGRANA'
GROUP BY cCodOficin,Oficina


SELECT cCodTipCre, SalCapenSoles = SUM(SaldoCapitalenSoles)
FROM #curListCartTap00
WHERE cCodUsuAna = 'VGASPA'
GROUP BY cCodTipCre


SELECT *
FROM #curListCartTap00
WHERE cCodUsuAna = 'BGRANA'


SELECT * 
FROM #curComCartera01
WHERE ccodperson = 'VGASPA'


ALTER TABLE ComCartera
ADD cCodOficina CHAR(3),
nSaldoMicroEmpresa NUMERIC(14,4), nSaldoConsumo NUMERIC(14,4), nSaldoHipotecario NUMERIC(14,4),
nSaldoEmpSistFinan NUMERIC(14,4), nSaldoMedianaEmpresa NUMERIC(14,4), nSaldoPequeniaEmpresa NUMERIC(14,4)

SELECT  A.ccodperson, A.cnomperson, A.TipoAsesor, A.UIltimoCargo, cCodOficina = O.cCodOficin, A.Oficina, 
		A.Zona, A.NnotaFinalSet, A.NnotaFinalOct, A.NnotaFinalNov, A.NnotaFinalDic, A.Suma, A.Promedio,
		A.MesesLab, A.nSaldoMicroEmpresa, A.nSaldoConsumo, A.nSaldoHipotecario, A.nSaldoEmpSistFinan, 
		A.nSaldoMedianaEmpresa, A.nSaldoPequeniaEmpresa		
INTO #curComCartera01
FROM ComCartera A	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.[GENTOficinas] O 
		ON O.cDesOficin COLLATE SQL_Latin1_General_CP1_CI_AS = A.Oficina 
			AND O.lConEstado = '1'

/*
ALTER TABLE ComCartera
DROP COLUMN nSaldoMicroEmpresa , nSaldoConsumo , nSaldoHipotecario ,
nSaldoEmpSistFinan , nSaldoMedianaEmpresa , nSaldoPequeniaEmpresa 
*/


DECLARE 
@lnSaldoMicroEmpresa NUMERIC(14,4), @lnSaldoConsumo NUMERIC(14,4), @lnSaldoHipotecario NUMERIC(14,4),
@lnSaldoEmpSistFinan NUMERIC(14,4), @lnSaldoMedianaEmpresa NUMERIC(14,4), 
@lnSaldoPequeniaEmpresa NUMERIC(14,4), @lcCodAsesor CHAR(6), @lcCodOfi CHAR(3)

DECLARE cCursor000 CURSOR FOR	

SELECT ccodperson,cCodOficina FROM #curComCartera01 GROUP BY ccodperson,cCodOficina

/*
SET @lcCodAsesor = 'BGRANA'
SET @lcCodOfi = '036'
*/
			
OPEN cCursor000
FETCH cCursor000 INTO @lcCodAsesor, @lcCodOfi
WHILE (@@FETCH_STATUS=0)
BEGIN	

SET @lnSaldoMicroEmpresa = ISNULL((SELECT  SUM(SaldoCapitalenSoles) 
									FROM #curListCartTap00
									WHERE ccodusuana = @lcCodAsesor 
										AND cCodTipCre = '02' 
										AND cCodOficin = @lcCodOfi),0)
SET @lnSaldoConsumo = ISNULL((SELECT  SUM(SaldoCapitalenSoles) 
							  FROM #curListCartTap00
							  WHERE ccodusuana = @lcCodAsesor 
									AND cCodTipCre = '03' 
									AND cCodOficin = @lcCodOfi),0)
SET @lnSaldoHipotecario = ISNULL((SELECT  SUM(SaldoCapitalenSoles) 
							      FROM #curListCartTap00
							      WHERE ccodusuana = @lcCodAsesor 
										AND cCodTipCre = '04' 
										AND cCodOficin = @lcCodOfi),0)
SET @lnSaldoEmpSistFinan = ISNULL((SELECT  SUM(SaldoCapitalenSoles) 
							   FROM #curListCartTap00
							   WHERE ccodusuana = @lcCodAsesor 
									 AND cCodTipCre = '09' 
									 AND cCodOficin = @lcCodOfi),0)
SET @lnSaldoMedianaEmpresa = ISNULL((SELECT  SUM(SaldoCapitalenSoles) 
							   FROM #curListCartTap00
							   WHERE ccodusuana = @lcCodAsesor 
									 AND cCodTipCre = '12' 
									 AND cCodOficin = @lcCodOfi),0)
SET @lnSaldoPequeniaEmpresa = ISNULL((SELECT  SUM(SaldoCapitalenSoles) 
							   FROM #curListCartTap00
							   WHERE ccodusuana = @lcCodAsesor 
									 AND cCodTipCre = '13' 
									 AND cCodOficin = @lcCodOfi),0)							 

UPDATE #curComCartera01
SET nSaldoMicroEmpresa	= @lnSaldoMicroEmpresa,
	nSaldoConsumo = @lnSaldoConsumo,
	nSaldoHipotecario = @lnSaldoHipotecario,
	nSaldoEmpSistFinan = @lnSaldoEmpSistFinan,
	nSaldoMedianaEmpresa = @lnSaldoMedianaEmpresa, 
	nSaldoPequeniaEmpresa = @lnSaldoPequeniaEmpresa
WHERE ccodperson = @lcCodAsesor AND cCodOficina = @lcCodOfi

FETCH cCursor000 INTO @lcCodAsesor, @lcCodOfi
END
CLOSE cCursor000
DEALLOCATE cCursor000

/*
	SELECT * FROM #curComCartera01 WHERE ccodperson = 'BGRANA'
*/