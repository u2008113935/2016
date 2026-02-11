
----------------------------------------------------------------------------------------
SET LANGUAGE spanish;	

DECLARE		@lnTipCambio NUMERIC(14,4)												
	
SET @lnTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-10-01')		


SELECT A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, A.cCodRefina,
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
																						WHEN A.cCodTipMon = '2' 
																								THEN @lnTipCambio 
																						ELSE 1
																					END
						ELSE 0 
					END),
		cCodModCre = 'KPY', A.cCodTipCre, A.cCodProduc, A.cCodSubPro, A.nTasintCom, A.cCodUsuAna, 
		A.cIndNueRep,
		CreditosNuevos		  = CASE A.cIndNueRep	
									WHEN 'N' THEN 1
									ELSE 0
							    END,
		CreditosReprestamo	  = CASE A.cIndNueRep
									WHEN 'R' THEN 1
									ELSE 0
							    END,		
		CreditosPreferencial  = CASE A.cIndNueRep
									WHEN 'P' THEN 1
									ELSE 0
								END,	
		A.cCodOficin, A.nDiaAtrCre, A.cCodSolCre		
	INTO #ListSaldosProducto 
FROM KPYMCREconven A
			INNER JOIN GENMCreCli B
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')		
	AND A.cCodCtaCre 
	IN ('107002101010806246','107002102008653721','107002101009254148','107002101009224812','107025101003902119',
	'107025101004121634','107025101004326910')
	-- AND cCodUsuAna = 'ACOAQU'

/*
UNION ALL							
SELECT cCodCtaCre = A.cCodCtaKpr, B.cCodCliente, cEstCreCon = A.cCodEstKpr, cCodRefina ='',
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
		nSaldoJud = 0, nSaldoRef = 0, cCodModCre = 'KPR', cCodTipCre='03', 
		cCodProduc='13', cCodSubPro='16', A.nTasIntCom, A.cCodUsuKpr, A.cCodOficin, A.nDiaAtrCre										
FROM KPRMCrePrenda A WITH(NOLOCK)
		INNER JOIN GENMCreCli B WITH(NOLOCK)
			ON A.cCodCtaKpr = B.cCodCtaCre
WHERE A.cCodEstKpr IN ('A','D','G','H','R')
*/
		
CREATE NONCLUSTERED INDEX #ListSaldosProducto_cCodCtaCre_IXN  ON #ListSaldosProducto(cCodCtaCre)
CREATE NONCLUSTERED INDEX #ListSaldosProducto_cCodCliente_IXN ON #ListSaldosProducto(cCodCliente)

----------------------------------------------------------------------------------------

	/*
		
		DROP TABLE #ListSaldosProducto

		SELECT * 
		FROM #ListSaldosProducto
		WHERE nSaldoCapi > 0

			-- (233,093 row(s) affected)

	*/


SELECT	
		ZON.cAbrZona, A.cCodOficin, O.cDesOficin, 
		A.cCodUsuAna, SP.cNomPerson,
		CodComite				=	S.cCodComite,
		DescripComite			=	ISNULL(TC.cDescriTip,'NO REGISTRA'),
		UltimoCargo				= 	CA.cDesCarPer, 						
		NivelAsesor				=	ISNULL(N.cDesClaSub,'NO REGISTRA'),					
		SaldoCapi				=	(A.nSaldoCapi),
		SaldoVig				=	(A.nSaldoVig),
		SaldoVen				=	(A.nSaldoVen),
		SaldoJud				=	(A.nSaldoJud),
		SaldoRef				=	(A.nSaldoRef),
		NumeroClientes			=	(A.cCodCliente),
		NumeroColocaciones		=	(A.cCodCtaCre),
		CreditosNuevos			=	(A.CreditosNuevos),
		CreditosReprestamo		=	(A.CreditosReprestamo),
		CreditosPreferencial	=	(A.CreditosPreferencial),
		RatioMora				=	((A.nSaldoVen) + (A.nSaldoJud)) / (A.nSaldoCapi),
		AD.cComiteUsu , TC.cCodComite , TC.cDescriTip

INTO #ListSaldosProducto00
		
FROM #ListSaldosProducto A	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin		= A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin	= O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona		= GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson	= A.cCodUsuAna	
			
	INNER JOIN KPYMSolicitud	S
		ON S.cCodSolCre		=	A.cCodSolCre 				
	LEFT JOIN KPYTComite	TC
		ON TC.cCodComite	=	S.cCodComite	AND TC.lConEstado = 1
	INNER JOIN SIPTCARGOPER CA
		ON CA.cCodGruPer = SP.cCodGruPer 				
	
	LEFT JOIN [SIPDIncAsiPon] P 
		ON P.cCodPerson = SP.cCodPerson	AND P.cCodPeriodo = '2016/08'
			AND P.cCodSituac = 'A'						
	LEFT join [SIPTClaSubNiv] N
		ON	N.cCodNivel = P.cCodNivel AND N.cCodSubNiv = P.cCodSubNiv 
			AND N.cCodClaSub = P.cCodClaSub AND N.lConEstado = 1 
			AND N.nCodPAPApr	=	8	
	LEFT JOIN ADMMUsuario AD
		ON AD.cCodUsuAdm = 	A.cCodUsuAna	

ORDER BY A.cCodOficin,A.cCodUsuAna

/*

SELECT top 5 * FROM ADMMUsuario

SELECT * FROM ADMMUsuario WHERE cNomUsuAdm LIKE '%PEÑA%GARCIA%GUI%'

SELECT * FROM ADMMUsuario WHERE cNomUsuAdm LIKE '%%GUIDO%'

SELECT top 5 * FROM ADMMUsuario

SELECT * FROM #ListSaldosProducto00

*/


SELECT	B.NumeroColocaciones, A.cCodUsuAdm, A.cNomUsuAdm, 
		Estado = CASE A.cEstadoUsu 
					WHEN 'A' THEN 'ACTIVO' 
					WHEN 'C' THEN 'CESADO' 
					END, 	
		A.cComiteUsu , B.DescripComite, B.cAbrZona , B.cDesOficin 
INTO #curAsesor00
FROM ADMMUsuario A
	INNER JOIN #ListSaldosProducto00 B
		ON B.cCodComite =  A.cComiteUsu
ORDER BY B.NumeroColocaciones


SELECT	A.NumeroColocaciones, A.cCodUsuAdm, A.cNomUsuAdm, 
		UltimoCargo = CA.cDesCarPer , NivelAsesor = ISNULL(N.cDesClaSub,'NO REGISTRA'),			
		A.Estado, A.cComiteUsu, A.DescripComite, 
		A.cAbrZona, A.cDesOficin
FROM #curAsesor00 A
	LEFT JOIN [sipmpersonal] SP 
		ON SP.cCodPerson	= A.cCodUsuAdm	
	INNER JOIN SIPTCARGOPER CA
		ON CA.cCodGruPer = SP.cCodGruPer 				
	
	LEFT JOIN [SIPDIncAsiPon] P 
		ON P.cCodPerson = SP.cCodPerson	AND P.cCodPeriodo = '2016/08'
			AND P.cCodSituac = 'A'						
	LEFT join [SIPTClaSubNiv] N
		ON	N.cCodNivel = P.cCodNivel AND N.cCodSubNiv = P.cCodSubNiv 
			AND N.cCodClaSub = P.cCodClaSub AND N.lConEstado = 1 
			AND N.nCodPAPApr = 8	 


DROP TABLE #curAsesor00
DROP TABLE #ListSaldosProducto00
DROP TABLE #ListSaldosProducto