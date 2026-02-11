
/*
	
	se solicita saber cuantos créditos vigentes y cancelados vinculados a la campaña agropecuaria 2015 tienen 
	registrada tsa de interes moratoria diaria de 36% .
	lo solicitado debe contener nombre de cliente , agencia , monto desembolsado , tasa de interes mensual , 
	tasa deinteres moratoria , estado (cancelado o vigente ) , dias que faltan para su cancelacion .

*/


-- SELECT * FROM KPYMConvenios WHERE cDesConven LIKE '%AGRO%2015%'


SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-10-01'				
				)


SELECT	
		Anio =  YEAR(CRE.dFecDesCre), Mes = MONTH(CRE.dFecDesCre), NombreMes = DATENAME(MONTH,CRE.dFecDesCre),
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
		TEM = CRE.nTasintCom, TasaMoratoria =  CRE.nTasIntMor,
		PlazoCuotaEnDias = CRE.nNumDiaApr, CuotasAprobadas = CRE.nNumCuoApr,				 														 
		FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10),
		FechaCancelacion = ISNULL(LEFT(CAST(CRE.dFecCulCre AS DATE),10),''), 										
		CRE.cEstCreCon, D.cCondicCon,
		EstadoCredito =
				 CASE CRE.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
		CodigoAsesor = CRE.cCodUsuAna , NombreAsesor = SP.cNomPerson ,	
		CRE.cCodOficin ,Oficina = O.cDesOficin, Zona = ZON.cAbrZona,
		CRE.cCodConven, Campania = ISNULL(Co.cDesConven,'NO REGISTRA')		

INTO #curCredAgro00

FROM KPYMCRECONVEN CRE
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	LEFT JOIN KPYTEstCreCon EC 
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
	INNER JOIN KPYMConvenios Co
		ON Co.cCodConven = CRE.cCodConven 	

WHERE CRE.cEstCreCon IN ('F','H','G')
	AND Co.cDesConven LIKE '%AGRO%2015%'	
ORDER BY YEAR(CRE.dFecDesCre), MONTH(CRE.dFecDesCre)


-- (3,159 row(s) affected)

DROP TABLE #curCredAgro00


SELECT * FROM #curCredAgro00
WHERE cEstCreCon != 'G'


DECLARE @cCodCtaCre CHAR(18)

SET @cCodCtaCre = '107025101003794512'
-- '107063101000244014' --'107010101004981743' --'107015101001876823' --'107041101001272711'

SELECT	
		A.cCodCtaCre , A.cCodPlaPag , A.cNumCuoPla , A.cCodDesemb , A.dFecVenPag , A.dFecPagCuo	, A.cCodEstCuo , A.cCodEstPla ,
		A.cCodEstDes , nDiaVenCuo = CASE WHEN A.nDiaVenCuo < 0 THEN  0 ELSE  A.nDiaVenCuo END 
-- INTO #curTab05		-- DROP TABLE #curTab05
FROM KPYDPLANPAGCRE A	
WHERE A.cCodCtaCre = @cCodCtaCre
	--AND LEFT(CAST(A.dFecPagCuo AS DATE),10) <= B.Fecha
	AND cCodPlaPag IN (SELECT MAX(cCodPlaPag) FROM KPYDPLANPAGCRE WHERE ccodctacre = @cCodCtaCre)
	AND cNumCuoPla IN (SELECT MAX(cNumCuoPla) FROM KPYDPLANPAGCRE WHERE ccodctacre = @cCodCtaCre)
ORDER BY A.cNumCuoPla