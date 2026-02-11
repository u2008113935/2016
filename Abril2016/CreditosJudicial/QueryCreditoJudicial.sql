
/*
	El detalle de los créditos que pasaron a judicial de cata uno (cliente, saldo, zonificación y situación de cobranza de cada uno, 
	la fecha en que pasaron a judicial).

*/

/*

SELECT  TOP 10 *
FROM KJUMCreJudici
WHERE  cCodCreJud = 'H'


SELECT cCodCreJud
FROM KJUMCreJudici
GROUP BY cCodCreJud

*/

--------------------------------------------------------------------------------------------------------------------------------

SET LANGUAGE spanish;

DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-04-01')	


SELECT 
	Anio = YEAR(J.dFecIngJud), Mes = MONTH (J.dFecIngJud), NombreMes = DATENAME(MONTH, J.dFecIngJud), 
	FecIngJud = LEFT(CAST(J.dFecIngJud AS DATE),10), 
	CodigoCliente = B.cCodCliente, NombreCliente = CLIM.cNomCliente,	
	CodigoCredito = A.cCodCtaCre, A.cCodCtaCre, J.cCodCreJud , 
	TipoCredito = STC.cDesTipCre , SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre, 
	SubProductoCrediticio = STC.cDesSubcRE,  	
	EstadoCredito = CASE A.cEstCreCon
						WHEN 'G' THEN 'CANCELADO' 
						ELSE D.cDesConCre
					END,	
	SaldoCapital = (CASE WHEN A.cEstCreCon IN ('F', 'H')
					THEN (A.nMonCapDes - A.nMonCapPag) 
							* CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),				
	SaldoVencido = (CASE WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0
									THEN A.nMonSalVen * CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END),
	SaldoJudicial = (CASE WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen 
										* CASE WHEN A.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),
	PlazoCuotaEnDias = A.nNumDiaApr, CuotasAprobadas = A.nNumCuoApr, DiasGracia = A.nNumDiaGra, 
	PlazoTotalEnDias = ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra), DiasdeMora = A.nDiaAtrCre, 	
	MontoCapitalPagado = A.nMonCapPag , MontoInteresAprobado = A.nMonIntPro, MontoInteresAlaFecha = A.nMonIntFec, 
	MontoInteresPagado = A.nMonIntPag, CodigoAsesor = A.cCodUsuAna, NombreAsesor = SP.cNomPerson, Oficina = O.cDesOficin,	
	Zona = ZON.cDesZona		
FROM [KPYMCRECONVEN] A (NOLOCK)		
	INNER JOIN [GENMCRECLI] B 
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN KJUMCreJudici J
		ON J.cCodCtaCre = A.cCodCtaCre
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon
	LEFT JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = B.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
			AND A.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
WHERE J.cCodCreJud IN ('H','F')
	  AND A.cCodUsuAna  IN (
'GAYALA', 'FPACHE', 'ORODRI', 'CALEGR', 'IMERCA', 'OCARDE', 'MCORIS', 'ACOAQU', 'EJARAC', 'EBERNA', 'BQUISP', 'PTICON', 'MGARRI', 
'JQUERE', 'RLEOND', 'ELOARD', 'RTICSE', 'JPIMEN', 'MMANDA', 'IROJAS', 'MFLORE', 'APROSO', 'JPRADO', 'GQUISP', 'PDELCA', 'OGARAY', 
'LPOMAH', 'RJURAD', 'RGALAR', 'ACAJAN', 'JLEVAN', 'OHUAMA', 'RFRANC', 'LOBISP', 'LSEGUR', 'MTURPO', 'MURETA', 'EHUARC', 'ACCASO', 
'LALBOR', 'JHUAYN', 'SGUERR', 'LVALDI', 'MVILLA', 'MLASTR', 'AMATOS', 'DLEMOS', 'NDELAC', 'OESPIN', 'NCASTR')
ORDER BY YEAR(J.dFecIngJud), MONTH (J.dFecIngJud)


/*

SELECT * FROM [KPYTConCredit]

SELECT * FROM KPYTEstCreCon EC

*/


SELECT 
		cCodPerson, cCodOficin, cNomPerson, FechaCese = LEFT(CAST(dFecCesIns AS DATE),10)
FROM sipmpersonal 
WHERE cCodPerson IN (
'ACAJAN', 'ACCASO', 'ACOAQU', 'AMATOS', 'APROSO', 'BQUISP', 'CALEGR', 'DLEMOS', 'EBERNA', 'EHUARC', 'EJARAC', 'ELOARD',
'FPACHE', 'GAYALA', 'GQUISP', 'IMERCA', 'IROJAS', 'JHUAYN', 'JLEVAN', 'JPIMEN', 'JPRADO', 'JQUERE', 'LALBOR', 'LOBISP',
'LPOMAH', 'LSEGUR', 'LVALDI', 'MCORIS', 'MFLORE', 'MGARRI', 'MLASTR', 'MMANDA', 'MTURPO', 'MURETA', 'MVILLA', 'NCASTR',
'NDELAC', 'OCARDE', 'OESPIN', 'OGARAY', 'OHUAMA', 'ORODRI', 'PDELCA', 'PTICON', 'RFRANC', 'RGALAR', 'RJURAD', 'RLEOND',
'RTICSE', 'SGUERR')
ORDER BY cCodPerson



SELECT  Zona = ZON.cDesZona, 
		Oficina = O.cDesOficin, P.cCodPerson, P.cNomPerson, NroDocumento = P.cNumDocIde,  -- P.cCodAreaCmac, 
		Email = CO.cCorreoEle, 
		R.cDesAreaCmac,  
		-- B.cCodGruPer, 
		UltimoCargo		= B.cDesCarPer , 
		FecIng	= LEFT(CAST(P.dFecIngIns AS DATE),10), 
		FecCes	= ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),''),		
		EstadoLaboral	= CASE P.cCodEstPer
							WHEN 'C' THEN 'CESADO'
							WHEN 'A' THEN 'VIGENTE'
							ELSE 'NO INDICA'
						  END		
		,R.cCodAreaCmac, B.cCodGruPer
		,MesesLaborados  = DATEDIFF(MONTH,P.dFecIngIns,GETDATE())
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P			
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = P.cCodAreaCmac
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	AND C.cCodPeriodo = '2016/04'
			AND C.cCodSituac = 'A'										
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	8
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.DBO.GENTCorreoUsu CO
		ON CO.cCodUsuari = P.cCodPerson	
WHERE P.cCodPerson IN (
'ACAJAN', 'ACCASO', 'ACOAQU', 'AMATOS', 'APROSO', 'BQUISP', 'CALEGR', 'DLEMOS', 'EBERNA', 'EHUARC', 'EJARAC', 'ELOARD',
'FPACHE', 'GAYALA', 'GQUISP', 'IMERCA', 'IROJAS', 'JHUAYN', 'JLEVAN', 'JPIMEN', 'JPRADO', 'JQUERE', 'LALBOR', 'LOBISP',
'LPOMAH', 'LSEGUR', 'LVALDI', 'MCORIS', 'MFLORE', 'MGARRI', 'MLASTR', 'MMANDA', 'MTURPO', 'MURETA', 'MVILLA', 'NCASTR',
'NDELAC', 'OCARDE', 'OESPIN', 'OGARAY', 'OHUAMA', 'ORODRI', 'PDELCA', 'PTICON', 'RFRANC', 'RGALAR', 'RJURAD', 'RLEOND',
'RTICSE', 'SGUERR' )		
ORDER BY  P.cCodPerson --ZON.cDesZona, P.cCodOficin


