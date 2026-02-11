	
/*
	
	Se requiere el reporte de reporte de mi vivienda, con ciiu relacionados a:
	por medio de la presente se solicita informacion de la cartera de clientes que cuentan 
	con creditos hipotecarios  de productos mi vvienda , que tengan fuentes de ingresos iguales
	, similares o relacionados a actividades agricolas, construccion, pequera, ganaderia.

*/

SET LANGUAGE spanish;
	--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
	nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE left(cast(dFecTipCam as date),10) ='2016-09-01' )


SELECT 	Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
		,NombreMes =DATENAME(month, CRE.DFECDESCRE)	
		,CLI.cCodCliente AS 'CodigoCliente'	
		,NroDocumento = ISNULL(CLIM.cNroDocIde, CLIM.cNroDocTri)	
		,CLIM.cNomCliente AS 'NombreCliente'				
		--Datos del credito	
		--,CRE.cCodSolCre				
		,CRE.cCodCtaCre AS 'CodigoCredito'				
		,STC.cDesTipCre AS 'TipoCredito'
		,STC.cDesSubTip AS 'SubTipoCredito'			 
		,STC.cDesProCre AS 'ProductoCrediticio' 			 
		,STC.cDesSubcRE AS 'SubProductoCrediticio' 										
		,CASE cre.cCodTipMon
			WHEN '1' THEN 'SOLES'
			WHEN '2' THEN 'DOLARES'
		 END AS 'Moneda'
		,MontoBono  = ISNULL(DH.nMonBonCom,0)
		,TipoCambio = @nTipCambio
		,MontoDesembolsoenSoles = 
		CASE cre.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
		END						
		,nSaldoCapi = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
							THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
										* CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ELSE 1 END
									ELSE 0 END)
		,nSaldoVig = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.cCodRefina = 'N'
							THEN CRE.nMonSalNor * CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ELSE 1 END
							ELSE 0 END)
		,nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
							THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ElSE 1 END
							ELSE 0 END)
		,nSaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
							* CASE WHEN CRE.cCodTipMon = '2'
							THEN @nTipCambio ELSE 1 END
							ELSE 0 END)
		,nSaldoRef = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
									AND CRE.cCodRefina = 'S'
							THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ELSE 1 END
							ELSE 0 END)					
		,TEM = CRE.nTasintCom					
		,PlazoCuotaEnDias = CRE.nNumDiaApr
		,CuotasAprobadas = CRE.nNumCuoApr
		,DiasGracia = CRE.nNumDiaGra
		,PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
		,EstadoCredito =
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END
		,DiasdeMora = CRE.nDiaAtrCre 														 
		,left(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso'						
		,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')
		,CIUU = ISNULL(CLIM.cCodCiiu,'9999')
		,DetalleCIUU = ISNULL(L.cdesactivi,'OTRAS ACTIVIDADES NO ESPECIFICADAS')

		,SE.cCodSecEco
		,SectorEconomico = ISNULL(SE.cDesSecEco,'No Registra')

		,CRE.cCodUsuAna AS 'CodAsesorActual'
		,SP.cNomPerson AS 'NombreAsesorActual'			
		,Oficina = O.cDesOficin										
		,Zona = ZON.cDesZona
		/*
		,CodigoGarantia = G.CCODGARCLI, CodCliente = G.CCODCLIENTE 
		,TipoGarantia = G.CCODTIPGAR
		,DescripcionTipoGarantia = T.CDESTIPGAR
		*/
-- INTO #curTabMivi 							
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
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
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre
	LEFT JOIN KPYDDatAdiHip DH
		ON DH.cCodSolCre = CRE.cCodSolCre
	INNER JOIN GENTCodCiiu L
		ON L.ccodciiu	=	CLIM.ccodciiu		
	
	LEFT JOIN gentsececon SE
		ON SE.cCodSecEco = CLIM.cCodSecEco
	
	/*
	INNER JOIN KPYDGARLINCRE G		
		ON G.cCodLinCre =	CLI.cCodLinCre	
	INNER JOIN GENDGARANTIA T 
		ON T.CCODgarant = G.CCODTIPGAR AND T.lconestado = 1
	*/

WHERE CRE.cEstCreCon IN ('F','H')					
	AND	CRE.cCodTipCre   =	'04'					
	
ORDER BY LEFT(CAST(CRE.dFecDesCre AS DATE),10)

-- (169 row(s) affected)
