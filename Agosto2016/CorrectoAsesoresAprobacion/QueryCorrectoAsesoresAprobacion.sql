

SET LANGUAGE spanish;

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij --, LEFT(CAST(dFecTipCam AS DATE),10)
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-08' -- LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij )



SELECT  
		Anio = YEAR(C.dFecDesCre), Mes = MONTH(C.dFecDesCre), NombreMes = DATENAME(MONTH,C.dFecDesCre),
		B.cCodCliente, NombreCliente = CL.cNomCliente ,
		A.cCodSolCre, C.cCodCtaCre ,
		TipoCambio = @lnTipCambio ,
		DesembolsoSoles = 				
			CASE C.cCodTipMon
				WHEN '1' THEN C.nMonCapDes  
				WHEN '2' THEN C.nMonCapDes * @lnTipCambio
			 END,
		FechaDesembolso =  LEFT(CAST(C.dFecDesCre AS DATE),10) ,
		nSaldoCapi = (CASE 
						WHEN C.cEstCreCon IN ('F', 'H') THEN (C.nMonCapDes - C.nMonCapPag) * 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),
		nSaldoVig = (CASE 
						WHEN C.cEstCreCon = 'F' AND C.cCodRefina = 'N' THEN C.nMonSalNor * 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					END),
		nSaldoVen = (CASE 
						WHEN C.cEstCreCon = 'F' and C.nMonSalVen > 0 THEN C.nMonSalVen * 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
									ElSE 1
								END
						ELSE 0 
					END),
		nSaldoJud = (CASE 
						WHEN C.cEstCreCon = 'H' THEN C.nMonSalVen * 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1
								END
						ELSE 0 
					END),
		nSaldoRef = (CASE 
						WHEN C.cEstCreCon = 'F' AND C.nMonSalNor > 0 AND C.cCodRefina = 'S' THEN C.nMonSalNor	* 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1
									END
						ELSE 0 
					 END),
	
		SalCastigado = ISNULL(CASE C.cCodTipMon WHEN '1' THEN J.nMonSalCap WHEN '2' THEN J.nMonSalCap * @lnTipCambio END,0) ,
		TasaInteres =	C.nTasintCom,	
		InteresProgramado = C.nMonIntPro , InteresFechA = C.nMonIntFec , InteresPagado = C.nMonIntPag ,					 					
		PlazoCuotaEnDias = C.nNumDiaApr , CuotasAprobadas = C.nNumCuoApr , DiasGracia = C.nNumDiaGra ,
		PlazoTotalEnDias = ((C.nNumDiaApr * C.nNumCuoApr) + C.nNumDiaGra) , DiasdeMora = C.nDiaAtrCre ,
		TipoCredito = P.cDesTipCre, ProductoCredito = P.cDesProCre, SubProductoCredito = P.cDesSubCre ,
		EstadoCredito =
				 CASE C.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
		-- A.cCodPerson, 
		A.cCodUsuReg , NombreAprobador = SP.cNomPerson , 
		A.cCodTipAct, 
		DesCorta = ISNULL(N.cDesCorta, 'SIN NIVEL') , DetalleTipoActa = ISNULL(N.cDesTipAct,'SIN NIVEL'), 		
		FechaAprobacion = LEFT(CAST(A.dFecRegApr AS DATE),10) ,
		C.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona	
															
FROM kpydComaprCre A
	INNER JOIN [KPYMCRECONVEN] C
		ON C.cCodSolCre =  A.cCodSolCre
	INNER JOIN GENMCreCli B
		ON C.cCodCtaCre = B.cCodCtaCre	
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CL
		ON CL.cCodCliente = B.cCodCliente
	LEFT JOIN KJUMCreJudici J 
		ON J.cCodCtaCre = C.cCodCtaCre
			AND J.cCodCreJud = 'I'	
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = C.cCodTipCre AND P.cCodProduc = C.cCodProduc 
			AND C.cCodSubPro = P.cCodSubPro AND P.lEstado = '1'
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = C.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuReg	
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon		
		
	LEFT JOIN KPYTTipActa N
		ON N.cCodTipAct = A.cCodTipAct  AND N.cCodOficin = C.cCodOficin AND N.lConEstado = 1		 		
WHERE 	
	C.CESTCRECON IN ('F','H','I','G')
	AND A.dFecRegApr >= '20140701' 
	AND A.dFecRegApr <= '20160731'
	AND A.cCodUsuReg IN (
		'AAVILA',
'ACCASO',
'AGONZA',
'APEREZ',
'APOMAR',
'AYUPAN',
'BGRANA',
'CBALBI',
'EESPIF',
'EJARAC',
'ELOARD',
'FCALDE',
'FGUTIE',
'FLEONV',
'FTAIPE',
'GQUISP',
'HHUALL',
'IAREVA',
'ICHAMO',
'ISACHA',
'JCCAHU',
'JHUANC',
'JROMER',
'KCAROE',
'KPARED',
'LAGUIR',
'LALBOR',
'LHUAMA',
'LPOMAH',
'MFLORE',
'MSICHA',
'NDELAC',
'OCARDE',
'OTORRE',
'RFRANC',
'RJURAD',
'RLOPEP',
'RRIOSH',
'RTORRE',
'SARAUJ',
'SMENDO',
'SPORTA',
'SSANCH',
'SVILLA',
'WASTOS',
'WGUERR',
'WINGAS',
'YHUAMA',
'YQUISP',
'ZVIGOM',

'AAVILA',
'ACCASO',
'APEREZ',
'APOMAR',
'AYUPAN',
'BGRANA',
'CBALBI',
'EESPIF',
'EJARAC',
'ELOARD',
'ERAJOG',
'FCALDE',
'FLEONV',
'FPACHE',
'FTAIPE',
'GQUISP',
'HNINAS',
'IAREVA',
'ICHAMO',
'ISACHA',
'JCCAHU',
'JCRISP',
'JMALLQ',
'JROMER',
'KCAROE',
'LALBOR',
'LHUAMA',
'MSICHA',
'OCARDE',
'RFRANC',
'RLOPEP',
'RRIOSH',
'RTORRE',
'SARAUJ',
'SMALLQ',
'SMENDO',
'SPORTA',
'SVILLA',
'WASTOS',
'YHUAMA',
'YQUISP',
'ZVIGOM'
	)
					
ORDER BY A.dFecHorReg

-- (59,790 row(s) affected) CRUCE