



SET LANGUAGE spanish;		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE left(cast(dFecTipCam as date),10) ='2016-04-01')

SELECT  Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
		,NombreMes =DATENAME(month, CRE.DFECDESCRE)	
		,CLI.cCodCliente AS 'CodigoCliente'		
		,CLIM.cNomCliente AS 'NombreCliente'						
		,CRE.cCodSolCre		
		,CRE.cCodCtaCre AS 'CodigoCredito'				
		,STC.cDesTipCre AS 'TipoCredito'
		,STC.cDesSubTip AS 'SubTipoCredito'			 
		,STC.cDesProCre AS 'ProductoCrediticio' 			 
		,STC.cDesSubcRE AS 'SubProductoCrediticio' 										
		,case cre.cCodTipMon
		when '1' then 'SOLES'
		when '2' then 'DOLARES'
		end AS 'Moneda'	
		,TipoCambio = @nTipCambio
		,MontoDesembolsoenSoles = 
		case cre.cCodTipMon
		WHEN '1' THEN CRE.nMonCapDes
		WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
		END						
		,nSaldoCapi = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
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
		,TEM = CRE.nTasintCom					
		,PlazoCuotaEnDias = CRE.nNumDiaApr
		,CuotasAprobadas = CRE.nNumCuoApr
		,DiasGracia = CRE.nNumDiaGra
		,PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
		,EstadoCredito =
		 Case CRE.cEstCreCon
		 when 'G' then 'CANCELADO' 
		 ELSE D.cDesConCre
		 END
		,DiasdeMora = CRE.nDiaAtrCre 														 
		,left(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso'				
		--,CRE.cEstCreCon
		--,EC.cDescriEst AS 'EstadoCredito'					
		,CRE.cCodUsuAna AS 'CodAsesorActual'
		,SP.cNomPerson AS 'NombreAsesorActual'			
		,Oficina = O.cDesOficin												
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
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna	
				--condicion credito 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon	
WHERE CRE.cCodCtaCre IN (
		SELECT ccodctacre
		FROM KPYHSALCARTOT A		
		WHERE DFECPROCES = '20160405'
			AND CESTCRECON IN ('F','H') AND ccodusuana = 'JMATEO' )
ORDER BY year(CRE.DFECDESCRE),  MONTH (CRE.DFECDESCRE)