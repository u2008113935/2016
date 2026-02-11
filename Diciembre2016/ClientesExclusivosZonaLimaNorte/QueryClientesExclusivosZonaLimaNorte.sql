
/*

	solicita enviar la información sobre la cantidad por agencia (ZONA LIMA NORTE) de clientes exclusivos y 
	clientes que trabajan con caja Huancayo y una entidad mas con calificación normal en los últimos 12 meses. 	

*/

-- 00 CLIENTES ZONA LIMA NORTE

/*
SELECT	TOP 5  *
FROM HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] 
*/

SET LANGUAGE spanish;
				
SELECT  
		CLI.cCodCliente AS 'CodigoCliente' ,CLIM.cNomCliente AS 'NombreCliente' , CLIM.cCodSbs , 
		CRE.cCodOficin, Oficina = O.cDesOficin , Zona = ZON.cDesZona

INTO #TAB01 							

FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente		
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	
WHERE CRE.cEstCreCon IN ('F','H','G')					
		AND ZON.nCodZona = 4		


-- (148,584 row(s) affected)

CREATE NONCLUSTERED INDEX #TAB01_cCodSbs ON #TAB01 (cCodSbs)	

-- 01 

SELECT  DISTINCT A.cCodSbs, CalOct16 = OCT16.CCLAFIN
INTO #curCalOct16		-- DROP TABLE #curCalOct16
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808 OCT16
		ON OCT16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE OCT16.CCLAFIN = 0 
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalOct16 ON #curCalOct16 (cCodSbs)	


		
SELECT  DISTINCT A.cCodSbs, CalSet16 = SET16.CCLAFIN
INTO #curCalSep16		-- DROP TABLE #curCalSep16
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_SET16  SET16
		ON SET16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE SET16.CCLAFIN = 0
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalSep16 ON #curCalSep16 (cCodSbs)
	

SELECT  DISTINCT A.cCodSbs, CalAgo16 = AGO16.CCLAFIN 
INTO #curCalAgo16		-- DROP TABLE #curCalAgo16
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_AGO16 AGO16  
		ON AGO16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE AGO16.CCLAFIN = 0
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalAgo16 ON #curCalAgo16 (cCodSbs)
	

SELECT  DISTINCT A.cCodSbs, CalJul16 = JUL16.CCLAFIN
INTO #curCalJul16		-- DROP TABLE #curCalJul16
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_JUL16 JUL16 
		ON JUL16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE JUL16.CCLAFIN = 0 
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalJul16 ON #curCalJul16 (cCodSbs)



SELECT  DISTINCT A.cCodSbs, CalJun16 = JUN16.CCLAFIN
INTO #curCalJun16		-- DROP TABLE #curCalJun16
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_JUN16 JUN16
		ON JUN16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE JUN16.CCLAFIN = 0 
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalJun16 ON #curCalJun16 (cCodSbs)


SELECT  DISTINCT A.cCodSbs, CalMay16 = MAY16.CCLAFIN
INTO #curCalMay16		-- DROP TABLE #curCalMay16
FROM #TAB01 A 	
		INNER JOIN URIRCCMAE808_MAY16 MAY16   
		ON MAY16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE MAY16.CCLAFIN = 0 
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalMay16 ON #curCalMay16 (cCodSbs)


SELECT  DISTINCT A.cCodSbs, CalAbr16 = ABR16.CCLAFIN
INTO #curCalAbr16		-- DROP TABLE #curCalAbr16
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_ABR16 ABR16
		ON ABR16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE ABR16.CCLAFIN = 0 
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalAbr16 ON #curCalAbr16 (cCodSbs)



SELECT  DISTINCT A.cCodSbs, CalMar16 = MAR16.CCLAFIN
INTO #curCalMar16		-- DROP TABLE #curCalMar16
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_MAR16 MAR16  
		ON MAR16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE MAR16.CCLAFIN = 0
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalMar16 ON #curCalMar16 (cCodSbs)



SELECT  DISTINCT A.cCodSbs, CalFeb16 = FEB16.CCLAFIN
INTO #curCalFeb16
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_FEB16 FEB16
		ON FEB16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE FEB16.CCLAFIN = 0
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalFeb16 ON #curCalFeb16 (cCodSbs)
	



SELECT  DISTINCT A.cCodSbs, CalEne16 = ENE16.CCLAFIN
INTO #curCalEne16
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_ENE16 ENE16
		ON ENE16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE ENE16.CCLAFIN = 0
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalEne16 ON #curCalEne16 (cCodSbs)



SELECT  DISTINCT A.cCodSbs, CalDic15 = DIC15.CCLAFIN
INTO #curCalDic15
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_DIC15 DIC15
		ON DIC15.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE DIC15.CCLAFIN = 0
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalDic15 ON #curCalDic15 (cCodSbs)




SELECT  DISTINCT A.cCodSbs,  CalNov15 = NOV15.CCLAFIN 
INTO #curCalNov15
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_NOV15 NOV15
		ON NOV15.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE NOV15.CCLAFIN = 0
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalNov15 ON #curCalNov15 (cCodSbs)



SELECT  DISTINCT A.cCodSbs,  CalOct15 = OCT15.CCLAFIN
INTO #curCalOct15
FROM #TAB01 A 	
	INNER JOIN URIRCCMAE808_OCT15 OCT15
		ON OCT15.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs
WHERE Oct15.CCLAFIN = 0
ORDER BY A.cCodSbs

CREATE NONCLUSTERED INDEX #curCalOct15 ON #curCalOct15 (cCodSbs)


SELECT A.CodigoCliente, A.NombreCliente, A.cCodSbs, A.cCodOficin, A.Oficina, A.Zona 
FROM #TAB01 A
ORDER BY A.CodigoCliente
-- (148,584 row(s) affected)

SELECT  DISTINCT 
		A.CodigoCliente, A.NombreCliente, A.cCodSbs 
INTO #TAB02		-- DROP TABLE #TAB02
FROM #TAB01 A
ORDER BY A.CodigoCliente
-- (69,086 row(s) affected)

	

SELECT 
		A.CodigoCliente, A.NombreCliente, A.cCodSbs,
		CalOct16 = CASE Oct16.CalOct16
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalSep16 = CASE Sep16.CalSet16
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalAgo16 = CASE Ago16.CalAgo16
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalJul16 = CASE Jul16.CalJul16
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalJun16 = CASE Jun16.CalJun16
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalMay16 = CASE May16.CalMay16
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalAbr16 = CASE Abr16.CalAbr16
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalMar16 = CASE Mar16.CalMar16
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalFeb16 = CASE Feb16.CalFeb16
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalEne16 = CASE Ene16.CalEne16
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
	    CalDic15 = CASE Dic15.CalDic15
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalNov15 = CASE Nov15.CalNov15
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END,
		CalOct15 = CASE Oct15.CalOct15
						WHEN 0 THEN 'NORMAL'											
						ELSE 'NO REGISTRA'
					END
INTO #TAB03
FROM #TAB02 A
	LEFT JOIN #curCalOct16 Oct16
		ON Oct16.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalSep16 Sep16
		ON Sep16.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalAgo16 Ago16
		ON Ago16.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalJul16 Jul16
		ON Jul16.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalJun16 Jun16
		ON Jun16.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalMay16 May16
		ON May16.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalAbr16 Abr16
		ON Abr16.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalMar16 Mar16
		ON Mar16.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalFeb16 Feb16
		ON Feb16.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalEne16 Ene16
		ON Ene16.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalDic15 Dic15
		ON Dic15.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalNov15 Nov15
		ON Nov15.cCodSbs = A.cCodSbs
	LEFT JOIN #curCalOct15 Oct15
		ON Oct15.cCodSbs = A.cCodSbs
ORDER BY A.CodigoCliente


SELECT * FROM #TAB03
ORDER BY CodigoCliente


CREATE NONCLUSTERED INDEX #TAB03 ON #TAB03 (cCodSbs)	

-- 02 CLIENTES NO EXCLUSIVOS

-- SELECT 


SELECT * FROM URIRCCMIFI
WHERE cNomIFI LIKE '%CAJA%HUANCAYO%'
-- cCodIFI = 00107


SELECT  TOP 5 *
FROM URIRCCMAE808
WHERE CCODEMP != '00107'


SELECT  TOP 5 *
FROM URIRCCSAL808_DIC14 A

	INNER JOIN URIRCCMAE808 OCT16
		ON OCT16.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodSbs

SELECT DISTINCT A.CCODSBS, A.CCODEMP				
--INTO #ClieNoExc
FROM URIRCCMAE808 A
	INNER JOIN #TAB03 B
		ON A.cCodSbs COLLATE SQL_Latin1_General_CP1_CI_AS = B.cCodSbs
WHERE --LEFT(A.Cctacon, 4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426')			
		--AND A.CCODSBS IN (SELECT CCODSBS FROM #codsbs)
		A.CCODEMP != '00107'



SELECT DISTINCT A.CCODSBS,B.NroDoc ,A.CCODEMP				
INTO #ClieNoExc
FROM URIRCCSAL808_DIC14 A
	INNER JOIN #codsbs B
		ON A.CCODSBS = B.CCODSBS
WHERE LEFT(A.Cctacon, 4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426')			
		AND A.CCODSBS IN (SELECT CCODSBS FROM #codsbs)
		AND A.CCODEMP != '00107'
			
/*
	DROP TABLE #ClieNoExc			
*/
	

CREATE NONCLUSTERED INDEX #ClieNoExc_cCodSbs ON #ClieNoExc (cCodSbs)	

--03 CLIENTES EXCLUSIVOS

-- Drop table #CliExc
		
SELECT A.CCODSBS, A.NroDoc, A.CCODEMP
INTO #CliExc
FROM #codsbs A					
WHERE A.CCODSBS NOT IN (SELECT CCODSBS FROM #ClieNoExc)
GROUP BY A.CCODSBS, A.NroDoc, A.CCODEMP		
		
CREATE NONCLUSTERED INDEX #CliExc_cCodSbs ON #CliExc (cCodSbs)			
		
		
--04 TRABAJANDO CON CLIENTES EXCLUSIVOS PARA OBTENER LA AGENCIA
	
-- DROP TABLE #tab01

SELECT	DISTINCT A.cNroDocIde ,A.cCodCliente, A.cCodOficin ,B.*
INTO #tab01
FROM SOFCMACHYO_RIESGOS.dbo.URIMdetcartera A			
	INNER join #CliExc B
		ON B.NroDoc COLLATE SQL_Latin1_General_CP1_CI_AS = A.cNroDocIde
WHERE A.CCODFECMES = '201609'
			--WHERE A.CCODFECMES = '201512'
			--WHERE A.CCODFECMES = '201511'
			--WHERE A.CCODFECMES = '201510'
			--WHERE A.CCODFECMES = '201509'
			--WHERE A.CCODFECMES = '201508'
			--WHERE A.CCODFECMES = '201507'
			--WHERE A.CCODFECMES = '201506'
			--WHERE A.CCODFECMES = '201505'
			--WHERE A.CCODFECMES = '201504'
			--WHERE A.CCODFECMES = '201503'
			--WHERE A.CCODFECMES = '201502'
			--WHERE A.CCODFECMES = '201501'
			--WHERE A.CCODFECMES = '201412'
			
				AND A.CCODESTADO <> 'K'			

CREATE NONCLUSTERED INDEX #tab01_cCodSbs ON #tab01 (cCodSbs)												
				
		
-- DROP TABLE #tab001
	
SELECT cCodOficin ,cCodSBS,cNroDocIde,NroDoc 
	,CantEnt1  = CASE when COUNT(CCODEMP) = 1  then 1  else 0 end
	,CantEnt2  = case when COUNT(CCODEMP) = 2  then 1  else 0 end
	,CantEnt3  = case when COUNT(CCODEMP) = 3  then 1  else 0 end
	,CantEnt4  = case when COUNT(CCODEMP) = 4  then 1  else 0 end
	,CantEnt5  = case when COUNT(CCODEMP) = 5  then 1  else 0 end
	,CantEnt6  = case when COUNT(CCODEMP) = 6  then 1  else 0 end
	,CantEnt7  = case when COUNT(CCODEMP) = 7  then 1  else 0 end
	,CantEnt8  = case when COUNT(CCODEMP) = 8  then 1  else 0 end
	,CantEnt9  = case when COUNT(CCODEMP) = 9  then 1  else 0 end
	,CantEnt10 = case when COUNT(CCODEMP) = 10 then 1  else 0 end
INTO #tab001
FROM #tab01
--WHERE cCodSBS = '0052559570' --'0099724943' '0091946971' -- '0036432705'
GROUP BY cCodOficin ,cCodSBS,cNroDocIde,NroDoc
--ORDER BY cCodOficin ,cCodSBS

CREATE NONCLUSTERED INDEX #tab001_cCodSbs ON #tab001 (cCodSbs)						

-- DROP TABLE #tab011

SELECT CodOficina = cCodOficin,	CantCliExc = COUNT(cCodSBS) ,CantEnt1  = SUM(CantEnt1),		CantEnt2 = SUM(CantEnt2),
       CantEnt3 =  SUM(CantEnt3) ,CantEnt4  = SUM(CantEnt4),	    CantEnt5 = SUM(CantEnt5),		CantEnt6 =  SUM(CantEnt6),
	   CantEnt7  = SUM(CantEnt7), 		CantEnt8 = SUM(CantEnt8),	    CantEnt9 =  SUM(CantEnt9), CantEnt10 = SUM(CantEnt10)	 
INTO #tab011
FROM #tab001
GROUP BY cCodOficin
--ORDER BY cCodOficin


-- 04.1 -- NO SE CONSIDERA PORQUE ESTA LA CANTIDAD DE ENTIDADES

		
--05 -- TRABAJANDO CON CLIENTES NO EXCLUSIVOS PARA OBTENER LA AGENCIA
	
-- DROP TABLE #tab02

SELECT 				 
	DISTINCT A.cNroDocIde  ,A.cCodOficin ,B.*			
INTO #tab02
FROM SOFCMACHYO_RIESGOS.dbo.URIMdetcartera A			
	INNER join #ClieNoExc B
		ON B.NroDoc COLLATE SQL_Latin1_General_CP1_CI_AS = A.cNroDocIde
WHERE A.CCODFECMES = '201609'
			--WHERE A.CCODFECMES = '201512'
			--WHERE A.CCODFECMES = '201511'
			--WHERE A.CCODFECMES = '201510'
			--WHERE A.CCODFECMES = '201509'
			--WHERE A.CCODFECMES = '201508'
			--WHERE A.CCODFECMES = '201507'
			--WHERE A.CCODFECMES = '201506'
			--WHERE A.CCODFECMES = '201505'
			--WHERE A.CCODFECMES = '201504'
			--WHERE A.CCODFECMES = '201502'
			--WHERE A.CCODFECMES = '201501'
			--WHERE A.CCODFECMES = '201412'
	
				AND A.CCODESTADO <> 'K'	
				--AND B.cCodSBS = '0099724943' -- '0052559570'		
			-- ORDER BY A.cNroDocIde				
		

			/*
				SELECT * FROM #tab02 ORDER BY cCodSBS
					-- CON CAMPO ENTIDAD
					-- (150,515 row(s) affected)

					-- SIN CAMPO ENTIDAD
					-- (97,448 row(s) affected)  -- SET 2015
					-- (95,177 row(s) affected)  -- JUN 2015
					-- (91,770 row(s) affected)  -- MAR 2015
					-- (91,081 row(s) affected)  -- DIC 2014
					-- (88,510 row(s) affected)  -- SET 2014
					-- (87,385 row(s) affected)  -- JUN 2014
					-- (84,915 row(s) affected)  -- MAR 2014

				SELECT count( distinct cNroDocIde) FROM #tab02	-- 97,036
				SELECT count( distinct CCODSBS) FROM #tab02		-- 97,036
				SELECT count( distinct NroDoc) FROM #tab02		-- 97,036
				Select * from #ClieNoExc -- (97,039 row(s) affected)

			*/

CREATE NONCLUSTERED INDEX #tab02_cCodSbs ON #tab02 (cCodSbs)			

			/*
			-- REPETIDOS
			SELECT cCodSBS, COUNT(cCodSBS) 
			FROM #tab02
			group BY cCodSBS
			HAVING COUNT(cCodSBS) > 1
			ORDER BY COUNT(cCodSBS) DESC

			SELECT * FROM #tab02 WHERE cCodSBS = '0036432705' ORDER BY cCodOficin

			*/

		-- DROP TABLE #tab002

SELECT cCodOficin ,cCodSBS,cNroDocIde,NroDoc 
	,CantEnt1  = CASE WHEN COUNT(CCODEMP) = 1  then 1  else 0 end
	,CantEnt2  = CASE WHEN COUNT(CCODEMP) = 2  then 1  else 0 end
	,CantEnt3  = CASE WHEN COUNT(CCODEMP) = 3  then 1  else 0 end
	,CantEnt4  = case WHEN COUNT(CCODEMP) = 4  then 1  else 0 end
	,CantEnt5  = case WHEN COUNT(CCODEMP) = 5  then 1  else 0 end
	,CantEnt6  = case WHEN COUNT(CCODEMP) = 6  then 1  else 0 end
	,CantEnt7  = case WHEN COUNT(CCODEMP) = 7  then 1  else 0 end
	,CantEnt8  = case WHEN COUNT(CCODEMP) = 8  then 1  else 0 end
	,CantEnt9  = case WHEN COUNT(CCODEMP) = 9  then 1  else 0 end
	,CantEnt10 = case WHEN COUNT(CCODEMP) = 10 then 1  else 0 end
INTO #tab002
FROM #tab02
--WHERE cCodSBS = '0099724943' -- '0052559570'  -- '0091946971' -- '0036432705'
GROUP BY cCodOficin ,cCodSBS,cNroDocIde,NroDoc


CREATE NONCLUSTERED INDEX #tab002_cCodSbs ON #tab002 (cCodSbs)			
						

-- DROP TABLE #tab021

SELECT CodOficina = cCodOficin,	CantCliNoExc = COUNT(cCodSBS) 
	,CantEnt1  = SUM(CantEnt1),		CantEnt2 = SUM(CantEnt2),		CantEnt3 =  SUM(CantEnt3)
	,CantEnt4  = SUM(CantEnt4),	    CantEnt5 = SUM(CantEnt5),		CantEnt6 =  SUM(CantEnt6)
	,CantEnt7  = SUM(CantEnt7), 		CantEnt8 = SUM(CantEnt8),	    CantEnt9 =  SUM(CantEnt9) ,CantEnt10 = SUM(CantEnt10)	 
INTO #tab021
FROM #tab002
GROUP BY cCodOficin


-- 05.1 -- ANTES DE AGREGAR CANTIDAD DE ENTIDADES
-- AGRUPANDO POR AGENCIA CLIENTES NO EXCLUSIVOS
			-- Drop table #tab021
--06
-- DROP TABLE #FINAL
		
SELECT A.CodOficina, Oficina = O.cDesOficin, A.CantCliExc, B.CantCliNoExc
	,TotalClientes = A.CantCliExc + B.CantCliNoExc
	,CantEnt1 = A.CantEnt1 + B.CantEnt1,	CantEnt2 = A.CantEnt2 + B.CantEnt2
	,CantEnt3 = A.CantEnt3 + B.CantEnt3,	CantEnt4 = A.CantEnt4 + B.CantEnt4
	,CantEnt5 = A.CantEnt5 + B.CantEnt5,	CantEnt6 = A.CantEnt6 + B.CantEnt6
	,CantEnt7 = A.CantEnt7 + B.CantEnt7,	CantEnt8 = A.CantEnt8 + B.CantEnt8
	,CantEnt9 = A.CantEnt9 + B.CantEnt9,	CantEnt10 = A.CantEnt10 + B.CantEnt10
INTO #FINAL		-- DROP TABLE #FINAL
FROM #tab011 A 
	LEFT JOIN #tab021 B
		ON B.CodOficina = A.CodOficina
	INNER JOIN [HYO00402\HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GENTOficinas] O 
		ON O.cCodOficin = A.CodOficina and O.lConEstado = '1'	
		
					
-- SELECT * FROM #FINAL ORDER BY CodOficina


SELECT A.*, 					
	CE  = (Select COUNT(DISTINCT (CCODSBS)) from #CliExc),   
	CNE = (Select COUNT(DISTINCT (CCODSBS)) from #ClieNoExc),
	TC  = (Select COUNT (DISTINCT CCODSBS) from #codsbs)
FROM #FINAL A		
ORDER BY A.CodOficina

/*
	212325
	SELECT * FROM #CliExc
	SELECT * FROM #ClieNoExc

				Select * from #codsbs
*/


--			-- DROP TABLE #CANTENT
--			SELECT * INTO #CANTENT FROM (	
--					SELECT DISTINCT A.CCODSBS, B.NroDoc
--						,A.CCODEMP --, C.cCodOficin --, Oficina = O.cDesOficin
--						-- , CantEnt = count(distinct A.CCODEMP)
--						 -- A.CCODSBS , A.CCODEMP
--					--FROM CRICMACHYO_DIARIO.dbo.URIRCCSAL A
--					FROM URIRCCSAL808 A
--					--FROM URIRCCSAL808_SET15 A
--					--FROM URIRCCSAL808_JUN15 A
--					--FROM URIRCCSAL808_MAR15 A
--					--FROM URIRCCSAL808_DIC14 A
--					--FROM URIRCCSAL808_SET14 A
--					--FROM URIRCCSAL808_JUN14 A
--					--FROM URIRCCSAL808_MAR14 A
--						INNER JOIN #codsbs B
--							ON A.CCODSBS = B.CCODSBS
--						/*
--						INNER JOIN [HYO00410].SOFCMACHYO_RIESGOS.dbo.URIMdetcartera C
--							ON C.cNroDocIde COLLATE SQL_Latin1_General_CP1_CI_AS = B.NroDoc						
--						INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201509.dbo.[GENTOficinas] O 
--							ON O.cCodOficin = C.cCodOficin and O.lConEstado = '1'					
--						*/
--					WHERE LEFT(A.Cctacon, 4) 
--							IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426')			
--						AND A.CCODSBS IN (Select CCODSBS from #codsbs)
--						-- AND C.CCODFECMES = '201509'			
--						-- AND C.CCODESTADO <> 'K'	
--					-- ORDER BY A.CCODSBS
--					) AS TMP
					
--		/*	 
--			SELECT * FROM #CANTENT	
--			WHERE CCODSBS IN ('0052559570','0099724943')
--			ORDER BY CCODSBS		
--			-- (353,115 row(s) affected)

--			SELECT 				 
--				 *
--				 --DISTINCT 
--				 --A.cNroDocIde  ,A.cCodOficin 				 
--			FROM [HYO00410].SOFCMACHYO_RIESGOS.dbo.URIMdetcartera A				
--			WHERE A.CCODFECMES = '201509'			
--				AND A.CCODESTADO <> 'K'	
--				AND A.cNroDocIde = '42387436'

--		*/

--		-- DROP TABLE #CANTENT01
--		SELECT * INTO #CANTENT01 FROM ( 
--				SELECT DISTINCT
--					A.CCODSBS, A.NroDoc, A.CCODEMP , C.cCodOficin
--				FROM #CANTENT A	 
--					INNER JOIN [HYO00410].SOFCMACHYO_RIESGOS.dbo.URIMdetcartera C
--						ON C.cNroDocIde COLLATE SQL_Latin1_General_CP1_CI_AS = A.NroDoc	
--				WHERE C.CCODFECMES = '201510'			
--					  AND C.CCODESTADO <> 'K'	
--					  --AND A.NroDoc = '20593009'
--				--ORDER BY A.CCODSBS
--				) AS TMP

--			/*
			
--				SELECT * FROM #CANTENT01
--				ORDER BY CCODSBS
--					-- (354,545 row(s) affected)
--			*/

--			-- DROP TABLE #CANTENT001
--			SELECT * INTO #CANTENT001 FROM (
--					SELECT 
--						cCodOficin ,CCODSBS,NroDoc
--						,CantEnt1  = case when COUNT(CCODEMP) = 1  then 1  else 0 end				
--						,CantEnt2  = case when COUNT(CCODEMP) = 2  then 1  else 0 end
--						,CantEnt3  = case when COUNT(CCODEMP) = 3  then 1  else 0 end
--						,CantEnt4  = case when COUNT(CCODEMP) = 4  then 1  else 0 end
--						,CantEnt5  = case when COUNT(CCODEMP) = 5  then 1  else 0 end
--						,CantEnt6  = case when COUNT(CCODEMP) = 6  then 1  else 0 end
--						,CantEnt7  = case when COUNT(CCODEMP) = 7  then 1  else 0 end
--						,CantEnt8  = case when COUNT(CCODEMP) = 8  then 1  else 0 end
--						,CantEnt9  = case when COUNT(CCODEMP) = 9  then 1  else 0 end
--						,CantEnt10 = case when COUNT(CCODEMP) = 10 then 1  else 0 end
--						--,CantEnt11 = case when COUNT(CCODEMP) = 11 then 1  else 0 end
--						--,CantEnt12 = case when COUNT(CCODEMP) = 12 then 1  else 0 end
--						--,CantEnt13 = case when COUNT(CCODEMP) = 13 then 1  else 0 end
--						--,CantEnt14 = case when COUNT(CCODEMP) = 14 then 1  else 0 end
--						--,CantEnt15 = case when COUNT(CCODEMP) = 15 then 1  else 0 end
--					FROM #CANTENT01			
--					GROUP BY cCodOficin ,CCODSBS,NroDoc
--					--ORDER BY cCodOficin ,CCODSBS,NroDoc
--					) AS TMP

--			-- SELECT * FROM #CANTENT001
--				-- (204,030 row(s) affected) -- SIN CON EXCLUSIVOS Y NO EXCLUISIVOS	
		
--			SELECT cCodOficin,CantTotalCliente1 = COUNT(CCODSBS), CantTotalCliente2 = count(NroDoc)
--				 ,CantEnt1  = SUM(CantEnt1),		CantEnt2 = SUM(CantEnt2),		CantEnt3 =  SUM(CantEnt3)
--				 ,CantEnt4  = SUM(CantEnt4),	    CantEnt5 = SUM(CantEnt5),		CantEnt6 =  SUM(CantEnt6)
--				 ,CantEnt7  = SUM(CantEnt7), 		CantEnt8 = SUM(CantEnt8),	    CantEnt9 =  SUM(CantEnt9)
--				 ,CantEnt10 = SUM(CantEnt10)		
--				 /*
--				 ,CantEnt11 = SUM(CantEnt11),		CantEnt12 = SUM(CantEnt12)	 		
--				 ,CantEnt13 = SUM(CantEnt13),		CantEnt14 = SUM(CantEnt14),		CantEnt15 = SUM(CantEnt15)	 		
--				 */
--			FROM #CANTENT001
--			GROUP BY cCodOficin
--			ORDER BY cCodOficin

			
--			SELECT CantTotalCliente1 = COUNT(CCODSBS), CantTotalCliente2 = count(NroDoc)
--				 ,CantEnt1  = SUM(CantEnt1),		CantEnt2 = SUM(CantEnt2),		CantEnt3 =  SUM(CantEnt3)
--				 ,CantEnt4  = SUM(CantEnt4),	    CantEnt5 = SUM(CantEnt5),		CantEnt6 =  SUM(CantEnt6)
--				 ,CantEnt7  = SUM(CantEnt7), 		CantEnt8 = SUM(CantEnt8),	    CantEnt9 =  SUM(CantEnt9)
--				 ,CantEnt10 = SUM(CantEnt10)	 
--			FROM #CANTENT001

--		--TOTAL POR NUMERO DE ENTIDAD 

--			-- SELECT * FROM #CANTENT	

--			SELECT * INTO #CANTENTXX1 FROM (
--					SELECT 
--						CCODSBS,NroDoc
--						,CantEnt1  = case when COUNT(CCODEMP) = 1  then 1  else 0 end				
--						,CantEnt2  = case when COUNT(CCODEMP) = 2  then 1  else 0 end
--						,CantEnt3  = case when COUNT(CCODEMP) = 3  then 1  else 0 end
--						,CantEnt4  = case when COUNT(CCODEMP) = 4  then 1  else 0 end
--						,CantEnt5  = case when COUNT(CCODEMP) = 5  then 1  else 0 end
--						,CantEnt6  = case when COUNT(CCODEMP) = 6  then 1  else 0 end
--						,CantEnt7  = case when COUNT(CCODEMP) = 7  then 1  else 0 end
--						,CantEnt8  = case when COUNT(CCODEMP) = 8  then 1  else 0 end
--						,CantEnt9  = case when COUNT(CCODEMP) = 9  then 1  else 0 end
--						,CantEnt10 = case when COUNT(CCODEMP) = 10 then 1  else 0 end				
--					FROM #CANTENT			
--					GROUP BY CCODSBS,NroDoc
--					--ORDER BY cCodOficin ,CCODSBS,NroDoc
--					) AS TMP

--			-- SELECT * FROM #CANTENTXX1		
--				-- (203,301 row(s) affected)	 -- CON EXCLUSIVOS Y NO EXCLUISIVOS	
		
--			SELECT CantTotalCliente1 = COUNT(CCODSBS), CantTotalCliente2 = count(NroDoc)
--				 ,CantEnt1  = SUM(CantEnt1),		CantEnt2 = SUM(CantEnt2),		CantEnt3 =  SUM(CantEnt3)
--				 ,CantEnt4  = SUM(CantEnt4),	    CantEnt5 = SUM(CantEnt5),		CantEnt6 =  SUM(CantEnt6)
--				 ,CantEnt7  = SUM(CantEnt7), 		CantEnt8 = SUM(CantEnt8),	    CantEnt9 =  SUM(CantEnt9)
--				 ,CantEnt10 = SUM(CantEnt10)						
--			FROM #CANTENTXX1	

--			---------------------------------------------------------------------------------------

--			Select count(CCODSBS) from #codsbs
--			-- 207,609	 -- OCT 2015
--			-- 203,301   -- SEP 2015
--			-- 196,986   -- JUN 2015
--			-- 188,526   -- MAR 2015
--			-- 185,570   -- DIC 2014
--			-- 179,497   -- SET 2014
--			-- 175,319   -- JUN 2014
--			-- 170,705   -- MAR 2014
		
--			Select * from #codsbs
			
--			Select * from #tab011 --Totales
--			Select * from #tab021 --Totales
			
--			Select * from #CliExc    --Detalle		
--			Select * from #ClieNoExc --Detalle      				
				
--	/*
--			Select CCODSBS, count(CCODSBS) from #ClieNoExc  group by CCODSBS having count(CCODSBS) > 1
--			Order By count(CCODSBS) desc

--			Select * from #tab01  --Detalle				-- (106,582 row(s) affected)
--			Select * from #tab02  order by cNroDocIde	--	Detalle			-- ( 97,448 row(s) affected)

--			Select cNroDocIde, count(cNroDocIde) from #tab02  group by cNroDocIde having count(cNroDocIde)>1
--			Order By count(cNroDocIde) desc

--			Select * From #tab02 Where CCODSBS = '0069809901'

		
--			Select top 5 * From URIRCCMAE808_SET15 B 
		
--			Select A.* 
--				-- , B.*
--				, C.*
--			From URIRCCSAL808_SET15 A 
--				/*
--				INNER JOIN #tab01 B
--					ON B.CCODSBS = A.CCODSBS
--				*/
--				inner JOIN #tab02 C
--					ON C.CCODSBS = A.CCODSBS				
--			Where LEFT(A.Cctacon, 4) 
--					IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426')															
--					AND A.CCODSBS = '0069809901' 		

--			Select * --top 5 * 
--			FROM [HYO00410].SOFCMACHYO_RIESGOS.dbo.URIMdetcartera 
--			where cNroDocIde = '41261728'

--			Select * from #FINAL

--	*/

----07 ELIMINANDO
	
--		/*
			
			Drop table #codsbs
			Drop table #tab01
			Drop table #tab011
			Drop table #tab02	
			Drop table #tab021
			Drop table #CliExc
			Drop table #ClieNoExc
			Drop table #FINAL	
			Drop table #CANTENT01
			Drop table #CANTENTXX1
			Drop table #CANTENT
			Drop table #CANTENT001
			DROP TABLE #tab001
			DROP TABLE #tab021
			DROP TABLE #tab002
									


--			SELECT * FROM KPYTEstCreCon EC 

--			SELECT * --TOP 5 * 
--			FROM CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
--			WHERE CCODSBS = '0000029769' 

--		*/

		




