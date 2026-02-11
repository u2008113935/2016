		-- DROP TABLE #TMP_CREMICRO

		--CLIENTES DESERTORES creditos microempresa : #TMP_CREMICRO

SET LANGUAGE spanish;
	--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam as date),10) ='2016-03-01')


SELECT 
	--Datos del Cliente
	Anio =	YEAR(CRE.DFECDESCRE) , Mes =	MONTH (CRE.DFECDESCRE) , NombreMes 	=	DATENAME(MONTH, CRE.DFECDESCRE)
	,CodSBS = CLIM.cCodSbs ,NroDocumento1 = ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri)  ,CodigoCliente = CLI.cCodCliente  
	,NombreCliente = CLIM.cNomCliente 	,DireccionCliente = C.cDirCliente  ,DireccionReferenciaCliente = ISNULL(C.cDirCliRef,'') 
	,DepartamentoCliente = DEP.cNomDepart ,ProvinciaCliente = pro.cNomProvin ,DistritoCliente = dis.cNomDistri 
	,NroTelefonoPersonal = ISNULL(CLIM.cNroTelPer,'')	
	,CodigoCredito = CRE.cCodCtaCre ,FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10) 
	,FechaCulminacion = LEFT(CAST(CRE.dFecCulCre AS DATE),10)	,MontoDesembolso = CRE.nMonCapDes  
	,Moneda = 
		CASE CRE.cCodTipMon 
		 WHEN '1' THEN 'SOLES'
		 WHEN '2' THEN 'DOLARES'
		END 
	,CapitalPagado = CRE.nMonCapPag 	
	,SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
							THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
								* CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ELSE 1 END
							ELSE 0 END)		
	,SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
							THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
							THEN @nTipCambio ElSE 1 END
							ELSE 0 END)
	,SaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
								* CASE WHEN CRE.cCodTipMon = '2'
							THEN @nTipCambio ELSE 1 END
							ELSE 0 END)
	,EstadoCredito = EC.cDescriEst ,CRE.cCodTipCre ,TipoCredito = STC.cDesTipCre ,SubTipoCredito = STC.cDesSubTip
	,CRE.cCodProduc ,ProductoCrediticio = STC.cDesProCre  
	,CRE.cCodSubPro	 ,SubProductoCrediticio = STC.cDesSubcRE ,NombreOficina = O.cDesOficin
	,O.cCodOficin ,ZON.nCodZona, ZON.cDesZona	,CodigoAsesor = CRE.cCodUsuAna ,NombreAsesor = SP.cNomPerson 
INTO #curTmpCreMicro	
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
			INNER JOIN [GENMCRECLI] CLI 
					ON CLI.cCodCtaCre = CRE.cCodCtaCre			
			INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
					ON CLIM.cCodCliente = CLI.cCodCliente	
			inner JOIN [sipmpersonal] SP 
					ON SP.cCodPerson = CRE.cCodUsuAna			
			INNER JOIN [KPYTSUBTIPCRE] STC
				ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
				AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
			INNER JOIN KPYTEstCreCon EC 
					ON EC.cEstCreCon = CRE.cEstCreCon	
			--UBIGEO DEL CLIENTE
			LEFT JOIN CMACHYOCLI_MANIANA.DBO.[CLIMDirecc] C
					ON CLI.cCodCliente = C.cCodCliente AND C.bDirPredet = 1	 
			INNER JOIN [GenTDepartame] dep
					ON DEP.cCodDepart = C.cCodDepart
			INNER JOIN [GentProvincia] pro
					ON pro.cCodProvin = C.cCodProvin and pro.cCodDepart = C.cCodDepart 
			INNER JOIN [GentDistrito] dis
					ON dis.cCodDistri = C.cCodDistri and DIS.cCodProvin = C.cCodProvin 
					and dis.cCodDepart = C.cCodDepart			
			INNER JOIN [GENTOficinas] O 
				ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
			INNER JOIN [Gentofizonas] GOZ
				ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
			INNER JOIN [GentZonas] ZON
				ON ZON.nCodZona = GOZ.nCodZona					
WHERE CRE.cEstCreCon = 'G' 	 AND ZON.nCodZona IN  ('2','6') AND YEAR(CRE.DFECDESCRE) = '2014' 	  			  			  

-- DROP TABLE #curTmpCreMicro	

-- (958,008 row(s) affected)
--*********************************INDEXANDO****************************************************
CREATE NONCLUSTERED INDEX #curTmpCreMicro_CodigoCliente_IXN ON #curTmpCreMicro(CodigoCliente)
CREATE NONCLUSTERED INDEX #curTmpCreMicro_CodSBS_IXN ON #curTmpCreMicro(CodSBS)
CREATE NONCLUSTERED INDEX #curTmpCreMicro_CodigoCredito_IXN ON #curTmpCreMicro(CodigoCredito)
--------------------****************************************************************************

/*
	Select *
	FROM #curTmpCreMicro
	
*/

--01 OBTENIENDO EL ULTIMO CREDITO CANCELADO
SELECT * INTO #CREMICRO FROM  ( SELECT TOP 1 * FROM #curTmpCreMicro) AS Tmp01

--SELECT * FROM #CREMICRO 
DELETE FROM #CREMICRO
-- Drop table #CREMICRO

-----------OBTENIENDO EL ULTIMO CREDITO CANCELADO-----------
			--CURSOR #TMP_CREMICRO
DECLARE @codcli VARCHAR(16), @codcred VARCHAR(18)
DECLARE cCremicro CURSOR FOR
	SELECT DISTINCT CodigoCliente FROM #curTmpCreMicro 
OPEN cCremicro
FETCH cCremicro INTO @codcli
WHILE (@@FETCH_STATUS=0)
BEGIN

	INSERT INTO #CREMICRO 
	SELECT 	* FROM  #curTmpCreMicro 
	WHERE CodigoCliente = @codcli 
		AND FechaDesembolso = ( SELECT MAX(FechaDesembolso) FROM #curTmpCreMicro  
								WHERE CodigoCliente = @codcli ) 

FETCH cCremicro INTO @codcli
END
CLOSE cCremicro
DEALLOCATE cCremicro

--*********************************INDEXANDO*****************************************

/*
	SELECT * FROM #curTmpCreMicro
	SELECT * FROM #CREMICRO
*/

CREATE NONCLUSTERED INDEX #CREMICRO_CodigoCliente_IXN ON #CREMICRO(CodigoCliente)
CREATE NONCLUSTERED INDEX #CREMICRO_CodSBS_IXN ON #CREMICRO(CodSBS)
CREATE NONCLUSTERED INDEX #CREMICRO_CodigoCredito_IXN ON #CREMICRO(CodigoCredito)

--------------------*****************************************************************
/*
	Select NOMBRE_AGENCIA, cCodOficin
	from #CREMICRO
	group by NOMBRE_AGENCIA, cCodOficin
*/

--02 SOLO CANCELADOS
SELECT * INTO #CREMICROCANC FROM  ( SELECT TOP 1 * FROM #CREMICRO) AS Tmp02
--SELECT * FROM #CREMICROCANC
DELETE FROM #CREMICROCANC
-- Drop table #CREMICROCANC

-------SOLO CANCELADOS---------
--CURSOR #TMP_CREMICRO
Declare @codcli1 varchar(16)
Declare cCremicroCan CURSOR FOR
	SELECT CodigoCliente FROM #CREMICRO 
OPEN cCremicroCan
FETCH cCremicroCan into @codcli1
WHILE (@@FETCH_STATUS=0)
BEGIN
				
	IF NOT EXISTS 
		(SELECT EC.cDescriEst --,CRE.cEstCreCon, CLI.cCodCliente, CRE.cCodCtaCre
		 FROM [KPYMCRECONVEN] CRE 
			INNER JOIN [GENMCRECLI] CLI 
				ON CLI.cCodCtaCre = CRE.cCodCtaCre
			INNER JOIN KPYTEstCreCon EC 
				ON EC.cEstCreCon = CRE.cEstCreCon
	     WHERE CLI.cCodCliente = @codcli1 AND CRE.cEstCreCon in  ('F','H','I','E'))
	
	BEGIN 
		INSERT INTO #CREMICROCANC 			 					
		SELECT 	* FROM  #CREMICRO WHERE CodigoCliente = @codcli1 			
	END	 					

FETCH cCremicroCan INTO @codcli1
END
CLOSE cCremicroCan
DEALLOCATE cCremicroCan
-----------------------------------------------------------------------------------

--*********************************INDEXANDO************************************************
CREATE NONCLUSTERED INDEX #CREMICROCANC_CodigoCliente_IXN ON #CREMICROCANC(CodigoCliente)
CREATE NONCLUSTERED INDEX #CREMICROCANC_CodSBS_IXN ON #CREMICROCANC(CodSBS)
CREATE NONCLUSTERED INDEX #CREMICROCANC_CodigoCredito_IXN ON #CREMICROCANC(CodigoCredito)
	--------------------************************************************************************
			-- select * from #CREMICROCANC
--03 PROMEDIO DE DIAS DE ATRASO
ALTER TABLE #CREMICROCANC
ADD PromDiaAtr INT

--------------VERIFICANDO DUPLICADOS-------------------------------------------
	/*
			Select NOMBRE_AGENCIA, cCodOficin
			from #CREMICROCANC
			group by NOMBRE_AGENCIA, cCodOficin

			select * from #CREMICROCANC  

			Select CODIGO_CREDITO, COUNT(CODIGO_CREDITO) 
			from #CREMICROCANC
			GROUP BY CODIGO_CREDITO
			HAVING COUNT(CODIGO_CREDITO)>1

			select * from #CREMICROCANC
			WHERE CODIGO_CREDITO='107001021000007302'

			Select CODIGO_CLIENTE, COUNT(CODIGO_CLIENTE) 
			from #CREMICROCANC
			GROUP BY CODIGO_CLIENTE
			HAVING COUNT(CODIGO_CLIENTE)>1

			select * from #CREMICROCANC WHERE CODIGO_CLIENTE ='107010064833'
			------------------------------------------------------------------------------
			*/

SELECT * into #CREMICROCANCX from (Select TOP 1 * from #CREMICROCANC) AS tmp
DELETE FROM #CREMICROCANCX

-- Select * from #CREMICROCANCX
-- Drop table #CREMICROCANCX

-----------CURSOR REGISTROS UNICOS----------------------------------------
Declare @ccodcredxx varchar(18)
--Set @ccodcredxx='107001021000007302'
			
Declare cRegUnicos CURSOR FOR	
SELECT distinct CodigoCredito FROM #CREMICROCANC (NOLOCK) 
				
OPEN cRegUnicos
FETCH cRegUnicos into @ccodcredxx
WHILE (@@FETCH_STATUS=0)
BEGIN
			
	INSERT INTO #CREMICROCANCX
	SELECT distinct * FROM #CREMICROCANC (NOLOCK) 
	WHERE CodigoCredito = @ccodcredxx				
			
FETCH cRegUnicos INTO @ccodcredxx
END
CLOSE cRegUnicos
DEALLOCATE cRegUnicos

------------------------------------------------------------------------------
			/*
					Select CODIGO_CREDITO, COUNT(CODIGO_CREDITO) 
					from #CREMICROCANCX
					GROUP BY CODIGO_CREDITO
					HAVING COUNT(CODIGO_CREDITO)>1

					select * from #CREMICROCANCX
					WHERE CODIGO_CREDITO='107001021000007302'

					Select CODIGO_CLIENTE, COUNT(CODIGO_CLIENTE) 
					from #CREMICROCANCX
					GROUP BY CODIGO_CLIENTE
					HAVING COUNT(CODIGO_CLIENTE)>1

					Select * from #CREMICROCANCX WHERE CODIGO_CLIENTE ='107010064833'
			*/
--*********************************INDEXANDO*****************************************
-- SELECT * FROM #CREMICROCANCX

CREATE NONCLUSTERED INDEX #CREMICROCANCX_CodigoCliente_IXN ON #CREMICROCANCX(CodigoCliente)
CREATE NONCLUSTERED INDEX #CREMICROCANCX_CodSBS_IXN ON #CREMICROCANCX(CodSBS)
CREATE NONCLUSTERED INDEX #CREMICROCANCX_CodigoCredito_IXN ON #CREMICROCANCX(CodigoCredito)
--------------------*****************************************************************

--	SELECT * FROM #CREMICROCANCX 

----------UPDATE DIAS NEGATIVOS----------------------------------------------------

ALTER TABLE #CREMICROCANCX
ALTER COLUMN PromDiaAtr NUMERIC (10,2)						

ALTER TABLE #CREMICROCANCX
ADD Sec INT	

--	SELECT * FROM #CREMICROCANCX ORDER BY SEC
						
-----------------INSERTANDO LA SECUENCIA---------------------------------------------
DECLARE @total INT, @sec INT, @codcli CHAR(12)
		--Set @total = (Select count(*) FROM #tab02)
SET @sec =  1
		
DECLARE cSec CURSOR FOR	
	Select CodigoCliente from #CREMICROCANCX (NOLOCK) 	
	Order by CodigoCliente

OPEN cSec
FETCH cSec into @codcli
WHILE (@@FETCH_STATUS=0)
BEGIN	
					
--While (@sec < @total)
--Begin
	UPDATE #CREMICROCANCX
	SET Sec = @sec		
	WHERE CodigoCliente = @codcli

	Set @sec =  @sec + 1
					--End
FETCH cSec INTO @codcli
END
CLOSE cSec
DEALLOCATE cSec		

--------------------------------------------------------------------------------------------

-- SELECT * FROM #CREMICROCANCX

----------------CRUCE CON PLAN PAGOS---------------------------------------------
-- DROP TABLE #CREMICROCANCXX

SELECT  A.* ,PcCodCtaCre = B.cCodCtaCre, B.cNumCuoPla, B.NDIAVENCUO, B.cCodPlaPag , 
		dFecPagCuo = LEFT(CAST(B.dFecPagCuo AS DATE),10)
INTO #CREMICROCANCXX
FROM #CREMICROCANCX A
	INNER JOIN [KPYDPLANPAGCRE] B
		ON A.CodigoCredito = B.cCodCtaCre
GROUP BY B.cCodCtaCre,B.cNumCuoPla,B.NDIAVENCUO, B.cCodPlaPag ,B.dFecPagCuo
		,A.Anio, A.Mes, A.NombreMes
		,A.CodSBS, A.NroDocumento1, A.CodigoCliente, A.NombreCliente	
		,A.DireccionCliente, A.DireccionReferenciaCliente, A.DepartamentoCliente
		,A.ProvinciaCliente, A.DistritoCliente, A.NroTelefonoPersonal
		,A.CodigoCredito, A.FechaDesembolso, A.FechaCulminacion
		,A.MontoDesembolso, A.Moneda, A.CapitalPagado, A.SaldoCapital, A.SaldoVencido, A.SaldoJud
		,A.EstadoCredito, A.cCodTipCre, A.TipoCredito
		,A.SubTipoCredito, A.cCodProduc, A.ProductoCrediticio, A.cCodSubPro
		,A.SubProductoCrediticio, A.NombreOficina, A.cCodOficin, A.nCodZona
		,A.cDesZona, A.CodigoAsesor, A.NombreAsesor, A.PromDiaAtr, A.Sec
HAVING B.cCodPlaPag  = MAX (B.cCodPlaPag)			
									
/*
ALTER TABLE #CREMICROCANCXX
ALTER COLUMN NDIAVENCUO NUMERIC (10,2)
*/

--*****************************INDEXANDO****************************************************
CREATE NONCLUSTERED INDEX #CREMICROCANCXX_CodigoCliente_IXN ON #CREMICROCANCXX(CodigoCliente)
CREATE NONCLUSTERED INDEX #CREMICROCANCXX_CodigoCredito_IXN ON #CREMICROCANCXX(CodigoCredito)			
CREATE NONCLUSTERED INDEX #CREMICROCANCXX_Sec_IXN ON #CREMICROCANCXX(Sec)		
CREATE NONCLUSTERED INDEX #CREMICROCANCXX_NDIAVENCUO_IXN ON #CREMICROCANCXX(NDIAVENCUO)	
--------------------*************************************************************************

--SELECT * FROM #CREMICROCANCXX

------------ACTUALIZANDO LOS NEGATIVOS A 0-------------------------------------------
UPDATE #CREMICROCANCXX
SET NDIAVENCUO = 0
WHERE NDIAVENCUO < 0

/*
SELECT *
FROM #CREMICROCANCXX


SELECT DISTINCT NombreCliente, CodigoCredito
FROM #CREMICROCANCXX
WHERE CodigoCredito = '107002101007888703'
ORDER BY CodigoCredito

-----------CURSOR PROMEDIO DE DIAS DE ATRASO----------------------------------------

DECLARE @ccodcred VARCHAR(18), @promdiaatr NUMERIC (10, 0), @nCuotas NUMERIC(14,4), @nSumDias NUMERIC(14,4)
SET @ccodcred = '107002101007888703' --'107002101004081581'

-- MAL	:	'107001011000020806', '107001011000069005', 
-- REG	:	'107108101000007140', '107108101000000828'
-- BIE  :   '107002101007862034', '107002101007862337'

--/*

SELECT * FROM KPYDPLANPAGCRE WHERE cCodCtaCre = @ccodcred 

SELECT MIN(cNumCuoPla) FROM KPYDPLANPAGCRE WHERE cCodCtaCre = @ccodcred AND cCodModPag = 'C'
SELECT MAX(cCodPlaPag) FROM #CREMICROCANCXX WHERE CodigoCredito = @ccodcred

--*/

SELECT cNumCuoPla,	NDIAVENCUO,	cCodPlaPag
INTO #curContar
FROM #CREMICROCANCXX 
WHERE CodigoCredito = @ccodcred AND cCodPlaPag = (SELECT MAX(cCodPlaPag) FROM #CREMICROCANCXX WHERE CodigoCredito = @ccodcred)
	AND cNumCuoPla <= (SELECT MIN(cNumCuoPla) FROM KPYDPLANPAGCRE WHERE cCodCtaCre = @ccodcred AND cCodModPag = 'C')
ORDER BY cNumCuoPla

--SELECT * FROM #curContar

SELECT @nCuotas = COUNT(DISTINCT cNumCuoPla)
FROM #curContar

SELECT @nSumDias = SUM(NDIAVENCUO)
FROM #curContar

SET @promdiaatr = ROUND((@nSumDias / @nCuotas),0)

SELECT @promdiaatr, @nSumDias, @nCuotas
 			
DROP TABLE #curContar


SELECT AVG(P.NDIAVENCUO) FROM #CREMICROCANCXX 
WHERE CodigoCredito = @ccodcred AND cCodPlaPag = (SELECT MAX(cCodPlaPag) FROM #CREMICROCANCXX WHERE CodigoCredito = @ccodcred)
	AND cNumCuoPla <= (SELECT MIN(cNumCuoPla) FROM KPYDPLANPAGCRE WHERE CodigoCredito = @ccodcred AND cCodModPag = 'C')
/*
SELECT MIN(cNumCuoPla)
FROM [KPYDPLANPAGCRE] WHERE cCodCtaCre = '107002101004081581' AND cCodModPag = 'C'


SELECT * FROM #CREMICROCANCXX (NOLOCK)
WHERE CODIGO_CREDITO = @ccodcred

*/

--Declare cDiaAtraso CURSOR FOR	
--SELECT distinct CODIGO_CREDITO FROM #CREMICROCANCXX (NOLOCK) 	

/*
	OPEN cDiaAtraso
	FETCH cDiaAtraso into @ccodcred
	WHILE (@@FETCH_STATUS=0)
	BEGIN	
*/

SET @promdiaatr =  (SELECT AVG(P.NDIAVENCUO) FROM #CREMICROCANCXX P
					WHERE P.CodigoCredito = @ccodcred AND cCodPlaPag = 
							(SELECT MAX(cCodPlaPag) FROM #CREMICROCANCXX WHERE CodigoCredito = @ccodcred)
							AND cNumCuoPla <= (SELECT MIN(cNumCuoPla) FROM #CREMICROCANCXX WHERE CodigoCredito = @ccodcred))

								
				SELECT @promdiaatr																																																

				--if @diaatr <= 8
				--begin 			

				UPDATE #CREMICROCANCXX
				SET PromDiaAtr = @promdiaatr
				WHERE CODIGO_CREDITO = @ccodcred
				
				--END

				FETCH cDiaAtraso INTO @ccodcred
				END
				CLOSE cDiaAtraso
				DEALLOCATE cDiaAtraso
			-------------------------------------------------------------------------------

			-- select * from #CREMICROCANCXX order by Sec
*/	
			--04 UN SOLO CREDITO
-- DROP TABLE #CREMICROCANCXXX
SELECT * INTO #CREMICROCANCXXX FROM (SELECT top 1 *	FROM #CREMICROCANCXX ) as tmp
DELETE FROM #CREMICROCANCXXX
-- SELECT * FROM #CREMICROCANCXXX

------------------------CURSOR SOLO UN CREDITO -----------------------------------
DECLARE @codclie01 CHAR(12), @codcred01 CHAR(18)			  		
DECLARE cFiltraDeser CURSOR FOR	
	SELECT DISTINCT CodigoCredito FROM #CREMICROCANCXX 

OPEN cFiltraDeser
FETCH cFiltraDeser INTO @codcred01
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #CREMICROCANCXXX
	SELECT TOP 1 *
	FROM #CREMICROCANCXX 
	WHERE CodigoCredito = @codcred01																		

FETCH cFiltraDeser INTO @codcred01
END
CLOSE cFiltraDeser
DEALLOCATE cFiltraDeser

------------------------------------------------------------------------------
/*
	SELECT * FROM #CREMICROCANCXXX ORDER BY SEC

	SELECT NOMBRE_AGENCIA,cCodOficin 
	FROM #CREMICROCANCXXX 
	GROUP BY NOMBRE_AGENCIA,cCodOficin
	ORDER BY cCodOficin
*/

--05 SELECCIONANDO LOS CREDITOS CON PROMEDIO DE DIAS DE ATRASO <= 8	
-- DROP TABLE #CREMICROCANCXXXX

SELECT * INTO #CREMICROCANCXXXX FROM
(SELECT * FROM #CREMICROCANCXXX --WHERE PromDiaAtr < 9 
) as tmp
				-- (160,032 row(s) affected)
		
/*
	SELECT * FROM #CREMICROCANCXXXX ORDER BY SEC

	SELECT NOMBRE_AGENCIA,cCodOficin 
	FROM #CREMICROCANCXXXX 
	GROUP BY NOMBRE_AGENCIA,cCodOficin
	ORDER BY cCodOficin
*/

--*****************************INDEXANDO****************************************************
CREATE NONCLUSTERED INDEX #CREMICROCANCXXXX_CodigoCliente_IXN ON #CREMICROCANCXXXX(CodigoCliente)
CREATE NONCLUSTERED INDEX #CREMICROCANCXXXX_CodigoCredito_IXN ON #CREMICROCANCXXXX(CodigoCredito)			
CREATE NONCLUSTERED INDEX #CREMICROCANCXXXX_CodSBS_IXN ON #CREMICROCANCXXXX(CodSBS)			
CREATE NONCLUSTERED INDEX #CREMICROCANCXXXX_NroDocumento1_IXN ON #CREMICROCANCXXXX(NroDocumento1)			
--------------------*************************************************************************

		---COMPLETANDO NroDoc NULL 	  
		-- SELECT * FROM #CREMICROCANCXXXX where NroDocumento1 IS NULL 

------------CURSOR COMPLETANDO nro doc null-----------
DECLARE @ccodcli01 VARCHAR(12)
DECLARE cNrodocd CURSOR FOR							
	SELECT CodigoCliente FROM #CREMICROCANCXXXX (NOLOCK)  
	WHERE NroDocumento1 IS NULL					
OPEN cNrodocd
FETCH cNrodocd INTO @ccodcli01
WHILE (@@FETCH_STATUS=0)
BEGIN										
		UPDATE #CREMICROCANCXXXX
		SET NroDocumento1 = (SELECT cNroDocTri FROM  CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES]
							 WHERE cCodCliente = @ccodcli01)
		WHERE CodigoCliente = @ccodcli01

FETCH cNrodocd INTO @ccodcli01
END
CLOSE cNrodocd
DEALLOCATE cNrodocd
---------------------------------------------------
---*************COMPLETANDO COD SBS NULL **********************------
--SELECT * FROM #CREMICROCANCXXXX where COD_SBS1 IS NULL 			

UPDATE #CREMICROCANCXXXX				
SET CodSBS = '0000000001'
WHERE CodSBS IS NULL 	

-- SELECT * FROM #CREMICROCANCXXXX where COD_SBS1 = '' 		
UPDATE #CREMICROCANCXXXX				
SET CodSBS = '0000000002'
WHERE  CodSBS = '' 

		------------------------VERIFICANDO----------------		  
		/*
			SELECT * FROM #CREMICROCANCXXXX where NroDocumento1 IS NULL --0
			SELECT * FROM #tmpv02
			SELECT * FROM #CREMICROCANCXXXX

		*/

	--08 EXPORTANDO LA DATA
		  /*
		  SELECT nCodZona,cDesZona FROM #CREMICROCANCXXXX 
		  GROUP BY nCodZona,cDesZona		  
		  
		  SELECT * FROM #CREMICROCANCXXXX 
		  --WHERE nCodZona = 5
		  Order by Sec 
		  */
	--09 CANTIDAD ENTIDADES
	/*
			select top 5 * from CRICMACHYO_DIARIO.DBO.urirccmae --CCLAFIN
			select top 5 * from CRICMACHYO_DIARIO.DBO.urirccsal --CCALEMP
			select top 5 * from CRICMACHYO_DIARIO.DBO.urirccmifi
	*/
	------------------------------------CURSOR ---------------------------------------------
		/*
			
			SELECT * FROM #CREMICROCANCXXXX
			WHERE Fecha_Culminacion_Credito >= '2015-11-01'


		*/
			/*
			ALTER TABLE #CREMICROCANCXXXX
				DROP COLUMN RCC_SET2014 ,RCC_OCT2014 ,RCC_NOV2014 , RCC_DIC2014 ,RCC_ENE2015 ,RCC_FEB2015 
			*/
			--06 SE ADICIONA COLUMNA PARA RCC

ALTER TABLE #CREMICROCANCXXXX
ADD RCC_ULTIMO VARCHAR(12), DeudaTotal NUMERIC(14,4), CantEnt INT


DECLARE @codsbs VARCHAR(10) , @cali VARCHAR(15), @nroentidades INT, @deudat MONEY
DECLARE cCursor98 CURSOR FOR
			
	SELECT DISTINCT CodSBS FROM #CREMICROCANCXXXX  WHERE CodSBS != ''  AND  CodSBS NOT IN ('0000000002','0000000001')					

OPEN cCursor98
FETCH cCursor98 INTO @codsbs
WHILE (@@FETCH_STATUS=0)
BEGIN
		SET @cali = (SELECT CCLAFIN FROM CRICMACHYO_DIARIO.DBO.urirccmae WHERE CCODSBS = @codsbs)		
		SET @nroentidades = (SELECT NCANENT FROM CRICMACHYO_DIARIO.DBO.urirccmae WHERE CCODSBS = @codsbs)

		SET @deudat = (SELECT SUM(NSALDOS) FROM CRICMACHYO_DIARIO.DBO.urirccsal  
					   WHERE CCODSBS = @codsbs 
							AND LEFT(CCTACON,4) IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426'))

		UPDATE #CREMICROCANCXXXX 			 										
		SET RCC_ULTIMO = @cali
		WHERE CodSBS = @codsbs

		 UPDATE #CREMICROCANCXXXX 			 										
		 SET CantEnt = @nroentidades
		 WHERE CodSBS = @codsbs

		 Update #CREMICROCANCXXXX 			 										
		 SET DeudaTotal = @deudat
		 WHERE CodSBS = @codsbs

FETCH cCursor98 INTO @codsbs
END
CLOSE cCursor98
DEALLOCATE cCursor98
------------------------------------------------------------------------------------

SELECT	CodSBS,	NroDocumento1,	CodigoCliente,	NombreCliente,	DireccionCliente, DireccionReferenciaCliente, DepartamentoCliente,
		ProvinciaCliente, DistritoCliente,	NroTelefonoPersonal, CodigoCredito,	FechaDesembolso, FechaCulminacion,	
		MontoDesembolso, Moneda, CapitalPagado,	SaldoCapital, SaldoVencido, SaldoJud, EstadoCredito, TipoCredito,	SubTipoCredito,
		ProductoCrediticio, SubProductoCrediticio,	NombreOficina,	cDesZona, CodigoAsesor	NombreAsesor,	CantEnt, DeudaTotal,
		RCC_ULTIMO = CASE 
					 WHEN RCC_ULTIMO = '0' THEN 'NORMAL'
					 ELSE 'NO REGISTRA'
					 END
INTO #CREMICROCANCXXXXX
FROM #CREMICROCANCXXXX 
WHERE CodSBS != '' 
		AND  CodSBS NOT IN ('0000000002','0000000001')		
		AND CantEnt IS NOT NULL
		AND RCC_ULTIMO IS NOT NULL
		AND DeudaTotal IS NOT NULL
		AND RCC_ULTIMO = '0'
				

SELECT * FROM #CREMICROCANCXXXXX ORDER BY CodigoCliente

	/*
		
		DROP TABLE #curTmpCreMicro
		DROP TABLE #CREMICROCANCXXXX
		DROP TABLE #CREMICROCANCXXX
		DROP TABLE #CREMICROCANCXX
		DROP TABLE #CREMICROCANCX
		DROP TABLE #CREMICROCANC		
		DROP TABLE #CREMICROCANCXXXXX


	*/