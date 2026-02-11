
/*
	
	CREDITOS HIPOTECARIOS VIGENTES A LA FECHA:; DEBE INDICAR AGENCIA, DIAS PROMEDIO DE ATRASO, MONTO DESEMBOLSADO, ASESOR, 
	NOMBRE DEL CLIENTE, DNI, FECHA DE DESEMBOLSO, TIPO DE CREDITO

*/

SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-10-01'				
				)

SELECT	
		Anio =  YEAR(CRE.dFecDesCre), Mes = DATENAME(MONTH,CRE.dFecDesCre),
		CLI.cCodCliente AS 'CodigoCliente', NroDocumento = CLIM.cNroDocIde,						
		CLIM.cNomCliente AS 'NombreCliente', CRE.cCodCtaCre,
		STC.cDesTipCre AS 'TipoCredito', STC.cDesSubTip AS 'SubTipoCredito', STC.cDesProCre AS 'ProductoCrediticio', 			 
		STC.cDesSubcRE AS 'SubProductoCrediticio', 	
		MontoDesembolso = CRE.nMonCapDes,
		Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				  END, 		
		TipoCambio = @nTipCambio,
		MontoDesembolsoSoles = 
					case cre.cCodTipMon
					WHEN '1' THEN CRE.nMonCapDes
					WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
					END,		
		SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
									THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
										* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),
		SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END),
		SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),											
		TEM = CRE.nTasintCom, PlazoCuotaEnDias = CRE.nNumDiaApr, CuotasAprobadas = CRE.nNumCuoApr,				 														 
		FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10) ,										
		EstadoCredito =
				 CASE CRE.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
		CodigoAsesor = CRE.cCodUsuAna , NombreAsesor = SP.cNomPerson ,	
		CRE.cCodOficin ,Oficina = O.cDesOficin, Zona = ZON.cAbrZona
	

FROM KPYMCRECONVEN CRE
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	
	INNER JOIN  CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	LEFT JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon	 
	INNER JOIN GENTOficinas O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna	
	LEFT JOIN [KPYTConCredit] D		
		ON D.cCondicCon = CLI.cCondicCon	

WHERE CRE.cEstCreCon IN ('F','H')
	AND CRE.cCodTipCre = '04'

ORDER BY YEAR(CRE.dFecDesCre), MONTH(CRE.dFecDesCre)

-- 3268