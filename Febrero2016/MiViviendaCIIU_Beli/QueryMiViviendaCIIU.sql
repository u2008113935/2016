	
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
WHERE left(cast(dFecTipCam as date),10) ='2016-02-01' )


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
		,CodigoGarantia = G.CCODGARCLI, CodCliente = G.CCODCLIENTE 
		,TipoGarantia = G.CCODTIPGAR
		,DescripcionTipoGarantia = T.CDESTIPGAR
-- INTO #curTabMivi 							
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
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
	
	INNER JOIN KPYDGARLINCRE G		
		ON G.cCodLinCre =	CLI.cCodLinCre	
	INNER JOIN GENDGARANTIA T 
		ON T.CCODgarant = G.CCODTIPGAR AND T.lconestado = 1

WHERE CRE.cEstCreCon IN ('F','H')					
	AND	CRE.cCodTipCre   =	'04'					
	AND CRE.cCodCtaCre IN (
	'107001102014583103',
'107002101002999430',
'107002101004171147',
'107051101000124985',
'107002101004669434',
'107002101004979430',
'107002101005282175',
'107023101000742651',
'107002101005336400',
'107016101002145525',
'107002101005773992',
'107002101005945250',
'107039101000986721',
'107002101006064849',
'107039101001024503',
'107002101006215443',
'107039101001046666',
'107035101002929667',
'107002101006486605',
'107002101006528242',
'107002101006507093',
'107002101006614961',
'107002101006883838',
'107002101007039721',
'107039101001167177',
'107002101007146132',
'107002101007158707',
'107015101001381955',
'107007101005484568',
'107002101007238031',
'107002101007361602',
'107035101003585662',
'107002101007482876',
'107035101003645740',
'107002101008065385',
'107002101008262924',
'107002101008315400',
'107073101000002158',
'107004101006347124',
'107002101008375911',
'107002101008553323',
'107002101008747730',
'107016101003155749',
'107002101008946395',
'107002101009057228',
'107075101000314758',
'107002101009498273',
'107002101009558127',
'107075101000351535',
'107007101006640428',
'107002101009682333',
'107002101009732331',
'107035101005068818',
'107002101009769038',
'107002101009956701',
'107025101003993183',
'107002101009981072',
'107002101010087960',
'107002101010168025',
'107002101010182269',
'107025101004071244',
'107002101010190933',
'107025101004072904',
'107025101004074613',
'107002101010209100',
'107009101006179520',
'107002101010278807',
'107002101010311479',
'107015101002084073',
'107012101005713028',
'107025101004151293'
	)
ORDER BY LEFT(CAST(CRE.dFecDesCre AS DATE),10)

-- (169 row(s) affected)
