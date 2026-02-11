
/*
	
	Clientes Mediana y Gran empresa (tipo de crédito), que a la actualidad presenten créditos vigentes en dólares. 
	Conteniendo los siguientes datos: - Número de crédito. - Nombre del cliente. - Saldo desembolsado. - Saldo a la fecha. 
	- Agencia. - Nombre y # de RPM del asesor.

*/


SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) ='2016-06'	
GROUP BY nTipCamFij
) 

SELECT  		
	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), Dia = DAY(CRE.DFECDESCRE),
	NombreMes =DATENAME(MONTH, CRE.DFECDESCRE),	
	CodigoCliente = CLI.cCodCliente, CLIM.cCodSbs, CLIM.cNomCliente,
	CodigoCredito = CRE.cCodCtaCre, MontoOtorgado = CRE.nMonCapDes,	CRE.cCodTipMon,						 	 
	Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
			 END, 		
	MontoOtorgadoSoles = 				
			CASE cre.cCodTipMon
				WHEN '1' THEN CRE.nMonCapDes  
				WHEN '2' THEN CRE.nMonCapDes * @nTipCamb
			 END, 			 	
	SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCamb ELSE 1 END
									ELSE 0 END),				
	SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCamb ElSE 1 END
										ELSE 0 END),
	SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCamb ELSE 1 END
									ELSE 0 END),
	SaldoRefinanciado = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
										AND CRE.cCodRefina = 'S'
									THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCamb ELSE 1 END
									ELSE 0 END),				
	FechaDesembolso = LEFT(CAST(CRE.dFecDesCre as date),10),	
	CRE.cCodSolCre, -- CLI.cCondicCon, 
	-- Estado = CRE.cEstCreCon, 
	EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END,		
	--CRE.cCodTipCre, CRE.cCodProduc, CRE.cCodSubPro, 
	TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, 
	ProductoCrediticio = STC.cDesProCre, SubProductoCrediticio = STC.cDesSubcRE, 		
	CodigoAsesor = CRE.cCodUsuAna, NombreAsesor	= SP.cNomPerson, CRE.cCodOficin, Oficina = O.cDesOficin ,Zona = ZON.cAbrZona
	
-- INTO #curTab01		--	DROP TABLE #curTab01
FROM [KPYMCRECONVEN] CRE 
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
WHERE CRE.cEstCreCon IN ('F','H')						
	AND CRE.cCodTipCre IN ('05','06','07','08','09','10','11','12')
	AND CRE.cCodTipMon = 2	
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), DAY(CRE.DFECDESCRE)
