
/*

	Relación de todos los créditos desembolsados del 2016 , considerando los siguientes campos: 
	zona, agencia, asesor, estado de crédito, tipo de operación, modalidad, cliente, tipo de cliente, 
	tipo de crédito, sub producto, fecha de desembolso, monto, interés, % de interés, plazo, cuota y 
	la cantidad de IFIS que tiene cada cliente.

*/


SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = 1 --3.4700

SELECT  		
	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
	,NombreMes =DATENAME(MONTH, CRE.DFECDESCRE)	
	,CodSBS = CLIM.cCodSbs, DniRuc = ISNULL(CLIM.cNroDocIde, CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente
	,CLIM.cNomCliente AS 'NombreCliente'	
	,CodigoCredito = CRE.cCodCtaCre				
	,STC.cDesTipCre AS 'TipoCredito', STC.cDesSubcRE AS 'SubProductoCrediticio'
	,CRE.nMonCapDes  
	,Moneda =
	case cre.cCodTipMon
	 when '1' then  'SOLES'
	 when '2' then  'DOLARES'
	 end 
	,MontoDesembSoles = 				
	case cre.cCodTipMon
			 when '1' then CRE.nMonCapDes  
			 when '2' then CRE.nMonCapDes * @nTipCamb
			 end 					 			 							
	,TEM = CRE.nTasintCom	
	,InteresProgramadoSoles = CASE CRE.cCodTipMon 
									WHEN 1 THEN CRE.nMonIntPro 
									WHEN 2 THEN CRE.nMonIntPro * @nTipCamb 
								 END 
	,InteresPagadoSoles = CASE CRE.cCodTipMon 
									WHEN 1 THEN CRE.nMonIntPag 
									WHEN 2 THEN CRE.nMonIntPag * @nTipCamb 
								 END 	 				
	,InteresAlaFechaSoles = CASE CRE.cCodTipMon 
									WHEN 1 THEN CRE.nMonIntFec 
									WHEN 2 THEN CRE.nMonIntFec * @nTipCamb 
								 END 	
	,FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10)
	,FechaCancelacion = ISNULL(LEFT(CAST(CRE.dFecCulCre AS DATE),10),'') 	
	,CuotasAprobadas = CRE.nNumCuoApr	
	,PlazoDias = CRE.nNumDiaApr , DiasGracia = CRE.nNumDiaGra
	,FormaPagoDias= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)
	,Estado = CRE.cEstCreCon 
	,D.cCondicCon
	,EstadoCredito =
				 CASE CRE.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END	
	,ModalidadCrediticia = M.cDesModCre		
	,CodigoAsesor = CRE.cCodUsuAna , NombreAsesor = SP.cNomPerson 	
	,CRE.cCodOficin ,Oficina = O.cDesOficin, Zona = ZON.cAbrZona

INTO #curTab01			-- DROP TABLE #curTab01	

FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre			
	LEFT JOIN KPYTModCredit M
		ON M.cCodModCre = CRE.cCodModCre AND M.lConEstado = 1										
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente	

WHERE CRE.cEstCreCon IN ('F','H','G','I')					
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2016-01-01'
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) <= '2016-10-31'		
ORDER BY CRE.dFecDesCre 			
	
-- (251,626 row(s) affected)

-- SELECT * FROM #curTab01

CREATE NONCLUSTERED INDEX #curTab01_CodigoCredito_IXN ON #curTab01 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curTab01_CodSBS_IXN ON #curTab01 (CodSBS)


SELECT  P.CodSBS,
		Sep2016NroEnt = S.NCANENT, 
		Sep2016Calific = CASE S.CCLAFIN 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA'
							 END
INTO #curSBSSep2016		-- DROP TABLE #curSBSSep2016
FROM #curTab01 P
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae S 
		ON S.CCODSBS = P.CodSBS

-- (240,728 row(s) affected)
		
CREATE NONCLUSTERED INDEX #curSBSSep2016_CodSBS_IXN ON #curSBSSep2016 (CodSBS)	


SELECT  DISTINCT 
		CodSBS, Sep2016NroEnt, Sep2016Calific
INTO #curSBSSep201601
FROM #curSBSSep2016
ORDER BY CodSBS

CREATE NONCLUSTERED INDEX #curSBSSep201601_CodSBS_IXN ON #curSBSSep201601 (CodSBS)		


SELECT	P.*,
		Sep2016NroEnt = ISNULL(Sep2016NroEnt,0), Sep2016Calific = ISNULL(Sep2016Calific,'NO REGISTRA')		
INTO #curTab02
FROM #curTab01 P
	LEFT JOIN #curSBSSep201601 Sep2016
		ON Sep2016.CodSBS =  P.CodSBS				

-- (327,310 row(s) affected)

-- SELECT * FROM #curTab02

CREATE NONCLUSTERED INDEX #curTab02_CodigoCredito_IXN ON #curTab02 (CodigoCredito)	


ALTER TABLE #curTab02
ADD nTipCambio MONEY, dFecTipCam char(7)

------------------------------------------------------

--DECLARE @nTipCambio MONEY,	@dFecTipCam DATE	
-- Drop table #tc
SELECT * INTO #tc FROM (
SELECT dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) >='2015-10'
	AND LEFT(CAST(dFecTipCam AS DATE),7) <='2016-10' 
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 
) AS tmp

-- SELECT * FROM #tc

Declare @ccodcred varchar(18), @nTipCambio MONEY, @dFecTipCam char(7), @fecdes char(7)

Declare cTC11 CURSOR FOR	
	Select DISTINCT CodigoCredito FROM #curTab02 -- WHERE Anio = '2011'					
OPEN cTC11
FETCH cTC11 into @ccodcred
WHILE (@@FETCH_STATUS=0)
BEGIN	
						
	Set @fecdes = (Select RTRIM(left(cast(FechaDesembolso as date),7)) 
					from #curTab02 	
					Where CodigoCredito = @ccodcred)			

	Set @nTipCambio = (Select rtrim(nTipCambio) from #tc 
						where dFecTipCam = @fecdes)

	Set @dFecTipCam = (Select rtrim(dFecTipCam) from #tc 
						where dFecTipCam = @fecdes)				
								
	UPDATE #curTab02
	SET nTipCambio = @nTipCambio, dFecTipCam = @dFecTipCam
	WHERE CodigoCredito = @ccodcred																	
				
FETCH cTC11 INTO @ccodcred
END
CLOSE cTC11
DEALLOCATE cTC11	
			
------------------------------------------------------------

/*

SELECT * FROM #curTab02
ORDER BY FechaDesembolso

*/

-------------------------

SELECT  Anio = YEAR(B.dFecVenPag), Mes = MONTH (B.dFecVenPag), NombreMes = DATENAME(MONTH, B.dFecVenPag),
		A.cCodCtaCre, CodigoCliente = A.cCodCliente, NombreCliente = CLIM.cNomCliente, 
		cCodPlaPag, cNumCuoPla,  
		nDiaAtrCuo = CASE WHEN C.cEstCreCon = 'F' THEN  B.nDiaAtrCuo   
						  ELSE D.nDiaAtrIni + D.nNumDiaAtr   
					 END,  
		CapitalPagado = B.nMonCapPag, 
		InteresPagado = B.nMonIntPag, 
		MoraPagada = B.nMonMorPag, 
		GastoPagado = B.nMonGasPag,

		Cuotas = (B.nMonCapPag + B.nMonIntPag + B.nMonMorPag + B.nMonGasPag) ,
			
		cCodEstCuo,  dFecVenPag,  dFecPagCuo,  cEstCreCon,  
		DiasAtrasoPagos =	CASE WHEN C.cCodJudici = 'S' THEN 
								CASE WHEN B.cNumCuoPla = '001' THEN ISNULL(D.nDiaAtrIni,0) + ISNULL(D.nNumDiaAtr,0)
								ELSE B.nDiaVenCuo 
								END 
				ELSE B.nDiaVenCuo  
				END,
		T.CodigoCredito 
	
INTO #curPlanPagos00	-- DROP TABLE #curPlanPagos00
FROM GENMCRECLI  A  
	INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
		AND A.CCODULTPLA = B.CCODPLAPAG   	
	INNER JOIN KPYMCRECONVEN C  
		ON A.CCODCTACRE = C.CCODCTACRE    	
	LEFT JOIN KJUMCREJUDICI D  
		ON C.CCODCTACRE = D.CCODCTACRE   	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.cCodCliente
	INNER JOIN #curTab02 T
		ON T.CodigoCredito = A.CCODCTACRE

WHERE 	
	B.cCodEstPla <> 'X'
	AND B.cCodEstCuo = 'P'
	AND B.cCodClaCuo = 'NO'
	AND C.cEstCreCon IN ('F','H','G','I')

ORDER BY A.cCodCtaCre, B.cCodPlaPag , B.cNumCuoPla

-- 04
-- (2,052,118 row(s) affected)
-- SELECT * FROM #curPlanPagos00

CREATE NONCLUSTERED INDEX #curPlanPagos00_CodigoCredito_IXN ON #curPlanPagos00 (CodigoCredito)	


SELECT  cCodCtaCre, CuotasPagadas = MAX(CAST(cNumCuoPla AS NUMERIC(14,0))) , 
		PromedioCuotaPagada =  CAST( AVG (Cuotas) AS NUMERIC(14,2)) , 
		CapitalPagado = SUM(CapitalPagado) ,  InteresPagado = SUM(InteresPagado) , MoraPagada = SUM(MoraPagada) , 
		GastoPagado = SUM(GastoPagado) ,
		PromDiasAtraso = AVG(CASE WHEN DiasAtrasoPagos < 0 THEN 0 ELSE DiasAtrasoPagos END) , 
		MaxDiaAtraso =  MAX(DiasAtrasoPagos) 

INTO #curPlanPagos01	-- DROP TABLE #curPlanPagos01
FROM #curPlanPagos00
GROUP BY cCodCtaCre


-- SELECT * FROM #curPlanPagos01

-------------------------


SELECT	
		Anio, Mes, NombreMes, CodSBS, DniRuc, CodigoCliente, NombreCliente, CodigoCredito, TipoCredito,
		SubProductoCrediticio, nTipCambio, dFecTipCam, nMonCapDes, Moneda, 			
		MontoDesembolsadoSoles =	
			CASE 
				WHEN Moneda = 'SOLES' THEN nMonCapDes
				WHEN Moneda = 'DOLARES' THEN nMonCapDes * nTipCambio
			END,
		TEM,
		InteresProgramadoSoles = 
			CASE 
				WHEN Moneda = 'SOLES' THEN InteresProgramadoSoles
				WHEN Moneda = 'DOLARES' THEN InteresProgramadoSoles * nTipCambio
			END,
		InteresPagadoSoles =
			CASE 
				WHEN Moneda = 'SOLES' THEN InteresPagadoSoles
				WHEN Moneda = 'DOLARES' THEN InteresPagadoSoles * nTipCambio
			END,
		InteresAlaFechaSoles = 
			CASE 
				WHEN Moneda = 'SOLES' THEN InteresAlaFechaSoles
				WHEN Moneda = 'DOLARES' THEN InteresAlaFechaSoles * nTipCambio
			END,
		FechaDesembolso, FechaCancelacion, CuotasAprobadas, 
		PlazoDias, DiasGracia, FormaPagoDias,
		EstadoCredito, ModalidadCrediticia,
		CodigoAsesor, NombreAsesor, cCodOficin, Oficina, Zona, 
		PromDiasAtraso = ISNULL(B.PromDiasAtraso,0), MaxDiaAtraso = ISNULL(B.MaxDiaAtraso,0), 
		Sep2016NroEnt, Sep2016Calific	
--INTO #curTab03		-- DROP TABLE #curTab03
FROM #curTab02 
	LEFT JOIN #curPlanPagos01 B
		ON B.cCodCtaCre = CodigoCredito
ORDER BY FechaDesembolso

-- (251,626 row(s) affected)

DROP TABLE #curPlanPagos00
DROP TABLE #curPlanPagos01
DROP TABLE #curTab01
DROP TABLE #curTab02
DROP TABLE #tc
DROP TABLE #curSBSSep201601		
DROP TABLE #curSBSSep2016		
