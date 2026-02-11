
/*
	
	SELECT  B.*
	FROM KPYDPLANPAGCRE  B  
	WHERE B.CCODCTACRE = '107002101010913176'

*/

DECLARE		@lnTipCambio NUMERIC(14,4)					
		
SET @lnTipCambio = 
(SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10)  = '2016-09-01')	

SELECT  
		C.cCodTipCre , C.cCodProduc , C.cCodSubPro ,
		TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre ,
		A.cCodCtaCre,
		SaldoCap = (CASE 
						WHEN C.cEstCreCon IN ('F', 'H') THEN (C.nMonCapDes - C.nMonCapPag)  								
						ELSE 0 
					 END),				
		InteresProgramado = B.nMonIntPro , InteresPagado = B.nMonIntPag ,
		TipoMoneda			=
		CASE C.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
		END , 	  
		cCodPlaPag,  cNumCuoPla,  
		SaldoCapSoles = (CASE 
						WHEN C.cEstCreCon IN ('F', 'H') THEN (C.nMonCapDes - C.nMonCapPag) * 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),				
		InteresProgramadoSoles = CASE C.cCodTipMon 
									WHEN 1 THEN B.nMonIntPro 
									WHEN 2 THEN B.nMonIntPro * @lnTipCambio 
								 END ,		 
		InteresPagadoSoles = CASE C.cCodTipMon 
									WHEN 1 THEN B.nMonIntPag 
									WHEN 2 THEN B.nMonIntPag * @lnTipCambio 
								 END ,
		nDiaAtrCuo = Case When C.cEstCreCon = 'F' Then  B.nDiaAtrCuo   
							  Else D.nDiaAtrIni + D.nNumDiaAtr   
						 End,  
		cCodEstCuo, FechaVencimiento = LEFT(CAST(dFecVenPag AS DATE),10), FechaPago = LEFT(CAST(dFecPagCuo AS DATE),10) , cEstCreCon,  
		DIA =	CASE 
					WHEN C.cCodJudici = 'S' THEN 
												CASE 
													WHEN B.cNumCuoPla = '001' THEN ISNULL(D.nDiaAtrIni,0) + ISNULL(D.nNumDiaAtr,0)
													ELSE B.nDiaVenCuo 
												END 
					ELSE B.nDiaVenCuo  
				END			
INTO #curCalendario00		-- DROP TABLE #curCalendario00
FROM GENMCRECLI  A  
	 INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
			AND A.CCODULTPLA = B.CCODPLAPAG   
	 INNER JOIN KPYMCRECONVEN C  
		ON A.CCODCTACRE = C.CCODCTACRE    
	 LEFT JOIN KJUMCREJUDICI D  
		ON C.CCODCTACRE = D.CCODCTACRE 
	 INNER JOIN [KPYTSUBTIPCRE] STC
		ON C.cCodTipCre = STC.cCodTipCre AND C.cCodProduc = STC.cCodProduc 
			AND C.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'  
			 
WHERE 
		-- C.CCODCTACRE = '107002101010913176' AND -- @ccodcred
		B.cCodEstPla <> 'X'
		AND B.cCodClaCuo = 'NO'
		AND C.cEstCreCon = 'F'
		--AND LEFT(CAST(B.dFecVenPag AS DATE),7) <= '2016-08'
		--AND LEFT(CAST(B.dFecVenPag AS DATE),7) >= '2016-07'
		AND LEFT(CAST(B.dFecVenPag AS DATE),7) = '2016-08'
		-- AND C.cCodTipCre = '02'
ORDER BY B.cCodPlaPag , B.cNumCuoPla


-- 02

/*
	SELECT * FROM #curCalendario00
	-- (226,365 row(s) affected)
*/

SET LANGUAGE SPANISH;

SELECT 
		Anio = YEAR(FechaVencimiento) , Mes =  MONTH(FechaVencimiento) , NombreMes = DATENAME (MONTH,FechaVencimiento) ,
		cCodTipCre , cCodProduc , cCodSubPro , 
		TipoCredito	, ProductoCredito ,	SubProductoCredito , cCodCtaCre , SaldoCap , InteresProgramado , InteresPagado ,	
		TipoMoneda , SaldoCapSoles , InteresProgramadoSoles , InteresPagadoSoles , FechaVencimiento , FechaPago
INTO #curCalendario01	-- DROP TABLE #curCalendario01
FROM #curCalendario00

-- (226,365 row(s) affected)


SELECT  
		-- Anio , Mes , NombreMes ,   
		cCodTipCre, TipoCredito	, ProductoCredito ,	SubProductoCredito , TipoMoneda , 
		SaldoCap =  SUM(SaldoCap) , InteresProgramado =  SUM(InteresProgramado) , InteresPagado = SUM (InteresPagado) ,	
		SaldoCapSoles = SUM(SaldoCapSoles) , InteresProgramadoSoles = SUM(InteresProgramadoSoles) , 
		InteresPagadoSoles = SUM(InteresPagadoSoles) 
		-- FechaVencimiento , FechaPago
FROM #curCalendario01
--WHERE cCodTipCre = '02'
GROUP BY cCodTipCre , TipoCredito	, ProductoCredito ,	SubProductoCredito , TipoMoneda
ORDER BY cCodTipCre , TipoCredito	, ProductoCredito ,	SubProductoCredito , TipoMoneda


/*
	
	DROP TABLE #curCalendario00
	DROP TABLE #curCalendario01

*/