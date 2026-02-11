
SELECT  * 		
FROM GENMKardex 
WHERE cCodTipKar IN ('KPY','KJU')
      AND cCodEstTrx = 'N'
      AND cCodTipOpe IN ('1002','1077')
      AND dFecKardex BETWEEN '2016.06.01' AND '2016.07.31'
      AND cCodTipMon = '1'
--GROUP BY dFecKardex,cCodTipMon
	  AND cCodCuenta = '107002101009844773'
ORDER BY 1


SELECT  dFecKardex = CAST(dFecKardex AS DATE), 	Operacion = COUNT(cCodKardex)	
FROM GENMKardex 
WHERE cCodTipKar IN ('KPY','KJU')
      AND cCodEstTrx = 'N'
      AND cCodTipOpe IN ('1002','1077')
      AND dFecKardex BETWEEN '2016.06.01' AND '2016.07.31'
      AND cCodTipMon = '1'
	  AND cCodCuenta = '107002101009844773'
GROUP BY dFecKardex,cCodTipMon	  
ORDER BY 1


-- SOLES

SELECT dFecKardex = CAST(dFecKardex AS DATE), Operacion = COUNT(cCodKardex)
FROM GENMKardex 
WHERE cCodTipKar IN ('KPY','KJU')
      AND cCodEstTrx = 'N'
      AND cCodTipOpe IN ('1002','1077')
      AND dFecKardex BETWEEN '2016.06.01' AND '2016.07.31'
      AND cCodTipMon = '1'
GROUP BY dFecKardex,cCodTipMon
ORDER BY 1
 
-- SALDO CAPITAL - 
-- 35MILLO

-- DOLARES 
 
SELECT dFecKardex = CAST(dFecKardex AS DATE), Operacion = COUNT(cCodKardex)
FROM GENMKardex 
WHERE cCodTipKar IN ('KPY','KJU')
      AND cCodEstTrx = 'N'
      AND cCodTipOpe IN ('1002','1077')
      AND dFecKardex BETWEEN '2016.06.01' AND '2016.07.31'
      AND cCodTipMon = '2'
GROUP BY dFecKardex,cCodTipMon
ORDER BY 1
