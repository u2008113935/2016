

/*
	créditos desembolsados en el 2015 hasta marzo 2016.
	Asimismo se necesita el número de desembolsos dados según nivel de aprobación 
	(Jefe Regional, Sub Gerencia de Negocios, Gerencia de Créditos y Gerencia Mancomunada)
	
	Esto son los campos
	ZONA, AGENCIA, ASESOR, ESTADO SOLICITUD, ESTADO DEL CREDITO, CLIENTE, TIPO DE CREDITO, FECHA, MONTO, NIVEL DE APROBACION

*/

SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = 1 

SELECT  		
	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), Dia = DAY(CRE.DFECDESCRE)
	,NombreMes =DATENAME(MONTH, CRE.DFECDESCRE)	
	,CodigoCliente = CLI.cCodCliente, CodigoCredito = CRE.cCodCtaCre, CRE.cCodTipMon				
	,MontoDesemb = 				
			CASE cre.cCodTipMon
				WHEN '1' THEN CRE.nMonCapDes  
				WHEN '2' THEN CRE.nMonCapDes * @nTipCamb
			 END, 				 			 	 
	FechaDesembolso = left(cast(CRE.dFecDesCre as date),10),
	FechaCancelacion = isnull(left(cast(CRE.dFecCulCre as date),10),''),
	Estado = CRE.cEstCreCon , cCodModCre = 'KPY', CRE.cCodOficin, CodigoAsesor = CRE.cCodUsuAna,
	CRE.cCodTipCre, CRE.cCodProduc, CRE.cCodSubPro, CRE.cCodSolCre, CRE.cEstCreCon, CLI.cCondicCon
INTO #curTab01		--	DROP TABLE #curTab01
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre										
WHERE CRE.cEstCreCon IN ('F','H','G','I')					
	AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2015-01-01'
	--AND LEFT(cast(CRE.dFecDesCre as date),10) <= '2016-03-31'	
	--AND CLI.cCodCliente = '107012504683'			
	
-- (323,801 row(s) affected)

CREATE NONCLUSTERED INDEX #curTab01_CodigoCredito_IXN ON #curTab01 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curTab01_CodigoCliente_IXN ON #curTab01 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curTab01_cCodSolCre_IXN ON #curTab01 (cCodSolCre)


/*
	SELECT * FROM #curTab01	
	ORDER BY Anio,Mes, Dia

	SELECT NroDesembolso = COUNT(CodigoCredito)
	FROM #curTab01
	WHERE Anio = 2016 AND Mes = 3

	DROP TABLE #curTab01

*/

ALTER TABLE #curTab01
ADD nTipCambio MONEY, dFecTipCam CHAR(7)

--Drop column nTipCambio , dFecTipCam 
------------------------------------------------------

-- Drop table #tc
SELECT * INTO #tc FROM (
SELECT dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) >='2015-01'
	AND LEFT(CAST(dFecTipCam AS DATE),7) <='2016-04' 
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 
) AS tmp

/*
	SELECT * FROM #tc
	SELECT * FROM #curTab01
	ORDER BY Anio, Mes
*/
			

---------------------------------------------------------------------------------------------

DECLARE @ccodcred VARCHAR(18), @nTipCambio MONEY, @dFecTipCam CHAR(7), @fecdes CHAR(7)
--Set @ccodcred = '107007101005311781'			
DECLARE cTC11 CURSOR FOR	
	SELECT DISTINCT CodigoCredito FROM #curTab01 			
OPEN cTC11
FETCH cTC11 into @ccodcred
WHILE (@@FETCH_STATUS=0)
BEGIN	
						
	SET @fecdes = (SELECT RTRIM(left(cast(FechaDesembolso AS DATE),7)) 
					FROM #curTab01 	
					WHERE CodigoCredito = @ccodcred)			

	SET @nTipCambio = (SELECT RTRIM(nTipCambio) FROM #tc 
						WHERE dFecTipCam = @fecdes)

	SET @dFecTipCam = (SELECT RTRIM(dFecTipCam) FROM #tc 
						WHERE dFecTipCam = @fecdes)				
								
	UPDATE #curTab01
	SET nTipCambio = @nTipCambio, dFecTipCam = @dFecTipCam
	WHERE CodigoCredito = @ccodcred																	
				
FETCH cTC11 INTO @ccodcred
END
CLOSE cTC11
DEALLOCATE cTC11	
			
------------------------------------------------------------

--	SELECT * FROM #curTab01

SELECT	A.Anio, A.Mes, A.Dia ,A.NombreMes, A.CodigoCliente, A.CodigoCredito,
		A.cCodTipMon, A.MontoDesemb,  A.nTipCambio,	A.dFecTipCam,
		MontoDesembolsadoSoles =	
			CASE 
				WHEN A.cCodTipMon = '1' THEN A.MontoDesemb
				WHEN A.cCodTipMon = '2' THEN A.MontoDesemb * A.nTipCambio
			END,
		A.FechaDesembolso,	A.FechaCancelacion,	A.cCodModCre, A.cCodOficin, A.CodigoAsesor, A.cCodTipCre, A.cCodProduc,
		A.cCodSubPro, A.cCodSolCre, A.cEstCreCon, A.cCondicCon
INTO #curTab02		-- DROP TABLE #curTab02 
FROM #curTab01 A
ORDER BY A.Anio, A.Mes, A.Dia

-- (323,801 row(s) affected)

CREATE NONCLUSTERED INDEX #curTab02_CodigoCredito_IXN ON #curTab02 (CodigoCredito)
CREATE NONCLUSTERED INDEX #curTab02_CodigoCliente_IXN ON #curTab02 (CodigoCliente)
CREATE NONCLUSTERED INDEX #curTab02_cCodSolCre_IXN ON #curTab02 (cCodSolCre)

/*

	SELECT CodigoCredito, COUNT(CodigoCredito)
	FROM #curTab02
	GROUP BY  CodigoCredito
	HAVING COUNT(CodigoCredito) > 1
	ORDER BY COUNT(CodigoCredito) DESC

*/

-- 02 

SELECT	DISTINCT A.CodigoCliente, A.CodigoCredito, A.cCodSolCre, B.cCodUsuReg, B.cCodTipAct, B.cCodCarPer, A.cCodOficin
INTO #curAprobacion  -- DROP TABLE #curAprobacion
FROM #curTab02 A	
	INNER JOIN KPYDComAprCre B
		ON B.cCodSolCre = A.cCodSolCre
WHERE B.cCodOrdVot = 1 
	--AND A.CodigoCredito = '107015101001869433'	

-- (323,813 row(s) affected)

/*

	SELECT CodigoCredito, COUNT(CodigoCredito)
	FROM #curAprobacion
	GROUP BY  CodigoCredito
	HAVING COUNT(CodigoCredito) > 1
	ORDER BY COUNT(CodigoCredito) DESC

	SELECT * FROM #curAprobacion WHERE CodigoCredito = '107022101002468247'
	--'107053101000865822' -- '107015101001869433' --'107050101001109433' 
	--'107051101000886358' --'107044101001366316'

	SELECT * FROM KPYDComAprCre WHERE cCodSolCre = '0220032958'
	--'0530011326' -- '0150023241' --'0500015704' 
	--'0510012457' -- '0440016205' -- '0020108165'
	SELECT * FROM KPYDComAprCre WHERE cCodSolCre = '0020108165'

*/

SELECT  A.CodigoCliente, NombreCliente = C.cNomCliente,
		A.CodigoCredito, A.cCodSolCre, A.cCodUsuReg, UsuarioAprob = P.cNomPerson, 
		A.cCodOficin, Oficina = O.cDesOficin, 
		A.cCodTipAct, CodTipAct = ISNULL(T.cCodTipAct,'SNN'), Nivel = ISNULL(T.cDesTipAct,'SIN NIVEL'),
		A.cCodCarPer, CodGruPer = ISNULL(B.cCodGruPer,'SNC'), DescripcionCargo = ISNULL(B.cDesCarPer,'SIN CARGO')
INTO #curAprobacion01	-- drop table #curAprobacion01
FROM #curAprobacion A
	LEFT JOIN SIPTCARGOPER B
		ON B.cCodGruPer = A.cCodCarPer
	LEFT JOIN KPYTTipActa T
		ON T.cCodTipAct = A.cCodTipAct AND T.cCodOficin = A.cCodOficin AND T.lConEstado = 1
	INNER JOIN GENTOficinas O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'		
	INNER JOIN sipmpersonal P 
		ON P.cCodPerson = A.cCodUsuReg
	INNER JOIN CMACHYOCLI.dbo.CLIMCLIENTES C 
		ON C.cCodCliente = A.CodigoCliente

-- (323,813 row(s) affected)


CREATE NONCLUSTERED INDEX #curAprobacion01_CodigoCredito_IXN ON #curAprobacion01 (CodigoCredito)

-----------------------------------------------------------------------------------------------------------

/*
	SELECT * FROM #curAprobacion01
	SELECT * FROM #curTab02 A
*/

SELECT  A.Anio, A.Mes, A.Dia, A.NombreMes, A.CodigoCliente, B.NombreCliente, 
		A.CodigoCredito, 
		Moneda = CASE A.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END, 
		A.MontoDesemb, A.nTipCambio, A.dFecTipCam, A.MontoDesembolsadoSoles, A.FechaDesembolso, A.FechaCancelacion, 
		-- A.cCodTipCre, A.cCodProduc, A.cCodSubPro, 
		TipoCredito = P.cDesTipCre, SubTipoCredito = P.cDesSubTip, ProductoCrediticio = P.cDesProCre, 
		SubProductoCrediticio = P.cDesSubcRE,
		-- A.cEstCreCon, A.cCondicCon,  
		EstadoCredito			=
		 CASE A.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END,		
		A.cCodSolCre, E.cDesCorta, 
		CodUsuAprob = B.cCodUsuReg, B.UsuarioAprob, B.CodTipAct, B.Nivel, B.CodGruPer, B.DescripcionCargo,
		A.CodigoAsesor, NombreAsesor = PE.cNomPerson,
		CodOficina = B.cCodOficin, B.Oficina, Zona = ZON.cAbrZona
FROM #curTab02 A
	LEFT JOIN #curAprobacion01 B
		ON B.CodigoCredito = A.CodigoCredito
	LEFT JOIN KPYMSolicitud S
		ON S.cCodSolCre = A.cCodSolCre
	INNER JOIN KPYTEstSolCre E 
		ON E.cCodEstSol = S.cCodEstSol
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = B.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] PE 
		ON PE.cCodPerson = A.CodigoAsesor
ORDER BY A.Anio, A.Mes, A.Dia

-- (323,813 row(s) affected)

/*
		DROP TABLE #curAprobacion01
		DROP TABLE #curAprobacion
		DROP TABLE #curTab02
		DROP TABLE #curTab01
		DROP TABLE #tc		
*/

/*
SELECT cCodEstSol,* FROM KPYMSolicitud WHERE cCodSolCre = '0810002540'

SELECT * FROM KPYTEstSolCre

---------------------------------------------------------------------------------------------------------------

SELECT * FROM KPYTTipActa WHERE	lConEstado = 1	-- cCodTipAct = 'N07'

SELECT * FROM SIPTCARGOPER B
WHERE B.cCodGruPer IN (SELECT cCodCarPer FROM KPYDComAprCre 
						WHERE cCodCarPer IS NOT NULL OR cCodCarPer != '' OR cCodCarPer != ' '
						GROUP BY cCodCarPer)

SELECT cCodCarPer FROM KPYDComAprCre 
WHERE cCodCarPer IS NOT NULL OR cCodCarPer != '' OR cCodCarPer != ' '
GROUP BY cCodCarPer

SELECT cCodUsuReg,* FROM KPYDComAprCre WHERE cCodSolCre = '0020108165'

*/


