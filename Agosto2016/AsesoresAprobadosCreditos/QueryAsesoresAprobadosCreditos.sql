
/*
	
	Aquellos asesores que han aprobado créditos ( Senior I y II) desde el año 2014 (Julio) hasta Julio 2016. 

*/

SET LANGUAGE spanish;

-- 01 

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij --, LEFT(CAST(dFecTipCam AS DATE),10)
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-08' -- LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij )


SELECT Anio =  YEAR(A.dFecDesCre) , Mes = MONTH(A.dFecDesCre) , NombreMes = DATENAME (MONTH , A.dFecDesCre) , 
	   A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, 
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
	
		SalCastigado = ISNULL(CASE A.cCodTipMon WHEN '1' THEN J.nMonSalCap WHEN '2' THEN J.nMonSalCap * @lnTipCambio END,0) , 
		/*
		IntCastigado = CASE A.cCodTipMon WHEN '1' THEN J.nMonSalInt WHEN '2' THEN J.nMonSalInt * @lnTipCambio END , 
		MoraCastigado = CASE A.cCodTipMon WHEN '1' THEN J.nMonSalMor WHEN '2' THEN J.nMonSalMor * @lnTipCambio END , 
		GastoCastigado = CASE A.cCodTipMon WHEN '1' THEN J.nMonSalGas WHEN '2' THEN J.nMonSalGas * @lnTipCambio END , 		
		*/
		cCodModCre = 'KPY', A.cCodTipCre, A.cCodProduc, A.cCodSubPro, 	
		TasaInteres =	A.nTasintCom,	
		InteresProgramado = A.nMonIntPro , InteresFechA = A.nMonIntFec , InteresPagado = A.nMonIntPag ,					
		DesembolsoSoles =	CASE A.cCodTipMon
								WHEN '1' THEN A.nMonCapDes
								WHEN '2' THEN @lnTipCambio * A.nMonCapDes
							END,
		FechaDesembolso =  LEFT(CAST(A.dFecDesCre AS DATE),10) ,
		PlazoCuotaEnDias = A.nNumDiaApr , CuotasAprobadas = A.nNumCuoApr , DiasGracia = A.nNumDiaGra ,
		PlazoTotalEnDias = ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra)	 , DiasdeMora = A.nDiaAtrCre , 													
		A.cCodUsuAna , A.cCodOficin	, B.cCondicCon 

INTO #curCredDes00
--SELECT TOP 10 * 
FROM	[HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYMCREconven A			
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre	
	LEFT JOIN KJUMCreJudici J 
		ON J.cCodCtaCre = A.cCodCtaCre
			AND J.cCodCreJud = 'I'		
WHERE A.CESTCRECON IN ('F','H','G','I')
	AND A.dFecDesCre >= '20140701' 
--ORDER BY A.cCodCtaCre , YEAR(A.dFecDesCre) , MONTH(A.dFecDesCre)

/*

	SELECT TOP 5 *
	FROM KJUMCreJudici
	WHERE cCodCreJud = 'I'		

*/

/*
	
	SELECT * FROM #curCredDes00
	-- 535,592

*/

-- 02 

SELECT  
	A.Anio, A.NombreMes, A.cCodCtaCre, A.cCodCliente, A.nSaldoCapi, A.nSaldoVig, A.nSaldoVen, A.nSaldoJud,
	A.nSaldoRef,  A.SalCastigado , 
	TipoCredito = P.cDesTipCre, ProductoCredito = P.cDesProCre, SubProductoCredito = P.cDesSubCre ,
	A.TasaInteres, A.InteresProgramado, A.InteresFechA, A.InteresPagado, A.DesembolsoSoles, A.FechaDesembolso, 
	PlazoCuotaEnDias = ISNULL(A.PlazoCuotaEnDias,0),
	CuotasAprobadas = ISNULL(A.CuotasAprobadas,0), DiasGracia = ISNULL(A.DiasGracia,0), 
	PlazoTotalEnDias = ISNULL(A.PlazoTotalEnDias,0), DiasdeMora = ISNULL(A.DiasdeMora,0), 
	EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,		
	A.cCodUsuAna, AsesorNegocios = SP.cNomPerson, A.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona	
FROM #curCredDes00 A
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND A.cCodSubPro = P.cCodSubPro AND P.lEstado = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna	
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon			 		
WHERE A.cCodUsuAna IN (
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

ORDER BY A.FechaDesembolso

-- (41,562 row(s) affected)

/*
	
	DROP TABLE #curCredDes00
	
*/