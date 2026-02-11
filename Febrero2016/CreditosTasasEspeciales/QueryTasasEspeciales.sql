/*
	Crédito otorgado con tasa especiales ( cliente , monto, tipo de producto, sub producto,
	fecha de desembolso, estado, saldo capital, agencia)
*/

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-03-01')	



SELECT	Anio	=	YEAR(CRE.DFECDESCRE) ,Mes				=	MONTH (CRE.DFECDESCRE),
		NombreMes			=	DATENAME(month, CRE.DFECDESCRE),	
		CodigoCliente		=	CLI.cCodCliente	,NombreCliente		=	CLIM.cNomCliente,								
		CodigoCredito		=	CRE.cCodCtaCre,																				
		MontoDesembSoles	= 
		CASE cre.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
		END,								
		TEM = CRE.nTasintCom,
		DetalleTipoTasa =
		CASE CRE.cTipTasCom
			WHEN 'TM' THEN 'ESPECIAL MAYOR'
			WHEN 'TT' THEN 'DE TABLA'
			WHEN 'TM' THEN 'DE ADMINISTRAC'
			WHEN 'TJ' THEN 'DE JEFATURA'
			WHEN 'TG' THEN 'DE GERENCIA'
			WHEN 'ES' THEN 'GER OPE/FINAN'
			ELSE CRE.cTipTasCom 
		END,			
		TipoCredito			=	STC.cDesTipCre, 
		SubTipoCredito			=	STC.cDesSubTip, 			 
		ProductoCrediticio		=	STC.cDesProCre,  			 
		SubProductoCrediticio	=	STC.cDesSubcRE,  												
		SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),		
		nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END),
		SaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),						
		DiasdeMora = CRE.nDiaAtrCre, 	
		PlazoCuotaEnDias	= CRE.nNumDiaApr,
		CuotasAprobadas	= CRE.nNumCuoApr,
		DiasGracia			= CRE.nNumDiaGra,
		PlazoTotalEnDias	= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra),	
		FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10), 
		TipoMoneda			=
		CASE CRE.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
		END, 	
		EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END,		
		CodAsesorActual		=	CRE.cCodUsuAna, 
		NombreAsesorActual	=	SP.cNomPerson, 	
		Oficina = O.cDesOficin	,Zona = ZON.cAbrZona , CRE.cCodSolCre
INTO #curListCred00
FROM [KPYMCRECONVEN] CRE 
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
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
		AND CRE.cTipTasCom = 'TM'												
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)


/*
	SELECT * FROM #curListCred00 A
		-- (49,930 row(s) affected)
*/


SELECT  A.*,
		TipoActa = ISNULL(N.cCodTipAct,'SN'), 
		DetalleTipoActa = ISNULL(N.cDesTipAct,'SIN NIVEL'), 
		DesCorta = ISNULL(N.cDesCorta, 'SIN NIVEL')
FROM #curListCred00 A
	INNER JOIN KPYMSolicitud S
		ON S.cCodSolCre = A.cCodSolCre
	INNER JOIN KPYTTipActa N
		ON N.cCodTipAct = S.cCodTipAct 
		AND N.cCodOficin = S.cCodOficin
		AND N.lConEstado = 1
ORDER BY Anio, Mes


/*
	
	SELECT TOP 10 * FROM KPYTTipActa
	SELECT TOP 10 * FROM KPYMSolicitud

	DROP TABLE #curListCred00

*/