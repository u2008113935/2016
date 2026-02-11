
/*
	BUENAS TARDES, ESTIMADOS SRES. POR FAVOR SOLICITO LA DATA DE LOS CREDITOS NO MINORISTAS CON LA FECHA 
	INGRESADA DE LOS EEFF. VIGENTES. A LA ESPERA DE LO SOLICITADO, GRACIAS.

*/

CREATE TABLE #CLIMCtaEEFFCli (	 
nCodEEFFCli	INT,
cCodCliente	CHAR(12),
dFecCiePer	DATETIME,
dFecEEFF	DATETIME,
nCodIntCont	INT,
cConAudita	CHAR(1),
cOpeMonExt	CHAR(1),
nTipcamFij	NUMERIC(9),
cCodRegEEFF	CHAR(6),
dFecRegEEFF	DATETIME,
cCodModEEFF	CHAR(6),
dFecModEEFF	DATETIME,
dFecAudEEFF	DATETIME )
			
----------------------------fECHA EEFF-----------------------
DECLARE @codclie CHAR(12) --, @monpaggas money, @fechapag date							
				
DECLARE cEEFF01 CURSOR FOR

	SELECT DISTINCT CCODCLIENTE FROM CMACHYOCLI_MANIANA.dbo.CLIMCtaEEFFCli (NOLOCK)

OPEN cEEFF01
FETCH cEEFF01 INTO @codclie
WHILE (@@FETCH_STATUS=0)
BEGIN			
			  
	INSERT INTO #CLIMCtaEEFFCli 					
	SELECT nCodEEFFCli,cCodCliente,dFecCiePer=left(cast(dFecCiePer as date),10),
		   dFecEEFF = left(cast(dFecEEFF as date),10),nCodIntCont,cConAudita,
		   cOpeMonExt,nTipcamFij,cCodRegEEFF,
		   dFecRegEEFF= left(cast(dFecRegEEFF as date),10),
		   cCodModEEFF,dFecModEEFF = left(cast(dFecModEEFF as date),10),
		   dFecAudEEFF = left(cast(dFecAudEEFF as date),10)
	FROM CMACHYOCLI_MANIANA.dbo.CLIMCtaEEFFCli
	WHERE CCODCLIENTE = @codclie
			AND dFecEEFF IN (SELECT max(dFecEEFF) 
							 FROM CMACHYOCLI_MANIANA.dbo.CLIMCtaEEFFCli
							 WHERE CCODCLIENTE = @codclie)												
			
FETCH cEEFF01 INTO @codclie
END
CLOSE cEEFF01
DEALLOCATE cEEFF01
-------------------------------------------------------------------
				
SELECT nCodEEFFCli,cCodCliente,dFecCiePer=left(cast(dFecCiePer as date),10),
	   dFecEEFF = left(cast(dFecEEFF as date),10),nCodIntCont,cConAudita,
	   cOpeMonExt,nTipcamFij,cCodRegEEFF,
	   dFecRegEEFF= left(cast(dFecRegEEFF as date),10),
	   cCodModEEFF,dFecModEEFF = left(cast(dFecModEEFF as date),10),
	   dFecAudEEFF = left(cast(dFecAudEEFF as date),10)
INTO #tab01
FROM #CLIMCtaEEFFCli
--WHERE dFecEEFF > '2015-06-30' AND dFecEEFF <= '2015-12-31'
Order By dFecEEFF Desc

 							
SELECT	CodigoCliente = A.cCodCliente, C.cCodSBS,
		NombreCliente = isnull(C.cNomCliente,'SIN REGISTRO'),
		FechaCierrePeriodo = A.dFecCiePer, FechaEEFF = A.dFecEEFF,								
		CodAsesor = K.cCodUsuAna,NombreAsesor = isnull(B.cNomPerson,'SIN REGISTRO'),				
		CodOficin = B.cCodOficin, Oficina = O.cDesOficin,				
		CodigoCredito = K.cCodCtaCre,
		STC.cDesTipCre AS 'TipoCredito',
		STC.cDesSubTip AS 'SubTipoCredito',			 
		STC.cDesProCre AS 'ProductoCrediticio', 			 
		STC.cDesSubcRE AS 'SubProductoCrediticio',
		EstadoCredito =
			CASE K.cEstCreCon
				WHEN 'G' THEN 'CANCELADO' 
				ELSE D.cDesConCre
			END			
INTO #tab02
FROM #tab01 A				
	LEFT JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C  
		ON C.cCodCliente = A.cCodCliente				
	LEFT JOIN [GENMCRECLI] G
		ON G.cCodCliente = A.cCodCliente								
	LEFT JOIN [KPYMCRECONVEN] K
		ON K.cCodCtaCre = G.cCodCtaCre
	LEFT JOIN [sipmpersonal] B
		ON B.cCodPerson = K.cCodUsuAna		
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = K.cCodOficin				
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON K.cCodTipCre = STC.cCodTipCre AND K.cCodProduc = STC.cCodProduc 
			AND K.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'	
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = G.cCondicCon		
WHERE K.cCodTipCre in ('05','06','07','08','09','10','11','12') 				 
		AND K.cEstCreCon in ('F','H')	
				 --and A.cCodCliente = '107010643198'
ORDER BY A.dFecEEFF Desc

----------------------------------------------------------------------

SELECT A.CCODSBS, A.CAPEPAT, A.CAPEMAT, A.CAPECAS,A.CPRINOM,A.CSEGNOM,A.CNUDOCI, A.NCANENT
	  ,A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4, A.CCLAFIN
	  ,B.CCODEMP, B.CTIPCRE, B.CCTACON, B.NSALDOS, B.CCALEMP				
	  ,C.cCodIFI, C.cNomIFI	
INTO #sbs01
FROM [HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae A													
	INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.urirccsal B						
		ON A.CCODSBS = B.CCODSBS
	INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.URIRCCMIFI C						
		ON C.cCodIFI = B.cCodEmp and C.lConEstado = 1	
WHERE LEFT(B.Cctacon, 4) IN ('1411','1413', '1414','1415','1416','1421','1423','1424','1425','1426')					
	AND A.CCODSBS COLLATE SQL_Latin1_General_CP1_CI_AS
		IN (SELECT DISTINCT (cCodSBS) from #tab02 )					
	AND A.CCLAFIN = 0		


CREATE NONCLUSTERED INDEX #sbs01_CCODSBS_IXN ON #sbs01(CCODSBS)


Select * into #sbs02 
from 
(Select top 1 CCODSBS,NCANENT,NPORCAL0,NPORCAL1,NPORCAL2,NPORCAL3, NPORCAL4,CCLAFIN
 from #sbs01) as tmp
Delete from #sbs02			

-- DROP TABLE #sbs02

	--03 INSERTANDO UN SOLO CREDITO
	------------------------CURSOR SOLO UN CREDITO -----------------------------------
		Declare @CCODSBS char(10)			  		
			
			Declare cCursor01 CURSOR FOR	
			
			Select distinct CCODSBS from #sbs01 (NOLOCK) 					

			OPEN cCursor01
			FETCH cCursor01 into @CCODSBS
			WHILE (@@FETCH_STATUS=0)
			BEGIN	

			Insert Into #sbs02
				
				Select top 1 					
					CCODSBS,NCANENT,NPORCAL0,NPORCAL1,NPORCAL2,NPORCAL3, NPORCAL4,CCLAFIN
				from #sbs01
				where CCODSBS = @CCODSBS																			
				
			FETCH cCursor01 INTO @CCODSBS
			END
			CLOSE cCursor01
			DEALLOCATE cCursor01

-----------------------------------------------------------------------------
			
CREATE NONCLUSTERED INDEX #sbs02_CCODSBS_IXN ON #sbs02(CCODSBS)

SELECT  A.*, 
		CantEnt = ISNULL(B.NCANENT,0), 	
		CalificacionSBS = 	
		CASE B.CCLAFIN 
			WHEN '0' THEN 'NORMAL'
			WHEN '1' THEN 'CPP'
			WHEN '2' THEN 'DEFICIENTE'
			WHEN '3' THEN 'DUDOSO'
			WHEN '4' THEN 'PERDIDA'
			ELSE 'NO REGISTRA'
		END
FROM #tab02 A
	LEFT JOIN #sbs02 B
		ON A.cCodSbs = B.CCODSBS
		

----------------------------------------------------------------------

/*
	
	Drop table #tab01 
	DROP TABLE #tab02
	DROP TABLE #sbs01
	DROP TABLE #sbs02
	Drop table #CLIMCtaEEFFCli

*/

/*
SELECT * FROM [KPYTSUBTIPCRE] STC WHERE STC.lEstado = '1' ORDER BY cCodTipCre
Select top 5 * from [sipmpersonal]
select top 5 * FROM [KPYMCRECONVEN] C (NOLOCK)
select top 5 * FROM [GENMCRECLI] G 
	inner join [GENMCRECLI] B
		on A.cCodCliente = B.cCodCliente
	inner join [KPYMCRECONVEN] C
		on C.cCodCtaCre = B.cCodCtaCre

	-- 284 Dic 2015
	-- 

*/