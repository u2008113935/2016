

/*

	Zona, Agencia, CodCliente, SaldoCapital, Cliente, TipoCredito, Asesor, CodigoCredito, CodigoCliente, 
	NroDocumento, CIUU, Detalle CIUU

*/


SET LANGUAGE spanish;
		
DECLARE @lnTipCambio MONEY

SET @lnTipCambio = (
	SELECT nTipCamFij
	FROM GENTTipCambio
	WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-11' 
	GROUP BY nTipCamFij 
	)

SELECT A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, 
	   nSaldoCapi = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),
		nSaldoVig = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.cCodRefina = 'N' THEN A.nMonSalNor * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					END),
		nSaldoVen = (CASE 
						WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ElSE 1
								END
						ELSE 0 
					END),
		nSaldoJud = (CASE 
						WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1
								END
						ELSE 0 
					END),
		nSaldoRef = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 AND A.cCodRefina = 'S' THEN A.nMonSalNor	* 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1
									END
						ELSE 0 
					 END),
		cCodModCre = 'KPY', A.cCodTipCre, A.cCodProduc, A.cCodSubPro, A.cCodOficin, A.cCodUsuAna 								

INTO #curLisSalPro 

FROM	KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')
		
UNION ALL							

SELECT cCodCtaCre = A.cCodCtaKpr, B.cCodCliente, cEstCreCon = A.cCodEstKpr, 
	   nSaldoCapi = (A.nMonSalAct * CASE 
										WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
										ELSE 1 
								  END),
	   nSaldoVig = (CASE 
						WHEN A.nDiaAtrCre <= 30 THEN A.nMonSalAct * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
										ELSE 1 
									END
					   ELSE 0
					END),
		nSaldoVen = (CASE 
						WHEN A.nDiaAtrCre > 30 THEN A.nMonSalAct * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1 
									END
						  ELSE 0 
					 END),
		nSaldoJud  = 0, nSaldoRef = 0, cCodModCre = 'KPR', cCodTipCre='03', cCodProduc ='13', cCodSubPro='16',
		A.cCodOficin, A.cCodUsuKpr 

FROM KPRMCrePrenda A WITH(NOLOCK)
	INNER JOIN GENMCreCli B WITH(NOLOCK)
		ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')


/*
	
	SELECT * FROM #curLisSalPro
	DROP TABLE #curLisSalPro

*/

SELECT
	nSaldoCapi = SUM(nSaldoCapi) 
FROM #curLisSalPro
WHERE nSaldoCapi > 0


SELECT  nSaldoCapi = SUM(nSaldoCapi) 
FROM #curLisSalPro
WHERE nSaldoCapi > 0
	AND cCodModCre = 'KPY'

-------------------------------------------------------------------------------------------------------------------

DECLARE @lnTipCambio1 MONEY

SET @lnTipCambio1 = (
	SELECT nTipCamFij
	FROM GENTTipCambio
	WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-11' 
	GROUP BY nTipCamFij 
	)

SELECT  
	Zona = ZON.cAbrZona, Oficina = O.cDesOficin, CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 								
	CodigoCredito = CRE.cCodCtaCre,	CRE.nSaldoCapi,	
	TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre , 
	SubProductoCrediticio = STC.cDesSubcRE, 											
	EstadoCredito =
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END,		
	XX.nMonCapDes , 
	Moneda =
		CASE XX.cCodTipMon
			WHEN '1' THEN 'SOLES'
			WHEN '2' THEN 'DOLARES'
		END ,
	MontoDesembSoles = 				
		CASE XX.cCodTipMon
			WHEN '1' THEN XX.nMonCapDes  
			WHEN '2' THEN XX.nMonCapDes * @lnTipCambio1
		 END, 					 			 							
	TEM = XX.nTasintCom , 
	FechaSolictud = LEFT(CAST(S.dFecSolCre AS DATE),10),		
	FechaDesembolso = LEFT(CAST(XX.dFecDesCre AS DATE),10), 				
	CuotasAprobadas = XX.nNumCuoApr , PlazoDias = XX.nNumDiaApr, 		
	CodAsesorActual = CRE.cCodUsuAna , NombreAsesor = SP.cNomPerson , 																		
	CodCIUUCli = ISNULL(CLIM.cCodCiiu,'XXXX'), DetalleCIUUCli = ISNULL(L.cdesactivi,'SIN REGISTRO'),
	CodSecEco = ISNULL(SE.cCodSecEco,'X'), SectorEconomico = ISNULL(SE.cDesSecEco,'SIN REGISTRO') , 				
	CodCIUUCred = ISNULL(S.cCodCIIUSol,'XXXX'), DetalleCIUUCre = ISNULL(LL.cdesactivi,'SIN REGISTRO'),
	CodSolicitud =  S.cCodSolCre 

INTO #curLisSalPro02

FROM #curLisSalPro CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00431.CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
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
	LEFT JOIN GENTCodCiiu L
		ON L.ccodciiu	=	CLIM.ccodciiu		
	LEFT JOIN gentsececon SE
		ON SE.cCodSecEco = CLIM.cCodSecEco
	INNER JOIN KPYMCREconven XX
		ON XX.cCodCtaCre = CRE.cCodCtaCre
	LEFT JOIN KPYMSolicitud S
		ON S.cCodSolCre = XX.cCodSolCre
	LEFT JOIN GENTCodCiiu LL
		ON LL.ccodciiu	=	S.cCodCIIUSol

WHERE CRE.nSaldoCapi > 0 AND CRE.cCodModCre = 'KPY'
ORDER BY CRE.cCodCtaCre

-- DROP TABLE #curTab01
		
SELECT * FROM #curLisSalPro02
WHERE CodigoCliente = '107010105164'

SELECT  nSaldoCapi = SUM(nSaldoCapi)
FROM #curLisSalPro02



/*
	
	DROP TABLE #curLisSalPro
	DROP TABLE #curLisSalPro02

	SELECT TOP 5 * FROM KPYMSolicitud
	SELECT * FROM GENTCodCiiu
	SELECT * FROM gentsececon
*/