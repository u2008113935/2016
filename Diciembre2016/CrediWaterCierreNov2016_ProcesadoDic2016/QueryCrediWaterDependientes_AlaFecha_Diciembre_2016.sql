
/*
	
	Registro de clientes con otorgamientos de destino de crédito WaterCredit, con los campos siguientes, 
	números de dependientes,y los exedentes netos de los ingresos familiares y empresariales.
	Incorporando dos campos al registro normal mensual, los cuales son: 
		* Cantidad pagada hasta la fecha 
		* Importe adeudado hasta la fecha

*/


SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-12-01')								
					

SELECT	Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, 
		NombreCliente = CLIM.cNomCliente, 
		FechaNacimiento = LEFT(CAST(P.dFecNacCli AS DATE),10), Edad = DATEDIFF(YEAR,P.dFecNacCli,GETDATE()),
		CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes
		,Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END 
		,TipoCambio = @nTipCambio
		,MontoDesembolsoSoles =	CASE cre.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
									END		
		,MontoDesembSolesInteres = 
		CASE cre.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes + CRE.nMonIntPro
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes + CRE.nMonIntPro * @nTipCambio
		END							
		,SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)				
		,SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END)
		,SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)
		,SaldoRefinanciado = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
										AND CRE.cCodRefina = 'S'
									THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)							
		
		,FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10) 
		,TipoMoneda			=
		CASE CRE.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
		END 	
		,EstadoCredito			=
		 CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END					
		,TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, SubProductoCredito = STC.cDesSubCre
		,Destino = DD.cDesTipDes, DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')
		,MontoProductoEcologico = X.nMonSolSubTipDes			
		,DetalleSubDestino = ISNULL(Y.cDesCorSubTipDes,'')		
		,TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr	
		,CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson 	
		,Oficina = O.cDesOficin	,Zona = ZON.cAbrZona, CodigoSolicitud = AA.cCodSolCre
		,NroBenef = AA.nNroBenCreYak , ZonaBenef = Z.cDesCorZon																															
		
INTO #curListWatCred

FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	LEFT JOIN CMACHYOCLI.dbo.CLIMPERNAT P				
		ON P.cCodCliente = CLIM.CCODCLIENTE 	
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
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 														
	INNER JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre														
	INNER JOIN KPYMSolicitud AA
		ON AA.cCodSolCre		=	CRE.cCodSolCre		       
	LEFT JOIN KPYDTipDesCre DET 						   
		ON DET.ccodsolcre = AA.ccodsolcre				             				
	LEFT JOIN KPYTTipDesCre DD				   
		ON DD.cCodTipDes	=   DET.cCodTipDes		
	
	
	LEFT JOIN KPYDSubTipDes X			   
			ON X.cCodSolCre = CRE.cCodSolCre AND X.lConEstado = 1
	LEFT JOIN KPYTSolSubTipDes Y			  
		ON Y.cCodSubTipDes = X.cCodSubTipDes AND Y.cCodSolSubTipCre = X.cCodSolSubTipCre AND Y.lConEstado = 1
	LEFT JOIN KPYTZonCreYak Z
		ON Z.nCodZon = AA.nCodZonCreYak

WHERE CRE.cEstCreCon IN ('F','H')	
	AND DD.cDesTipDes LIKE '%CrediYaku%'																																		
	-- AND CLI.cCodCliente = '107014877129' -- '107013054578'
	-- AND CLIM.cNomCliente LIKE 'ANCO%ALDERET%EDWIN%'
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre


-- (1,133 row(s) affected)

-- DROP TABLE #curListWatCred

/*
	
	SELECT * FROM #curListWatCred 
	WHERE Anio = 2016 AND Mes = 11
	ORDER BY CodigoCliente
	
	--105
*/

SELECT	A.nNumEvaMes, A.cCodSolCre,		
		UN = B.nUtilidOpe - B.nObligaNeg, -- B.nOblNetNeg, 
		OI = B.nOtrIngUef, 
		OU = B.nTotOblFam,
		GF = B.nGasFamili,
		RUEF = (B.nUtilidOpe - B.nObligaNeg) +  B.nOtrIngUef - B.nTotOblFam - B.nGasFamili,
		NroDepen = ISNULL(C.nAspNroDep,0)
INTO #curEva01
FROM KpyDEvaSolici A	 
	LEFT JOIN KpydEpgEvaSol1 B
		ON B.nNumEvaMes = A.nNumEvaMes
	LEFT JOIN KpyMEvaSolMes c
		ON C.nNumEvaMes = A.nNumEvaMes	
WHERE A.cCodSolCre IN (SELECT CodigoSolicitud FROM #curListWatCred)
ORDER BY A.nNumEvaMes

-- SELECT * FROM #curEva01  WHERE RUEF IS NULL


DECLARE @nTipCambio01 MONEY				
SET @nTipCambio01 = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-12-01')	

SELECT  A.nNumEvaMes, A.cCodSolCre, A.RUEF, 
		Monto = 
		CASE B.cCodTipMon 
		WHEN 1 THEN B.nMonIngDeu
		WHEN 2 THEN B.nMonIngDeu * @nTipCambio01
		END, 
		B.cTipIngDeu
INTO #curConsumo00
FROM #curEva01 A
	INNER JOIN KpyDIngDeuInt B
		ON B.nNumEvaMes =  A.nNumEvaMes
WHERE A.RUEF IS NULL

/*
	DROP TABLE #curConsumo00

	SELECT * FROM #curConsumo00

*/

/*
DROP TABLE #curDeuda
DROP TABLE #curIngreso
*/

SELECT  nNumEvaMes,	cCodSolCre,	MontoIng = SUM(ISNULL(Monto,0)) 		
INTO #curIngreso
FROM #curConsumo00
WHERE cTipIngDeu = 'I'
GROUP BY nNumEvaMes, cCodSolCre
ORDER BY nNumEvaMes


SELECT  nNumEvaMes,	cCodSolCre,	MontoDeu = SUM(ISNULL(Monto,0)) 		
INTO #curDeuda
FROM #curConsumo00
WHERE cTipIngDeu = 'D'
GROUP BY nNumEvaMes, cCodSolCre
ORDER BY nNumEvaMes


SELECT  A.nNumEvaMes, A.cCodSolCre, A.MontoIng , MontoDeu =  ISNULL(B.MontoDeu,0),
		RUEF = A.MontoIng -  ISNULL(B.MontoDeu,0)
INTO #curConsumo01
FROM #curIngreso A
	LEFT JOIN #curDeuda B
		ON B.nNumEvaMes = A.nNumEvaMes
ORDER BY A.nNumEvaMes

/*
SELECT * FROM #curEva01 -- WHERE RUEF IS NOT NULL
SELECT * FROM #curConsumo01
*/

SELECT  A.nNumEvaMes, A.cCodSolCre, RUEF = ISNULL (A.RUEF, 0), ExcedenteNet = ISNULL(B.RUEF,0) ,A.NroDepen	
INTO #curEva02
FROM #curEva01 A
	LEFT JOIN #curConsumo01 B
		ON B.nNumEvaMes = A.nNumEvaMes
ORDER BY A.nNumEvaMes

/*

DROP TABLE #curEva02
SELECT * FROM #curListWatCred ORDER BY CodigoCliente
SELECT * FROM #curEva02

*/


/*
	
	Registro de clientes con otorgamientos de destino de crédito WaterCredit, con los campos siguientes, 
	números de dependientes,y los exedentes netos de los ingresos familiares y empresariales.
	Incorporando dos campos al registro normal mensual, los cuales son: 
		* Cantidad pagada hasta la fecha 
		* Importe adeudado hasta la fecha

*/

-----------------------------------------------------------------

SELECT  Anio = YEAR(B.dFecVenPag), Mes = MONTH (B.dFecVenPag), NombreMes = DATENAME(MONTH, B.dFecVenPag),
		A.cCodCtaCre, CodigoCliente = A.cCodCliente, 
		cCodPlaPag, cNumCuoPla,  		
		CapitalPagado = B.nMonCapPag, 
		InteresPagado = B.nMonIntPag, 
		MoraPagada = B.nMonMorPag, 
		GastoPagado = B.nMonGasPag,
		Cuotas = (B.nMonCapPag + B.nMonIntPag + B.nMonMorPag + B.nMonGasPag) ,			
		cCodEstCuo,  dFecVenPag,  dFecPagCuo,
		T.CodigoCredito 	
INTO #curPlanPagos00	-- DROP TABLE #curPlanPagos00
FROM GENMCRECLI  A  
	INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
		AND A.CCODULTPLA = B.CCODPLAPAG   		
	INNER JOIN #curListWatCred T
		ON T.CodigoCredito = A.CCODCTACRE
WHERE 
	--A.CCODCTACRE = '107051101001013856' AND	
	B.cCodEstPla <> 'X'
	AND B.cCodEstCuo = 'P'
	AND B.cCodClaCuo = 'NO'	
ORDER BY A.cCodCtaCre, B.cCodPlaPag , B.cNumCuoPla


-- 04

-- SELECT * FROM #curPlanPagos00


SELECT  cCodCtaCre, CuotasPagadas = MAX(CAST(cNumCuoPla AS NUMERIC(14,0))) , 
		PromedioCuotaPagada =  CAST( AVG (Cuotas) AS NUMERIC(14,2)) , 
		CapitalPagado = SUM(CapitalPagado) ,  InteresPagado = SUM(InteresPagado) , MoraPagada = SUM(MoraPagada) , 
		GastoPagado = SUM(GastoPagado)				
INTO #curPlanPagos01	-- DROP TABLE #curPlanPagos01
FROM #curPlanPagos00
GROUP BY cCodCtaCre

-- SELECT * FROM #curPlanPagos01

-----------------------------------------------------------------

SELECT  
	Anio, Mes,	NombreMes,	NroDocumento,	CodigoCliente,	NombreCliente,	FechaNacimiento,	Edad,	CodigoCredito,	
	MontoDesembolso,	Moneda,	TipoCambio,	MontoDesembolsoSoles,	MontoDesembSolesInteres,	SaldoCapital,	
	SaldoVencido,	SaldoJudicial,	SaldoRefinanciado,	FechaDesembolso,	TipoMoneda,	EstadoCredito,	
	TipoCredito,	ProductoCredito,	SubProductoCredito,	Destino,	DestinoCredito,	MontoProductoEcologico,	
	DetalleSubDestino,	TEM,	CuotasAprobadas,		
	CodigoAsesor,	NombreAsesor,	Oficina,	Zona,	
	CodigoSolicitud, B.RUEF, B.ExcedenteNet, B.NroDepen, 
	CuotasPagadas = ISNULL(C.CuotasPagadas,0), CapitalPagado = ISNULL(C.CapitalPagado,0), 
	InteresPagado = ISNULL(C.InteresPagado,0), MoraPagada = ISNULL(C.MoraPagada,0), 
	GastoPagado = ISNULL(C.GastoPagado,0) , NroBenef = ISNULL(A.NroBenef,0) , 
	ZonaBenef = ISNULL(A.ZonaBenef,'NO REGISTRA') 			
INTO #curListWatCred01
FROM #curListWatCred A
	LEFT JOIN #curEva02 B
		ON B.cCodSolCre = A.CodigoSolicitud      
	LEFT JOIN #curPlanPagos01 C  
		ON C.cCodCtaCre = A.CodigoCredito     
--WHERE Anio = 2016 AND Mes = 9           
ORDER BY FechaDesembolso


SELECT * 
FROM #curListWatCred01
--WHERE Anio = 2016 AND Mes = 10
ORDER BY FechaDesembolso


-- 512

/*
	
	DROP TABLE #curListWatCred01
	DROP TABLE #curListWatCred
	DROP TABLE #curIngreso
	DROP TABLE #curDeuda
	DROP TABLE #curConsumo01
	DROP TABLE #curConsumo00
	DROP TABLE #curEva01
	DROP TABLE #curEva02
	DROP TABLE #curPlanPagos00
	DROP TABLE #curPlanPagos01

*/

/*
SELECT A.* 
FROM #curConsumo01 A



SELECT *
       FROM KpyDIngDeuInt
       WHERE nNumEvaMes =  23620 



SELECT nCodDetCon, cNomDetCon,*
FROM KPYDDocEvaCon
WHERE lCodEstCon = 1

SELECT TOP 3 * FROM KpyDEvaSolici E
					--	ON E.cCodSolCre = SO.cCodSolCre
SELECT TOP 3 * FROM KpyDIngDeuInt I
					-- on I.nNumEvaMes = E.nNumEvaMes
SELECT TOP 3 * FROM KPYDDocEvaCon DE
					--	on DE.nCodDetCon = I.nCodDetCon 

--SP QUE LISTA INGRESOS Y DEUDAS
-- Kpy_IngDeuIntSol_SP   -- SP QUE LISTA 
       SELECT *
       FROM KpyDIngDeuInt
       WHERE nNumEvaMes =  23620  -- NUMERO DE EVALUACIÓN
       AND cTipIngDeu = 'I' -- I: INGRESO, D:DEUDA


SELECT TOP 2 * FROM KpyDGasEPGEva1
SELECT TOP 3 cCodSolCre,nNumEvaMes FROM KpyDEvaSolici -- WHERE nNumEvaMes = 
SELECT TOP 3 * FROM KpydEpgEvaSol1 C WHERE nNumEvaMes = '1078221'

			
SELECT TOP 3 cCodSolCre,nNumEvaMes,* FROM KpyDEvaSolici --WHERE cCodSolCre = 
SELECT TOP 3 * FROM KpydEpgEvaSol1 C


SELECT TOP 3 * FROM KpyMEvaSolMes
SELECT nNumEvaMes,cCodSolCre FROM KpyDEvaSolici WHERE cCodSolCre = '0070087277' 




SELECT  B.nNumEvaMes,A.cCodSolCre,B.nAspNroDep
FROM #curEvaCred A
	INNER JOIN KpyMEvaSolMes B
		ON B.nNumEvaMes = A.nNumEvaMes
ORDER BY B.nNumEvaMes

*/