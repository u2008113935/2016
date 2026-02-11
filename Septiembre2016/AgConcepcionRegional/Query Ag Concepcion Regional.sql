


SELECT 	
		CRE.cCodCtaCre , 
		TipoCredito = P.cDesTipCre , SubTipoCredito = P.cDesSubTip ,			 					
	    cCodSolCre = ISNULL(CRE.cCodSolCre,'') ,		
		CRE.cCodTipCre , CRE.cCodProduc , CRE.cCodSubPro ,
		 CASE cre.cCodTipMon
			WHEN '1' then 'SOLES'
			WHEN '2' then 'DOLARES'
		 END AS 'Moneda' ,
		TipoCambio = @nTipCambio ,
		MontoDesembolsoenSoles = 
		 CASE cre.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
		 END ,						
		nSaldoCapi = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) * CASE WHEN CRE.cCodTipMon = '2' 
						THEN @nTipCambio ELSE 1 END
					  ELSE 0 END) ,
		nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
						THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
						THEN @nTipCambio ElSE 1 END
					 ELSE 0 END) ,
		nSaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2'
							THEN @nTipCambio ELSE 1 END
					 ELSE 0 END) ,							
		TEM = CRE.nTasintCom , 			
		ProductoCrediticio = P.cDesProCre  , SubProductoCrediticio = P.cDesSubcRE , 											
		CodAsesorActual = CRE.cCodUsuAna  ,  AsesorActual = SP.cNomPerson ,					
		CodAsesorOrigen = B.cCodUsuAna , AsesorOrigen = SP1.cNomPerson 
FROM [KPYMCRECONVEN] CRE 
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = CRE.cCodTipCre AND P.cCodProduc = CRE.cCodProduc 
			AND P.cCodSubPro = CRE.cCodSubPro AND P.lEstado = '1'
	INNER JOIN KPYMSolicitud B
		ON B.cCodSolCre = CRE.cCodSolCre	
	INNER JOIN [sipmpersonal] SP1 
		ON SP1.cCodPerson = B.cCodUsuAna	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna								
	
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente

WHERE -- CRE.cEstCreCon IN ('F','H') 
	CRE.cCodCtaCre IN (


	)

ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)


-- 02

SELECT TOP 10 *
FROM CMACHYOCLI.dbo.[CLIMCLIENTES] C	