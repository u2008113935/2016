

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-12-01'				
				)

SELECT  --TOP 5
		Anio =  YEAR(CRE.dFecDesCre), Mes = MONTH(CRE.dFecDesCre), NombreMes = DATENAME(MONTH,CRE.dFecDesCre),
		CodSBSCliente = CLIM.cCodSbs, CLI.cCodCliente AS 'CodigoCliente', NroDocumento = CLIM.cNroDocIde,						
		CLIM.cNomCliente AS 'NombreCliente', X.cCodLinCre, 
		CodSBSAval = AA.cCodSbs,
		CodAval = X.cCodClient, AA.cNomCliente AS 'NombreAval', B.cDesRelCta, 
		P.cCodPerson,
		Email = CO.cCorreoEle, R.cDesAreaCmac,  UltimoCargo		= BB.cDesCarPer , 
		FechaIng	= LEFT(CAST(P.dFecIngIns AS DATE),10), 
		FechaCese			= ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),''),		
		EstadoLaboral	= CASE P.cCodEstPer
							WHEN 'C' THEN 'CESADO'
							WHEN 'A' THEN 'VIGENTE'
							ELSE 'NO INDICA'
						  END,	
						  	
		CRE.cCodCtaCre, STC.cDesTipCre AS 'TipoCredito', STC.cDesSubTip AS 'SubTipoCredito', 
		STC.cDesProCre AS 'ProductoCrediticio', 			 
		STC.cDesSubcRE AS 'SubProductoCrediticio', 	
		MontoDesembolso = CRE.nMonCapDes,
		Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				  END, 		
		TipoCambio = @nTipCambio,
		MontoDesembolsoSoles = 
					case cre.cCodTipMon
					WHEN '1' THEN CRE.nMonCapDes
					WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
					END,		
		SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
									THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
										* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),
		SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END),
		SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),											
		TEM = CRE.nTasintCom, TasaMoratoria =  CRE.nTasIntMor,
		PlazoCuotaEnDias = CRE.nNumDiaApr, CuotasAprobadas = CRE.nNumCuoApr,				 														 
		FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10),
		FechaCancelacion = ISNULL(LEFT(CAST(CRE.dFecCulCre AS DATE),10),''), 												
		EstadoCredito =
				 CASE CRE.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
		CodigoAsesor = CRE.cCodUsuAna , NombreAsesor = SP.cNomPerson ,	
		CRE.cCodOficin ,Oficina = O.cDesOficin, Zona = ZON.cAbrZona	

INTO #curTab00
FROM CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 	
	
	INNER JOIN [GENMCRECLI] CLI 
		ON CLIM.cCodCliente = CLI.cCodCliente
	
	INNER JOIN KPYMCRECONVEN CRE		
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	
	INNER JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna	
	
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon
				
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMDirecc] DC							
		ON DC.cCodCliente = CLIM.CCODCLIENTE and DC.bDirPredet = '1'
	INNER JOIN [GenTDepartame] DEP1
		ON DEP1.cCodDepart = DC.cCodDepart
	INNER JOIN [GentProvincia] PRO1
		ON pro1.cCodProvin = DC.cCodProvin and pro1.cCodDepart = DC.cCodDepart
	INNER JOIN [GentDistrito] DIS1
		ON dis1.cCodDistri = DC.cCodDistri	 and dis1.cCodProvin = DC.cCodProvin 
			and dis1.cCodDepart = DC.cCodDepart	
	
	INNER JOIN GENTZona Z
		ON Z.cCodZona = DC.cCodZona 
			AND Z.cCodDepart = DC.cCodDepart
			AND Z.cCodProvin = DC.cCodProvin
			AND Z.cCodDistri = DC.cCodDistri			
		
	INNER JOIN KPYTCREMULCLI X
		ON X.cCodLinCre = CLI.cCodLinCre
	INNER JOIN GENTTipRelCta B
		ON X.cCodRelCta = B.cCodRelCta

	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] AA
		ON AA.cCodCliente = X.cCodClient 	

	INNER JOIN [sipmpersonal] P
		ON P.cNumDocIde = AA.cNroDocIde 
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = P.cCodAreaCmac AND R.lConEstado = 1
	INNER JOIN SIPTCARGOPER BB
		ON BB.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN [SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	AND C.cCodPeriodo = '2016/10'
			AND C.cCodSituac = 'A'										
	LEFT JOIN [SIPTClaSubNiv] DD 							
		ON	DD.cCodNivel = C.cCodNivel AND DD.cCodSubNiv = C.cCodSubNiv 
			AND DD.cCodClaSub = C.cCodClaSub AND DD.lConEstado = 1 
			AND DD.nCodPAPApr	=	9
	INNER JOIN [GENTOficinas] OO 
		ON OO.cCodOficin = P.cCodOficin AND OO.lConEstado = '1'					
	INNER JOIN GENTCorreoUsu CO
		ON CO.cCodUsuari = P.cCodPerson	

WHERE CRE.cEstCreCon IN ('F','H','G')	
	AND CLIM.cCodCliente != X.cCodClient 
	--AND CLIM.cCodCliente = '107012504683'
ORDER BY CLIM.cCodCliente



-- SELECT * FROM #curTab00

-- DROP TABLE #curTab00


SELECT  CodigoCredito = C.cCodCtaCre , A.cCodLinCre , CodigoGarante = A.cCodCliente, A.cCodTipGar,
		X.cdestipgar 												                                                                                                         
INTO #curGarantias00
FROM KPYDGarLinCre A     
	INNER JOIN CMACHYOCLI_MANIANA..CLIMGARCLIENTE B			   
		ON A.CCODCLIENTE = B.CCODCLIENTE    
			AND A.CCODGARCLI = B.CCODGARCLI 	
	INNER JOIN #curTab00 C
		ON C.cCodLinCre = A.cCodLinCre 
	
	LEFT JOIN GENDGarantia X
		ON X.ccodgarant = A.cCodTipGar 
			AND X.lconestado = 1
				
WHERE A.cCodEstGar = 'A'	
ORDER BY C.cCodCtaCre

-- (7,884 row(s) affected)

-- SELECT cCodTipGar,* FROM GENDGarantia

-- SELECT * FROM #curTab00

CREATE NONCLUSTERED INDEX #curTab00_CodSBSCliente_IXN ON #curTab00 (CodSBSCliente)
CREATE NONCLUSTERED INDEX #curTab00_CodSBSAval_IXN ON #curTab00 (CodSBSAval)

-- CLIENTE

SELECT   A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		-- DROP TABLE #curSBS00 
FROM HYO00401.CRICMACHYO.dbo.urirccmae A
	INNER JOIN #curTab00 B
		ON B.CodSBSCliente = A.CCODSBS	
ORDER BY A.CCODSBS 

CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)


SELECT DISTINCT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		-- DROP TABLE #curSBS01
FROM #curSBS00 A

CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)

-- SELECT * FROM #curSBS01

SELECT  CodSBSCliente = A.CCODSBS, A.CMESPRO, NumEntCliente = A.NCANENT, CalifC = A.CCLAFIN, 
		CalifCliente = CASE A.CCLAFIN 
						WHEN 0 THEN 'NORMAL'					
						WHEN 1 THEN 'CPP'
						WHEN 2 THEN 'DEFICIENTE'
						WHEN 3 THEN 'DUDOSO'
						WHEN 4 THEN 'PERDIDA'
						WHEN 8 THEN 'NORMAL'
						ELSE 'NO REGISTRA' END 											 			
							
INTO #curSBS04		-- DROP TABLE #curSBS04
FROM #curSBS01 A
ORDER BY A.CCODSBS


-- AVAL

SELECT   A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS000		-- DROP TABLE #curSBS00 
FROM HYO00401.CRICMACHYO.dbo.urirccmae A
	INNER JOIN #curTab00 B
		ON B.CodSBSAval = A.CCODSBS	
ORDER BY A.CCODSBS 

CREATE NONCLUSTERED INDEX #curSBS000_CCODSBS_IXN ON #curSBS000 (CCODSBS)


SELECT DISTINCT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS001		-- DROP TABLE #curSBS001
FROM #curSBS000 A

CREATE NONCLUSTERED INDEX #curSBS001_CCODSBS_IXN ON #curSBS001 (CCODSBS)

-- SELECT * FROM #curSBS01

SELECT  CodSBSAval = A.CCODSBS, A.CMESPRO, NumEntAval = A.NCANENT, CalifA = A.CCLAFIN, 
		CalifAval = CASE A.CCLAFIN 
						WHEN 0 THEN 'NORMAL'					
						WHEN 1 THEN 'CPP'
						WHEN 2 THEN 'DEFICIENTE'
						WHEN 3 THEN 'DUDOSO'
						WHEN 4 THEN 'PERDIDA'
						WHEN 8 THEN 'NORMAL'
						ELSE 'NO REGISTRA' END 											 			
							
INTO #curSBS004		-- DROP TABLE #curSBS004
FROM #curSBS001 A
ORDER BY A.CCODSBS



SELECT * FROM #curSBS04
SELECT * FROM #curSBS004
SELECT * FROM #curGarantias00
SELECT * FROM #curTab00

SELECT  *,  
		cCodLinCre, cdestipgar
FROM #curGarantias00
-- (7,884 row(s) affected)


SELECT  DISTINCT   
		cCodLinCre, cdestipgar
INTO #curGarantias01
FROM #curGarantias00
-- (7,148 row(s) affected)


SELECT  X.* ,
		NumEntCliente = ISNULL(C.NumEntCliente,0) , CalifCliente = ISNULL(C.CalifCliente,'NO REGISTRA') ,
		NumEntAval = ISNULL(A.NumEntAval,0) , CalifAval = ISNULL(A.CalifAval,'NO REGISTRA')
FROM #curTab00 X	
	LEFT JOIN #curSBS04 C
		ON C.CodSBSCliente = X.CodSBSCliente
	LEFT JOIN #curSBS004 A
		ON A.CodSBSAval = X.CodSBSAval

-- (7,205 row(s) affected)


DROP TABLE #curSBS004
DROP TABLE #curSBS04
DROP TABLE #curTab00


/*

SELECT
	DepartDomi = isnull(DEP1.cNomDepart,'NO INDICADO'),
	ProvinDomi = isnull(PRO1.cNomProvin,'NO INDICADO'),
	DistriDomi = isnull(DIS1.cNomDistri,'NO INDICADO')

FROM [GenTDepartame] DEP1		
	INNER JOIN [GentProvincia] PRO1
		ON pro1.cCodDepart = DEP1.cCodDepart
	INNER JOIN [GentDistrito] DIS1
		ON dis1.cCodDepart = PRO1.cCodDepart		
WHERE DEP1.cNomDepart = 'HUANCAVELICA' 
	AND DIS1.cNomDistri = 'CUENCA'

*/
	

/*

SELECT * FROM KPYTCREMULCLI WHERE cCodClient = '107014618117'
SELECT * FROM GENTTipRelCta


SELECT
			A.cCodLinCre,B.cCodRelCta,B.cDesRelCta												
			--,C.*
FROM KPYTCREMULCLI A							
	INNER JOIN GENTTipRelCta B
		ON A.cCodRelCta = B.cCodRelCta
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente 

WHERE B.cCodSistema = 'KPY'						
	AND B.cCodRelCta in ('E','G','B','N')

*/