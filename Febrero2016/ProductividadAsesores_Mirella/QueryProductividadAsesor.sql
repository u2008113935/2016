/*
	Asesor, Agencia, Zona, Categoría, N° de Desembolsos, N° de días laborados en el mes, 
	Activo a la fecha. 
	Por meses (desde enero 2015 hasta enero 2016). 	
*/
-----------------------------------------------------------------------------------------

SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = (
SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
		nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE left(cast(dFecTipCam as date),10) = '2016-03-01' )


SELECT 		
	/*
	ROW_NUMBER() 
	OVER(PARTITION BY MONTH (CRE.DFECDESCRE)
	ORDER BY LEFT(CAST(CRE.dFecDesCre AS DATE),10) ) AS Secuencia
	*/
	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)	
	,NombreMes =DATENAME(MONTH, CRE.DFECDESCRE)	
	,CodigoCliente = CLI.cCodCliente 				
	,CodigoCredito = CRE.cCodCtaCre			
	,CRE.cCodTipCre
	,TipoCredito=STC.cDesTipCre
	,SubTipoCredito=STC.cDesSubTip 
	,CRE.cCodProduc
	,ProductoCrediticio=STC.cDesProCre 
	,CRE.cCodSubPro	
	,SubProductoCrediticio=STC.cDesSubcRE 						
	,MontoDesemb = 				
	case cre.cCodTipMon
			 when '1' then CRE.nMonCapDes  
			 when '2' then CRE.nMonCapDes * @nTipCamb
			 end 					 			 
			,Moneda =
			 case cre.cCodTipMon
			 when '1' then  'SOLES'
			 when '2' then  'DOLARES'
			 end 			
			,TEM= CRE.nTasintCom
			,TipoTasa = CRE.cTipTasCom
			,DetalleTipoTasa =
				Case CRE.cTipTasCom
				When 'TM' THEN 'ESPECIAL MAYOR'
				When 'TT' THEN 'DE TABLA'
				When 'TM' THEN 'DE ADMINISTRAC'
				When 'TJ' THEN 'DE JEFATURA'
				When 'TG' THEN 'DE GERENCIA'
				When 'ES' THEN 'GER OPE/FINAN'
				ELSE CRE.cTipTasCom END			
			,FechaDesembolsoCredito = left(cast(CRE.dFecDesCre as date),10)
			,FechaCancelacionCredito = isnull(left(cast(CRE.dFecCulCre as date),10),'') 	
			,PlazoInicial = CRE.nNumDiaApr
			,CuotasAprobadas = CRE.nNumCuoApr
			,DiasGracia = CRE.nNumDiaGra
			,FormaPago= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)			
			,PlazoHastaLaCanc=
				ISNULL(
				DATEDIFF(day,left(cast(CRE.dFecDesCre as date),10),left(cast(CRE.dFecCulCre as date),10)),'')
			,DescripcionMotivoSalidaOperacion=ISNULL(M.cDesCotSalOpe,'')
			,SaldoSoles=
			 case cre.cCodTipMon
			 when '1' then (CRE.nMonCapDes - CRE.nMonCapPag) 
			 when '2' then (CRE.nMonCapDes - CRE.nMonCapPag) * @nTipCamb
			 end 		
			,SituacionCredito =
			 Case CRE.cEstCreCon
			 when 'G' then 'CANCELADO' 
			 ELSE D.cDesConCre
			 END
			--,EC.cDescriEst AS 'EstadoCredito'			
			,O.cDesOficin, Zona = ZON.cAbrZona	
			,cCodModCre = 'KPY'
			,CodAsesor = CRE.cCodUsuAna
			,FechaIngreso	= LEFT(CAST(SP.dFecIngIns AS DATE),10)
			,FechaCese		= ISNULL(LEFT(CAST(SP.dFecCesIns AS DATE),10),'')
INTO #curTab01					
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
			INNER JOIN [GENMCRECLI] CLI 
				ON CLI.cCodCtaCre = CRE.cCodCtaCre		
			INNER JOIN KPYTSUBTIPCRE STC
				ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
				AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
			INNER JOIN KPYTEstCreCon EC 
				ON EC.cEstCreCon = CRE.cEstCreCon
			INNER JOIN GENTOficinas O 
				ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
			INNER JOIN Gentofizonas GOZ
				ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
			INNER JOIN GentZonas ZON
				ON ZON.nCodZona = GOZ.nCodZona	
			inner JOIN [sipmpersonal] SP 
				ON SP.cCodPerson = CRE.cCodUsuAna	
			--condicion credito 
			 INNER JOIN [KPYTConCredit] D
				ON D.cCondicCon = CLI.cCondicCon			
			 left join KPYDSalOpeCre S
				on S.cCodCtaCre = CRE.cCodCtaCre and S.lEstSalOpe = 1 
					and S.dFecRegOpe=left(cast(CRE.dFecCulCre as date),10)			
			 left join KPYTMotSalOpe M
				on M.cCodMotSalOpe = S.cCodMotSalOpe and M.lEstMotSalOpe = 1				 				
										
		WHERE CRE.cEstCreCon in ('F','H','G','I')					
			and left(cast(CRE.dFecDesCre as date),10) >= '2015-01-01'
			and left(cast(CRE.dFecDesCre as date),10) <= '2016-02-29'				
	
	UNION ALL		

SELECT  				
		/*	
			ROW_NUMBER() 
			OVER(PARTITION BY MONTH (PREN.dFecCreKpr)
					ORDER BY left(cast(PREN.dFecCreKpr as date),10) ) AS Secuencia 
		*/
			Anio= year(PREN.dFecCreKpr), Mes = MONTH (PREN.dFecCreKpr)			
			,NombreMes =DATENAME(month, PREN.dFecCreKpr)	
			-------------------------------------------------------------
			,CodigoCliente = CLI.cCodCliente 	
			--Datos del credito
			,CodigoCredito = PREN.cCodCtaKpr							
			,cCodTipCre='03'
			,TipoCredito= 'CONSUMO '
			,SubTipoCredito= 'PIGNORATICIOS' --STC.cDesSubTip 
			,cCodProduc='13'			
			,ProductoCrediticio= 'PRESTAMOS' --STC.cDesProCre 			
			,cCodSubPro='16'		
			,SubProductoCrediticio= 'CREDIJOYAS' --STC.cDesSubcRE 						
			,MontoDesemb = 
				Case PREN.cCodTipMon
				WHEN '1' THEN PREN.nMonCreKpr
				WHEN '2' THEN @nTipCamb * PREN.nMonCreKpr
				END							 			 
			,Moneda =
			 case PREN.cCodTipMon
			 when '1' then  'SOLES'
			 when '2' then  'DOLARES'
			 end 			
			,TEM= PREN.nTasIntKpr
			,TipoTasa = 'TT'
			,DetalleTipoTasa = 'DE TABLA'				
			,FechaDesembolsoCredito = left(cast(PREN.dFecCreKpr as date),10)
			,FechaCancelacionCredito = isnull(left(cast(PREN.dFecVenKpr as date),10),'') 
				
			,PlazoInicial = PREN.nDiaPlaKpr
			,CuotasAprobadas = PREN.nNumRenKpr
			,DiasGracia = 0
			,FormaPago= (PREN.nDiaPlaKpr * PREN.nNumRenKpr) 
			,PlazoHastaLaCanc=
				ISNULL(
				DATEDIFF(day,left(cast(PREN.dFecCreKpr as date),10),left(cast(PREN.dFecVenKpr as date),10)),'')

			,DescripcionMotivoSalidaOperacion = ISNULL(M.cDesCotSalOpe,'')
			,SaldoSoles=
			 case PREN.cCodTipMon
			 when '1' then PREN.nMonSalAct 
			 when '2' then PREN.nMonSalAct * @nTipCamb
			 end 		
			,SituacionCredito = EC.cDesEstKpr			 						
			,O.cDesOficin
			,Zona = ZON.cAbrZona		
			,cCodModCre = 'KPR'	
			,CodAsesor = PREN.cCodUsuKpr
			,FechaIngreso	= LEFT(CAST(SP.dFecIngIns AS DATE),10)
			,FechaCese		= ISNULL(LEFT(CAST(SP.dFecCesIns AS DATE),10),'')		
			
	FROM [KPRMCREPRENDA] PREN (NOLOCK)								 						
			INNER JOIN [GENMCRECLI] CLI 
				ON CLI.cCodCtaCre = PREN.cCodCtaKpr
			INNER JOIN KPRTEstCredito  EC 			           
				ON EC.cCodEstKpr = PREN.cCodEstKpr
			INNER JOIN GENTOficinas O 
				ON O.cCodOficin = PREN.cCodOficin and O.lConEstado = '1'			
			INNER JOIN Gentofizonas GOZ
				ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
			INNER JOIN GentZonas ZON
				ON ZON.nCodZona = GOZ.nCodZona	
			inner JOIN [sipmpersonal] SP 
				ON SP.cCodPerson = PREN.cCodUsuKpr					
			left join KPYDSalOpeCre S
				on S.cCodCtaCre = PREN.cCodCtaKpr and S.lEstSalOpe = 1 
					and S.dFecRegOpe = left(cast(PREN.dFecVenKpr as date),10)			
			left join KPYTMotSalOpe M
				on M.cCodMotSalOpe = S.cCodMotSalOpe and M.lEstMotSalOpe = 1
	WHERE PREN.cCodEstKpr 
			IN ('D','A','R','G','H')									
		AND LEFT(cast(PREN.dFecCreKpr as date),10) >= '2015-01-01'
		AND LEFT(cast(PREN.dFecCreKpr as date),10) <= '2016-02-29'

-----------------------------------------------------------------------------------------

/*
	DROP TABLE #curTab01
	DROP TABLE #curTab02
*/

SELECT * FROM #curTab01
--WHERE CodAsesor = 'AHUARA'
ORDER BY Anio, Mes
-- (274,226 row(s) affected)

SELECT  Anio, Mes, Fecha = CAST(Anio AS CHAR(4)) + CAST(Mes AS CHAR(4)),
		NombreMes, cDesOficin,	Zona, CodAsesor, 
		Cuentas = COUNT(DISTINCT (CodigoCredito))		
INTO #curTab02
FROM #curTab01
--WHERE CodAsesor = 'AHUARA'
GROUP BY Anio, Mes, NombreMes, cDesOficin, Zona, CodAsesor
ORDER BY Anio, Mes

-- (12,157 row(s) affected)

SELECT	A.Anio, A.Mes, Fecha = 
		CASE WHEN Mes IN ('10','11','12') THEN CAST(Anio AS CHAR(4)) + '/' +  CAST(Mes AS CHAR(2)) 
		ELSE CAST(Anio AS CHAR(4)) + '/0' +  CAST(Mes AS CHAR(2))
		END, 
		A.NombreMes, A.cDesOficin, A.Zona, A.CodAsesor, A.Cuentas
INTO #curTab03
FROM #curTab02 A
--WHERE A.CodAsesor = 'AHUARA'

-- SENIOR I Y II

/*
	DROP TABLE #curTab03
*/
			
-----------------------------------------------------------------------------------------
SELECT  P.cCodPerson, P.cNomPerson, R.cDesAreaCmac, UltimoCargo	= B.cDesCarPer , 
		Nivel = ISNULL(D.cDesClaSub,'NO INDICA'), 
		Fecha = ISNULL(C.cCodPeriodo,''),
		FechaCese		= ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),''),		
		EstadoLaboral	= CASE P.cCodEstPer
							WHEN 'C' THEN 'CESADO'
							WHEN 'A' THEN 'VIGENTE'
							ELSE 'NO INDICA'
						  END		
INTO #curTab04
FROM [sipmpersonal] P	
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = P.cCodAreaCmac
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson						
			AND C.cCodPeriodo <= '2016/01' 
			AND C.cCodPeriodo >= '2015/01' 
			AND C.cCodSituac = 'A'										
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPTClaSubNiv] D 							
		ON D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub 
			AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	9
WHERE	P.cCodPerson IN --('AHUARA')
		(SELECT DISTINCT CodAsesor FROM #curTab03 )
ORDER BY  C.cCodPeriodo

--------------------------------------------------------------
/*
	SELECT *
	FROM SIPDAscRotPer
	WHERE cCodPerson = 'AHUARA'

	DROP TABLE #curTab04

*/

SELECT  cCodPerson,cCodPeriodo,
		DiasLaborados = COUNT(*)-SUM(nTotFalDia)
INTO #curListAsist
FROM SOFCMACHYO_DIARIO_TARDE.dbo.SIPDKardexAsis
WHERE cCodPerson  -- = 'lferna'
		IN (SELECT DISTINCT CodAsesor FROM #curTab03)
		AND cCodPeriodo <= '2016/02'
		AND cCodPeriodo >= '2015/01'
GROUP BY cCodPerson, cCodPeriodo
ORDER BY cCodPeriodo
-- (15,139 row(s) affected) 


/*
	DROP TABLE #curTab03
	DROP TABLE #curTab04
*/

SELECT	A.Anio, A.Mes, A.NombreMes, A.cDesOficin, A.Zona, A.CodAsesor, A.Cuentas, Fecha
FROM #curTab03 A
WHERE A.CodAsesor = 'AHUARA'

SELECT  cCodPerson,cNomPerson, cDesAreaCmac, UltimoCargo, Nivel, Fecha 
FROM #curTab04
WHERE cCodPerson = 'AHUARA'

SELECT *
FROM #curListAsist
WHERE cCodPerson = 'AHUARA'


------------------------------------------------------------------

SELECT	A.Anio, A.Mes, A.Fecha, A.NombreMes, A.cDesOficin, A.Zona, A.CodAsesor, 
		B.cNomPerson, A.Cuentas, C.DiasLaborados,
		--B.cCodPerson, 
		 B.cDesAreaCmac, B.UltimoCargo, B.Nivel, B.Fecha, B.FechaCese, B.EstadoLaboral 		
FROM #curTab03 A
	INNER JOIN #curTab04 B
		ON B.cCodPerson = A.CodAsesor
			AND A.Fecha =  B.Fecha
	INNER JOIN #curListAsist C
		ON C.cCodPerson = A.CodAsesor
			AND C.cCodPeriodo = A.Fecha
--WHERE A.CodAsesor = 'AHUARA'
ORDER BY A.Anio, A.Mes, A.CodAsesor


/*
	
	DROP TABLE #curTab02
	DROP TABLE #curTab01
	DROP TABLE #curTab03
	DROP TABLE #curTab04
	DROP TABLE #curListAsist

*/