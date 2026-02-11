/*

Data de clientes que han trabajado créditos vehiculares y que ya hayan 
cancelado dichos créditos de las agencias: Canto Grande, San Juan de Lurigancho y Los Olivos.
Adicionalmente se solicita que la data este filtrada de la siguiente manera:

PARAMETROS:
- CLIENTES CON MAXIMO 2 ENTIDADES INCLUIDA LA CAJA.
- 100% NORMAL
- DESTINO DE CREDITO ADQUISICIÓN DE ACTIVO FIJO Y VEHICULARES.
- MONEDA NACIONAL Y EXTRANJERA

*/

-------------------------------------------------------------------------------------------
			
SET LANGUAGE SPANISH;		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-04-01')

SELECT  Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH(CRE.DFECDESCRE) ,NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), CLIM.cCodSbs,
		CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente ,CRE.cCodSolCre , CodigoCredito = CRE.cCodCtaCre,				
		TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre, 
		SubProductoCrediticio = STC.cDesSubcRE, MontoDesembolso = CRE.nMonCapDes,
		Moneda = CASE CRE.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				  END 
		,TipoCambio = @nTipCambio
		,MontoDesembolsoenSoles = CASE cre.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
									END						
		,SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) * CASE WHEN CRE.cCodTipMon = '2' 
																 THEN @nTipCambio ELSE 1 END
					   ELSE 0 END)		
		,SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
						THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
												   THEN @nTipCambio ElSE 1 END
					  ELSE 0 END)
		,SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2'
																			THEN @nTipCambio ELSE 1 END
					  ELSE 0 END)
		,SaldoRefinanciado = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0  AND CRE.cCodRefina = 'S'
							THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
													THEN @nTipCambio ELSE 1 END
					  ELSE 0 END)					
		,TEM = CRE.nTasintCom ,PlazoCuotaEnDias = CRE.nNumDiaApr ,CuotasAprobadas = CRE.nNumCuoApr ,DiasGracia = CRE.nNumDiaGra
		,PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
		,EstadoCredito =	CASE CRE.cEstCreCon
							WHEN 'G' THEN 'CANCELADO' 
							ELSE D.cDesConCre
							END,
		DiasdeMora = CRE.nDiaAtrCre, FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10), 
		DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA'), CodigoAsesor = CRE.cCodUsuAna , NombreAsesor = SP.cNomPerson, 
		Oficina = O.cDesOficin, Zona = ZON.cDesZona, D2.cDescriDes, DD.cDesTipDes 
INTO #curTab01 							
FROM [KPYMCRECONVEN] CRE 
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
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

	INNER JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre  = CRE.cCodDesCre AND D2.lConEstado = 1														
	INNER JOIN KPYMSolicitud AA
		ON AA.cCodSolCre  =	CRE.cCodSolCre
	INNER JOIN KPYDTipDesCre DET 						   
		ON DET.ccodsolcre = AA.ccodsolcre				             				
	INNER JOIN KPYTTipDesCre DD				   
		ON DD.cCodDesCre = CRE.cCodDesCre AND DD.cCodTipDes  =   DET.cCodTipDes AND	DD.lEstTipDes	=	'1'				
WHERE CRE.cEstCreCon IN ('G') AND (DD.cDesTipDes LIKE '%VEHI%' OR DD.cDesTipDes LIKE '%MAQUI%')				
		AND O.cCodOficin IN ('023','034','039')
ORDER BY YEAR(CRE.DFECDESCRE), MONTH(CRE.DFECDESCRE)


/*
SELECT * FROM #curTab01
DROP TABLE #curTab01
*/

SELECT  A.CCODSBS, A.NCANENT ,A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4, A.CCLAFIN 
INTO #curSbs00
FROM [HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae A														
WHERE   A.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS IN (SELECT DISTINCT cCodSbs FROM #curTab01 )						
		AND A.CCLAFIN = 0	AND NCANENT <= 2
ORDER BY A.CCODSBS


/*
SELECT * FROM #curSbs00
DROP TABLE #curSbs00
*/

SELECT A.* , NroEntidades = B.NCANENT
FROM #curTab01 A
	INNER JOIN #curSbs00 B
		ON B.CCODSBS = A.cCodSbs
ORDER BY A.Anio, A.Mes


/*
	
	DROP TABLE #curTab01
	DROP TABLE #curSbs00

*/
