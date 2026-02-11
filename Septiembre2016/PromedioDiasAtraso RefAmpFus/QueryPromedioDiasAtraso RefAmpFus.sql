

/*

SELECT
		R.*
FROM KPYDCreRefina R      
WHERE R.cCtaCreRef = '107019101000916847' -- '107023101000222270'
	AND dFecModCta >= '2015-01-01'
	AND cCodEstRef = 'R'


*/



SELECT	kpy.ccodctacre, ref.cCtaCreAnt ,  dFecModCta ,
		ref.cCodSolCre, Fecha = LEFT(CAST(dFecModCta AS DATE),10), cMotCamPla,
		ref.cCodTipRep, cDesMotCam = cDesMotCam + ' ' + ISNULL(cDesTipRep,''), 	kpy.cEstCreCon , ref.nNumRefCre
INTO #detacam
FROM KPYMCRECONVEN kpy 
       LEFT JOIN KPYDCreRefina ref      
             on kpy.cCodCtaCre = ref.cCtaCreRef
       LEFT JOIN KPYTMotCamPla b  ---  SELECT * FROM KPYTMotCamPla
             on CASE WHEN ref.cMotCamPla  = 2 AND REF.CIndPrePag = 'S' THEN 6 ELSE ref.cMotCamPla END 
			 = b.cCodMotCamPla
       LEFT JOIN GentTipRep c --- select * from GentTipRep
             on  CASE WHEN ref.cMotCamPla  = 2 AND REF.CIndPrePag = 'S' THEN 6 ELSE ref.cMotCamPla END = c.cCodMotCamPla
				AND   CASE WHEN ref.cMotCamPla  = 2 AND REF.CIndPrePag = 'S' THEN 1 ELSE ref.cCodTipRep END                                  
				= c.cCodTipRep
WHERE kpy.cEstCreCon IN ('F','H')
       --AND cCodEstRef = 'R'
       AND dFecModCta >= '2015-01-01'   
	   --AND kpy.ccodctacre IN ()
ORDER BY 6 DESC ,1,3,2

/*
	SELECT * FROM #detacam
	WHERE ccodctacre = '107023101000222270'

	SELECT * 
	FROM KPYMCRECONVEN 
	WHERE ccodctacre = '107023101000222270'

	SELECT *
	FROM KPYDCreRefina
	--WHERE ccodctacre = '107023101000222270'
	--WHERE cCtaCreRef = '107023101000222270'	 
	WHERE cCtaCreAnt = '107023101000222270'


*/
-- (74,182 row(s) affected)
-- (74,366 row(s) affected)

--02

SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
				nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE left(cast(dFecTipCam as date),10) ='2016-09-01'				
				)

SELECT 			Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
				,NombreMes =DATENAME(month, CRE.DFECDESCRE)											
				--Datos del credito					
				,CLI.cCodCliente AS 'CodigoCliente'						
				,CRE.cCodTipCre , CRE.cCodProduc , CRE.cCodSubPro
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
				,DiasdeMora = CRE.nDiaAtrCre 														 
				,LEFT(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso'										
				,CRE.cCodUsuAna AS 'CodAsesorActual'
				,CRE.cCodDesCre , CRE.cCodOficin
				,Z.ccodctacre, Z.cCtaCreAnt ,Z.Fecha, Z.cMotCamPla, Z.cCodTipRep, Z.cDesMotCam, Z.cEstCreCon

INTO #curTab01		-- DROP TABLE #curTab01						
FROM [KPYMCRECONVEN] CRE (NOLOCK)
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	
	INNER JOIN #detacam Z
		ON Z.cCodCtaCre = CRE.cCodCtaCre													

ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)

-- (74,182 row(s) affected)
-- (83,627 row(s) affected) 

--03

SELECT 	CRE.Anio , CRE.Mes 
				,CRE.NombreMes
				,CLIM.cCodSbs
				,CRE.CodigoCliente
				,CLIM.cNomCliente AS 'NombreCliente'				
				--Datos del credito	
				,CRE.ccodctacre, CRE.Fecha, CRE.cMotCamPla, CRE.cCodTipRep, CRE.cDesMotCam, CRE.cEstCreCon
				
				,STC.cDesTipCre AS 'TipoCredito'
				,STC.cDesSubTip AS 'SubTipoCredito'			 
				,STC.cDesProCre AS 'ProductoCrediticio' 			 
				,STC.cDesSubcRE AS 'SubProductoCrediticio' 										
				,CRE.Moneda
				,CRE.TipoCambio 
				,CRE.MontoDesembolsoenSoles 						
				,CRE.nSaldoCapi 
				,CRE.nSaldoVen 
				,CRE.nSaldoJud 
				,CRE.TEM 
				,CRE.PlazoCuotaEnDias 
				,CRE.CuotasAprobadas
				,CRE.DiasGracia 
				,CRE.PlazoTotalEnDias 
				,EstadoCredito =
				 Case CRE.cEstCreCon
				 when 'G' then 'CANCELADO' 
				 ELSE D.cDesConCre
				 END
				,CRE.DiasdeMora 
				,CRE.FechaDesembolso				
				,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')				
				,CRE.CodAsesorActual
				,SP.cNomPerson AS 'NombreAsesorActual'			
				,Oficina = O.cDesOficin										
				,Zona = ZON.cDesZona
				,CRE.cCtaCreAnt

INTO #curTab02		-- DROP TABLE #curTab02
FROM #curTab01 CRE (NOLOCK)					
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre		
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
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
		ON SP.cCodPerson = CRE.CodAsesorActual	
	--condicion credito 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 		
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre											

ORDER BY CRE.Anio , CRE.Mes 

-- (74,182 row(s) affected)
-- (83,627 row(s) affected)

-- SELECT * FROM #curTab02

/*
	
	SELECT * FROM #curTab02

*/

-- 04

-- SELECT * FROM #curTab02


SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		
FROM [HYO00402\HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curTab02 B
		ON B.cCodSbs = A.CCODSBS
ORDER BY A.CCODSBS 


CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)


SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		
FROM #curSBS00 A


CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)


SELECT  CCODSBS, CMESPRO, NCANENT, CCLAFIN ,	
		Calificacion = CASE CCLAFIN 
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'
							WHEN 8 THEN 'NORMAL'
							ELSE 'NO REGISTRA' END 											 				
INTO #curSBS02
FROM #curSBS01


CREATE NONCLUSTERED INDEX #curSBS02_CCODSBS_IXN ON #curSBS02 (CCODSBS)


-- 05 

SELECT  A.* , 
		B.NCANENT , B.CCLAFIN , B.Calificacion
INTO #curTab03
FROM #curTab02 A
	LEFT JOIN #curSBS02 B
		ON B.CCODSBS = A.cCodSbs
ORDER BY A.Anio , A.Mes


/*
SELECT * FROM #curTab03
WHERE ccodctacre = '107023101000222270'
*/

CREATE NONCLUSTERED INDEX #curTab03_ccodctacre_IXN ON #curTab03 (ccodctacre)

SELECT  CredAct = ccodctacre , CredAnt = cCtaCreAnt , CodigoCliente , NombreCliente ,
		cMotCamPla , cCodTipRep , cDesMotCam ,
		Fecha = MIN(LEFT(CAST(Fecha AS DATE),10))
INTO #curTab04		-- DROP TABLE #curTab04
FROM #curTab03
GROUP BY ccodctacre , cCtaCreAnt , CodigoCliente , NombreCliente , cMotCamPla , cCodTipRep , cDesMotCam 
ORDER BY ccodctacre

-- (79,520 row(s) affected)

-- SELECT * FROM #curTab04 WHERE CredAct = '107023101000222270'

CREATE NONCLUSTERED INDEX #curTab04_CredAnt_IXN ON #curTab04 (CredAnt)


SELECT	
		B.CredAct , B.CredAnt , B.CodigoCliente , B.NombreCliente , B.cMotCamPla , B.cCodTipRep , B.cDesMotCam , B.Fecha ,
		A.cCodCtaCre , A.cCodPlaPag , A.cNumCuoPla , A.cCodDesemb , A.dFecVenPag , A.dFecPagCuo	, A.cCodEstCuo , A.cCodEstPla ,
		A.cCodEstDes , nDiaVenCuo = CASE WHEN A.nDiaVenCuo < 0 THEN  0 ELSE  A.nDiaVenCuo END 
INTO #curTab05		-- DROP TABLE #curTab05
FROM KPYDPLANPAGCRE A
	INNER JOIN #curTab04 B
		ON B.CredAnt =  A.cCodCtaCre
WHERE B.CredAnt = '107002101008087149'
	AND LEFT(CAST(A.dFecPagCuo AS DATE),10) <= B.Fecha
	AND cCodPlaPag IN (SELECT MAX(cCodPlaPag) FROM KPYDPLANPAGCRE WHERE ccodctacre = '107002101008087149')
ORDER BY A.cNumCuoPla

-- SELECT * FROM  #curTab05

DELETE FROM #curTab05

CREATE NONCLUSTERED INDEX #curTab05_CredAnt_IXN ON #curTab05 (CredAnt) 

	
/*
SELECT 
		A.cCodCtaCre , A.cCodPlaPag , A.cNumCuoPla , A.cCodDesemb , A.dFecVenPag , A.dFecPagCuo	, A.cCodEstCuo , A.cCodEstPla ,
		A.cCodEstDes , A.nDiaVenCuo
FROM KPYDPLANPAGCRE A
WHERE A.cCodCtaCre = '107002101008087149'
	AND cCodPlaPag IN (SELECT MAX(cCodPlaPag) FROM KPYDPLANPAGCRE WHERE ccodctacre = '107002101008087149')
ORDER BY A.cNumCuoPla
*/	

-- CREACION DE CURSOR

-------------------------------------------------------------------------------------------------------

DECLARE @CredAnt CHAR(18)			  		
			
DECLARE cCurRefAmpFis CURSOR FOR	
		
	SELECT DISTINCT CredAnt FROM #curTab04

OPEN cCurRefAmpFis
FETCH cCurRefAmpFis INTO @CredAnt
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #curTab05
	SELECT	
		B.CredAct , B.CredAnt , B.CodigoCliente , B.NombreCliente , B.cMotCamPla , B.cCodTipRep , B.cDesMotCam , B.Fecha ,
		A.cCodCtaCre , A.cCodPlaPag , A.cNumCuoPla , A.cCodDesemb , A.dFecVenPag , A.dFecPagCuo	, A.cCodEstCuo , A.cCodEstPla ,
		A.cCodEstDes , nDiaVenCuo = CASE WHEN A.nDiaVenCuo < 0 THEN  0 ELSE  A.nDiaVenCuo END 	
	FROM KPYDPLANPAGCRE A
		INNER JOIN #curTab04 B
			ON B.CredAnt =  A.cCodCtaCre
	WHERE B.CredAnt = @CredAnt
		AND LEFT(CAST(A.dFecPagCuo AS DATE),10) <= B.Fecha
		AND cCodPlaPag IN (SELECT MAX(cCodPlaPag) FROM KPYDPLANPAGCRE WHERE ccodctacre = @CredAnt)
	ORDER BY A.cNumCuoPla																

FETCH cCurRefAmpFis INTO @CredAnt
END
CLOSE cCurRefAmpFis
DEALLOCATE cCurRefAmpFis

-------------------------------------------------------------------------------------------------------

-- CURSOR PARA PROMEDIOS

SELECT * FROM #curTab05
WHERE CredAnt = '107023101000222270'


SELECT  CredAct, CredAnt, CodigoCliente, NombreCliente,
		PromDiaAtr = AVG(nDiaVenCuo) 
INTO #curTab06		-- DROP TABLE #curTab06
FROM #curTab05
WHERE CredAnt = '107002101009113295'
GROUP BY CredAct, CredAnt, CodigoCliente, NombreCliente


SELECT * FROM #curTab06
DELETE FROM #curTab06

CREATE NONCLUSTERED INDEX #curTab06_CredAnt_IXN ON #curTab06 (CredAnt)  

-------------------------------------------------------------------------------------------------------

DECLARE @CreditoAnt CHAR(18)			  		
			
DECLARE cCurRefAmpFisProm CURSOR FOR	
		
	SELECT DISTINCT CredAnt FROM #curTab05 

OPEN cCurRefAmpFisProm
FETCH cCurRefAmpFisProm INTO @CreditoAnt
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #curTab06
	SELECT  CredAct, CredAnt, CodigoCliente, NombreCliente, PromDiaAtr = AVG(nDiaVenCuo) 
	FROM #curTab05
	WHERE CredAnt = @CreditoAnt
	GROUP BY CredAct, CredAnt, CodigoCliente, NombreCliente

FETCH cCurRefAmpFisProm INTO @CreditoAnt
END
CLOSE cCurRefAmpFisProm
DEALLOCATE cCurRefAmpFisProm

-------------------------------------------------------------------------------------------------------

SELECT  * FROM #curTab06 
WHERE CredAnt = '107023101000222270'




/*
	
	DROP TABLE #detacam
	DROP TABLE #curTab01
	DROP TABLE #curTab02
	DROP TABLE #curTab03
	DROP TABLE #curTab04
	DROP TABLE #curTab05
	DROP TABLE #curTab06
	DROP TABLE #curSBS00
	DROP TABLE #curSBS01
	DROP TABLE #curSBS02		

*/