/*
	BASE DE DATOS DE CREDITOS HIPOTECARIOS DESDE EL MES DE ENERO
*/

SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) = '2016-06'
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 
)


SELECT  		
	Anio= YEAR(CRE.dFecDesCre), Mes = MONTH (CRE.dFecDesCre), Dia = DAY(CRE.dFecDesCre),
	NombreMes = DATENAME(MONTH, CRE.dFecDesCre),	
	CodigoCliente = CLI.cCodCliente, -- CLIM.cCodSbs, 
	CLIM.cNomCliente,
	CodigoCredito = CRE.cCodCtaCre, CRE.cCodTipMon,				
	MontoOtorgado = CRE.nMonCapDes, 				
	Moneda =	CASE CRE.cCodTipMon 
					WHEN 1 THEN 'SOLES'
					WHEN 2 THEN 'DOLARES'
				END,					
	MontoOtorgadoSoles = 				
			CASE cre.cCodTipMon
				WHEN '1' THEN CRE.nMonCapDes  
				WHEN '2' THEN CRE.nMonCapDes * @nTipCamb
			 END, 				 			 	 
	FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10),	
	FechaCancelacion = LEFT(CAST(CRE.dFecCulCre AS DATE),10),
	-- CRE.cCodSolCre, -- CLI.cCondicCon, 
	-- Estado = CRE.cEstCreCon, 
	MontoBono  = ISNULL(DH.nMonBonCom,0),
	EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END,		
	--CRE.cCodTipCre, CRE.cCodProduc, CRE.cCodSubPro, 
	TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, 
	ProductoCrediticio = STC.cDesProCre, SubProductoCrediticio = STC.cDesSubcRE, 		
	CodigoAsesor = CRE.cCodUsuAna, NombreAsesor	= SP.cNomPerson, CRE.cCodOficin, Oficina = O.cDesOficin ,Zona = ZON.cAbrZona
	
INTO #curTab01		--	DROP TABLE #curTab01

FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 									
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon
	LEFT JOIN KPYDDatAdiHip DH
		ON DH.cCodSolCre = CRE.cCodSolCre	
WHERE CRE.cEstCreCon IN ('F','H','G','I')
	--AND LEFT(CAST(CRE.dFecCulCre AS DATE),10) >= '2014-01-01'
	AND CRE.cCodTipCre = '04'
	--AND CLI.cCodCliente = '107012504683'			
ORDER BY YEAR(CRE.dFecDesCre), MONTH (CRE.dFecDesCre), DAY(CRE.dFecDesCre)


-- SELECT * FROM #curTab01		-- (5,119 row(s) affected)


ALTER TABLE #curTab01
ADD ModalidadBono CHAR(3)



--------------------DETERMINAR -------------------------------
DECLARE @ccodcred CHAR(18), @lcModo CHAR(4)
DECLARE cPlan CURSOR FOR	
				
	SELECT CodigoCredito FROM #curTab01				

OPEN cPlan
FETCH cPlan INTO @ccodcred
WHILE (@@FETCH_STATUS=0)
BEGIN					
									
SET @lcModo = 
	(SELECT TOP 1 cCodClaCuo
	 FROM KPYDPLANPAGCRE
	 WHERE cCodCtaCre = @ccodcred
		 		AND cCodPlaPag = (SELECT MAX(cCodPlaPag) 
		 						  FROM KPYDPLANPAGCRE
								  WHERE cCodCtaCre = @ccodcred)
									AND cCodClaCuo =	'BP')							 

IF @lcModo IS NULL 
	BEGIN
	UPDATE #curTab01
	SET ModalidadBono	=	'BBP'	
	WHERE CodigoCredito = @ccodcred
	END 
	ELSE
								 
	UPDATE #curTab01
	SET ModalidadBono	=	'PBP'	
	WHERE CodigoCredito = @ccodcred
					
FETCH cPlan INTO @ccodcred
END
CLOSE cPlan
DEALLOCATE cPlan
-------------------------------------------------------------


SELECT * FROM #curTab01


-- DROP TABLE #curTab01