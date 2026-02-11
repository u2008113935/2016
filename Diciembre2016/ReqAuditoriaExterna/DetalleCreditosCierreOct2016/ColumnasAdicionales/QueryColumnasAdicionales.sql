

SET LANGUAGE spanish;
		
DECLARE @lnTipCambio NUMERIC(14,4)

SET @lnTipCambio = (
					SELECT nTipCamFij
					FROM GENTTipCambio
					WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-11-01')	


SELECT A.cCodCtaCre, C.cCodSbs,
	   CodigoCliente = B.cCodCliente, NombreCliente = C.cNomCliente, PC.CdesCorta ,A.cEstCreCon, 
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
		cCodModCre = 'KPY', A.cCodTipCre, A.cCodProduc, A.cCodSubPro, 		
		TasaInteres =	A.nTasintCom , A.cCodTipMon,
		MontoDesembolso = A.nMonCapDes,
		Moneda = CASE A.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				  END, 				
		MontoDesembolsoSoles = 
					case A.cCodTipMon
					WHEN '1' THEN A.nMonCapDes
					WHEN '2' THEN @lnTipCambio * A.nMonCapDes
					END,		
		CuotasAprobadas = A.nNumCuoApr , DiasAtraso = A.nDiaAtrCre ,
		EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END

INTO #curLisSalPro		-- DROP TABLE #curLisSalPro

FROM	KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre	
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon	
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente
	LEFT JOIN GENTClaPersona PC
		ON PC.cCodClaPer = C.cCodClaPer AND PC.lConEstado = 1
WHERE A.CESTCRECON IN ('F','H', 'G')		

-- SELECT * FROM GENTClaPersona

UNION ALL							

SELECT  cCodCtaCre = A.cCodCtaKpr, 		
	   C.cCodSbs,
	   CodigoCliente = B.cCodCliente, NombreCliente = C.cNomCliente, PC.CdesCorta ,
	   cEstCreCon = A.cCodEstKpr, 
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
		TasaInteres =	A.nTasIntCom , A.cCodTipMon ,
		
		MontoDesembolso = A.nMonCreKpr,
		Moneda = CASE A.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				  END, 				
		MontoDesembolsoSoles = 
					case A.cCodTipMon
					WHEN '1' THEN A.nMonCreKpr
					WHEN '2' THEN @lnTipCambio * A.nMonCreKpr
					END,		
		CuotasAprobadas = A.nNumRenKpr , DiasAtraso = A.nDiaAtrCre ,
		EstadoCredito =
			 CASE A.cCodEstKpr
				WHEN 'G' THEN 'CANCELADO' 
				ELSE D.cDesEstKpr
			 END

FROM KPRMCrePrenda A WITH(NOLOCK)
	INNER JOIN GENMCreCli B WITH(NOLOCK)
		ON A.cCodCtaKpr = B.cCodCtaCre
	INNER JOIN KPRTEstCredito D
		ON D.cCodEstKpr = A.cCodEstKpr
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente
	LEFT JOIN GENTClaPersona PC
		ON PC.cCodClaPer = C.cCodClaPer AND PC.lConEstado = 1
WHERE A.cCodEstKpr IN ('A','D','G','H','R')


SELECT  
		A.cCodCtaCre,	A.cCodSbs, A.CodigoCliente, A.NombreCliente, TipoPersona = A.CdesCorta, 
		CodigoExpediente = E.cCodExpCli, CodigoAsesor = C.cCodUsuAna, NombreAsesor = SP.cNomPerson, 
		Oficina = O.cDesOficin	, Zona = ZON.cAbrZona, CodigoSolicitud = C.cCodSolCre ,
		TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre

		/*
		A.cCodCtaCre, A.cCodSbs, A.CodigoCliente, A.NombreCliente, TipoPersona = A.CdesCorta, A.nSaldoCapi ,
		A.nSaldoVig, A.nSaldoVen, A.nSaldoJud , A.nSaldoRef , A.TasaInteres	, A.MontoDesembolso	, A.Moneda	,
		A.MontoDesembolsoSoles , A.CuotasAprobadas , A.DiasAtraso , A.EstadoCredito,
		TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre,
		CodigoExpediente = E.cCodExpCli , CodigoAsesor = C.cCodUsuAna, NombreAsesor = SP.cNomPerson , 
		Oficina = O.cDesOficin	, Zona = ZON.cAbrZona, CodigoSolicitud = C.cCodSolCre																																
		*/
FROM #curLisSalPro  A
	INNER JOIN KPYMCREconven C
		ON C.cCodCtaCre = A.cCodCtaCre
	INNER JOIN [GENMCRECLI] B
		ON A.cCodCtaCre = B.cCodCtaCre			
	LEFT JOIN CMACHYOCLI.DBO.CLIDExpediente E
		ON E.cCodClient = B.cCodCliente	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = C.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = C.cCodUsuAna
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON C.cCodTipCre = STC.cCodTipCre AND C.cCodProduc = STC.cCodProduc 
			AND C.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'	
WHERE 
	E.CTIPEXPCLI='K' AND E.lconEstado = 1 		
	AND A.cCodCtaCre IN (

'107048101001899989',
'107002101010559358',
'107063101000369208',
'107016101002704954',
'107002101010213735',
'107002101010618207',
'107002101010618207',
'107013101004787156',
'107065101000156064',
'107051102000613157',
'107054101000953732',
'107025101003902119',
'107002101009233210',
'107019101003181206',
'107002101009056912',
'107073101000106343',
'107035101005350448',
'107018102002756752',
'107002101009879125',
'107002101010160021',
'107006101005582413',
'107002101008264289'

	)


-- DROP TABLE #curLisSalPro