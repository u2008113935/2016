
/*
	
	Identificar a los clientes que cuentan con créditos con saldo capital en Dólares en Micro y Pequeña Empresa. 
	
*/

SET LANGUAGE spanish;	

DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-06-01')	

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
	SaldoCapitalDolares = (CASE 
						WHEN CRE.cEstCreCon IN ('F', 'H') THEN CRE.nMonCapDes - CRE.nMonCapPag
						ELSE 0 END),
	TipoCambio	= @nTipCambio,
	SaldoCapitalSoles = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
							THEN (CRE.nMonCapDes - CRE.nMonCapPag)  * CASE WHEN CRE.cCodTipMon = '2' 
																			THEN @nTipCambio ELSE 1 END
						  ELSE 0 END),
	FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10),	
	-- CRE.cCodSolCre, -- CLI.cCondicCon, 
	-- Estado = CRE.cEstCreCon, 
	EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END,		
	CRE.cCodTipCre, CRE.cCodProduc, CRE.cCodSubPro, 
	TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, 
	ProductoCrediticio = STC.cDesProCre, SubProductoCrediticio = STC.cDesSubcRE, 		
	CodigoAsesor = CRE.cCodUsuAna, NombreAsesor	= SP.cNomPerson, CRE.cCodOficin, Oficina = O.cDesOficin 
	
INTO #curTab01		--	DROP TABLE #curTab01

FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	
	LEFT JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 									
		ON CLIM.cCodCliente = CLI.cCodCliente
	LEFT JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	LEFT JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon
WHERE CRE.cEstCreCon IN ('F','H')  						
	AND CRE.cCodTipCre IN ('02','13') 
	AND CRE.cCodTipMon = '2'				
	AND (CRE.nMonCapDes - CRE.nMonCapPag) > 0
ORDER BY YEAR(CRE.dFecDesCre), MONTH (CRE.dFecDesCre), DAY(CRE.dFecDesCre)


----------------

SELECT * FROM #curTab01

--02

SELECT  CodTipCre			=	ISNULL(cCodTipCre,'CO'),
		TipoCredito			=	ISNULL(TipoCredito,'CONSOLIDADO'),	
	    SaldoCapitalDolares	=	SUM(SaldoCapitalDolares),
		SaldoCapitalSoles	=	SUM(SaldoCapitalSoles),
	    CuentaCreditos		=	COUNT(CodigoCredito),								  							
	    NumeroClientes		=	COUNT(DISTINCT CodigoCliente)							  	   	
FROM #curTab01
GROUP BY GROUPING SETS((cCodTipCre,TipoCredito),())


--03
SELECT  CodTipCre			=	ISNULL(cCodTipCre,'CO'),
		TipoCredito			=	ISNULL(TipoCredito,'CONSOLIDADO'),
		cCodOficin,
		Oficina,
	    SaldoCapitalDolares	=	SUM(SaldoCapitalDolares),
		SaldoCapitalSoles	=	SUM(SaldoCapitalSoles),
	    CuentaCreditos		=	COUNT(CodigoCredito),								  							
	    NumeroClientes		=	COUNT(DISTINCT CodigoCliente)							  	   	
FROM #curTab01
GROUP BY GROUPING SETS((cCodTipCre,TipoCredito,cCodOficin,Oficina),())
ORDER BY cCodTipCre, cCodOficin

---------------

SELECT  		
	Anio= YEAR(CRE.dFecDesCre), Mes = MONTH (CRE.dFecDesCre), Dia = DAY(CRE.dFecDesCre),
	NombreMes = DATENAME(MONTH, CRE.dFecDesCre),	
	CodigoCliente = CLI.cCodCliente, -- CLIM.cCodSbs, 
	CodigoCredito = CRE.cCodCtaCre, CRE.cCodTipMon,				
	MontoOtorgado = CRE.nMonCapDes, 				
	Moneda =	CASE CRE.cCodTipMon 
					WHEN 1 THEN 'SOLES'
					WHEN 2 THEN 'DOLARES'
				END,											 			 	 	
	SaldoCapital = (CASE 
						WHEN CRE.cEstCreCon IN ('F', 'H') THEN CRE.nMonCapDes - CRE.nMonCapPag
						ELSE 0 END),		
	FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10),		
	CRE.cCodTipCre, CRE.cCodProduc, CRE.cCodSubPro, CRE.cCodOficin
	
-- INTO #curTab01		--	DROP TABLE #curTab01

FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	

WHERE CRE.cEstCreCon IN ('F','H')  						
	AND CRE.cCodTipCre IN ('02','13') 
	AND CRE.cCodTipMon = 2				
	AND (CRE.nMonCapDes - CRE.nMonCapPag) > 0
	and CRE.cCodOficin = '016'

	select * from [GENTOficinas] where cCodOficin = '016'