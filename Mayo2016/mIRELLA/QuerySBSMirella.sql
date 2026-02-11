
/*
	Agencia, Asesor de negocios, Zona, Tipo de garantía, Fecha de desembolso, Fecha de reprogramación y/o refinanciamiento
	días de vencido

*/


SET LANGUAGE spanish;		

DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-05-01')	


SELECT 	Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 		
		CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes
		,Moneda = CASE CRE.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END 
		,TipoCambio = @nTipCambio
		,MontoDesembolsoSoles =	CASE CRE.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
									END		
		,MontoDesembSolesMasInteres = 
		CASE CRE.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes + CRE.nMonIntPro
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes + CRE.nMonIntPro * @nTipCambio
		END							
		,SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)				
		,SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END)
		,SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)
		,SaldoRefinanciado = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
										AND CRE.cCodRefina = 'S'
									THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)							
		,PlazoCuotaEnDias	= CRE.nNumDiaApr
		,CuotasAprobadas	= CRE.nNumCuoApr
		,DiasGracia			= CRE.nNumDiaGra
		,PlazoTotalEnDias	= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
		,Refinanciado = CASE CRE.cCodRefina 
							WHEN 'N' THEN 'NO' 
							WHEN 'S' THEN 'SI' 
						END						
		,Reestructurado = CASE CRE.cCodReestr
							WHEN 'N' THEN 'NO' 
							WHEN 'S' THEN 'SI' 
						   END		
		,Reprogramado = CASE CRE.cCodReprog
						WHEN 'N' THEN 'NO' 
						WHEN 'S' THEN 'SI' 
					    END
		,FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10) 
		,FechaReestructuracion =  ISNULL(LEFT(CAST(dFecResCre AS DATE),10),'')
		,FechaReprogramación = ISNULL(LEFT(CAST(dFecRepCre AS DATE),10),'')		
		,TipoMoneda			=
		CASE CRE.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
		END 	
		,D.cCondicCon
		,EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END		
		,DiasdeMora = CRE.nDiaAtrCre 	
		,MontoCapitalPagado	= CRE.nMonCapPag, MontoInteresAprobado = CRE.nMonIntPro ,MontoInteresAlaFecha = CRE.nMonIntFec 
		,MontoInteresPagado		=	CRE.nMonIntPag								
		,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')
		,TEM = CRE.nTasintCom, TipoCredito = STC.cDesTipCre 
		,SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre, SubProductoCrediticio = STC.cDesSubcRE  														
		,CodigoAsesor		=	CRE.cCodUsuAna ,NombreAsesor	=	SP.cNomPerson 	
		,CRE.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cDesZona																															
		,B.cCodTipGar, B.cCodGarCli ,DescripcionTipoGarantia = C.cdestipgar
		,CodigoGarante = B.CCODCLIENTE, NombreGarante = W.cNomCliente

-- INTO #curLisCre

FROM [KPYMCRECONVEN] CRE 		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	LEFT JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.CLIMPERNAT P				
		ON P.cCodCliente = CLIM.CCODCLIENTE 	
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
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre														
	INNER JOIN KPYMSolicitud AA
		ON AA.cCodSolCre =	CRE.cCodSolCre	

	INNER JOIN KPYDGarLinCre B	
		ON CLI.cCodLinCre = B.cCodLinCre
	INNER JOIN GENDGARANTIA C
		ON C.CCODgarant = B.CCODTIPGAR
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] w
		ON w.cCodCliente = B.CCODCLIENTE
		
WHERE B.cCodEstGar = 'A' AND C.lconestado = '1' 
	AND CLI.cCodCliente IN (
	'107011155057',
'107010195264',
'107013024955',
'107013024966',
'107013817687',
'107021554011',
'107016095495',
'107019187098',
'107013500347',
'107013073797',
'107014000189',
'107016560018',
'107014990134',
'107010359662',
'107014045058',
'107014716404',
'107024062119',
'107014045058',
'107014716404',
'107022915778'
)

AND B.CCODCLIENTE IN 
(
'107010525023',
'107013024966',
'107013817687',
'107014613752',
'107016095495',
'107019187098',
'107013500347',
'107013073797',
'107014000189',
'107016560018',
'107014990134',
'107010359662',
'107014045160',
'107010322603',
'107014045160',
'107022915778')

ORDER BY CLI.cCodCliente


--/*

-- DROP TABLE #curLisCre

SELECT * FROM #curLisCre 



SELECT cCondicCon, EstadoCredito
FROM #curLisCre 
GROUP BY cCondicCon, EstadoCredito

/*
cCondicCon	EstadoCredito
01	VIGENTE
04	REFINANCIADO
05	VENCIDO
06	JUDICIAL
07	JUD.REFINANCIADO
10	VENCIDO REFINANCIADO
*/

/*
SELECT *
FROM #curLisCre 
WHERE cCondicCon NOT IN ('06','07')  


SELECT *
FROM #curLisCre 
WHERE cCondicCon IN ('05','10') 


SELECT *
FROM #curLisCre 
WHERE CodigoCredito IN ('107004101005193847')


SELECT *
FROM #curLisCre 
WHERE CodigoCredito IN ('107004101005263069','107014101002283887')



SELECT * FROM [KPYDPLANPAGCRE] B
WHERE B.cCodCtaCre = '107004101005205140'
ORDER BY cCodPlaPag



SELECT dFecVenPag,* 
FROM [KPYDPLANPAGCRE] B
WHERE B.cCodCtaCre = '107004101005193847'
	AND cCodPlaPag IN (SELECT MAX(cCodPlaPag) 
						FROM [KPYDPLANPAGCRE] B
						WHERE B.cCodCtaCre = '107004101005193847')
	AND cNumCuoPla IN (SELECT MAX(cNumCuoPla) 
						FROM [KPYDPLANPAGCRE] B
						WHERE B.cCodCtaCre = '107004101005193847')	

*/

--*/

CREATE TABLE #cur
(CodigoCredito CHAR(18), FechaFin DATE )

-- DROP TABLE #cur

--DELETE FROM #cur

-- SELECT * FROM #cur

-- SELECT CodigoCredito FROM #curLisCre WHERE cCondicCon NOT IN ('06','07') 							

--CURSOR
DECLARE @codcredito CHAR(18)			  		
			
DECLARE cFI CURSOR FOR	

SELECT CodigoCredito FROM #curLisCre -- WHERE cCondicCon NOT IN ('06','07') 							

OPEN cFI
FETCH cFI into @codcredito
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #cur

	SELECT cCodCtaCre, dFecVenPag 
	FROM [KPYDPLANPAGCRE]
	WHERE cCodCtaCre = @codcredito
		AND cCodPlaPag IN (SELECT MAX(cCodPlaPag) 
							FROM [KPYDPLANPAGCRE] B
							WHERE B.cCodCtaCre = @codcredito)	
		AND cNumCuoPla IN (SELECT MAX(cNumCuoPla) 
						FROM [KPYDPLANPAGCRE] B
						WHERE B.cCodCtaCre = @codcredito)													
				
FETCH cFI INTO @codcredito
END
CLOSE cFI
DEALLOCATE cFI	

--------------------------------

/*
SELECT * FROM #cur
WHERE CodigoCredito = '107004101005193847'
*/

SELECT A.*, B.FechaFin
FROM #curLisCre A
	LEFT JOIN #cur B
		ON A.CodigoCredito = B.CodigoCredito
--WHERE A.CodigoCredito = '107004101005195944'
ORDER BY A.Anio, A.Mes


/*
	
	DROP TABLE #curLisCre
	DROP TABLE #cur

*/