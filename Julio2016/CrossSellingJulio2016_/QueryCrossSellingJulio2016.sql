
/*
	
	Generar la Data clientes de Ahorros que no tengan créditos 
	con la institución al cierre del 15 de Julio del presente.

	Cumplimiento del Croos Selling , con los siguiente datos
	Zona 
	Agencia
	Nombre del Cliente
	Provincia
	Distrito
	Nombre de la Zona
	Dirección
	Teléfono

*/


SELECT  A.cCodTipPro, ProductoAhorro = B.cDesTipPro, 		
		Cuenta = A.cCodCuenta, CodigoCliente = A.cCodCliente, --A.cCodEstCta, 
		--EstadoCuenta = D.cDesEstCta,
		FechaApertura = LEFT(CAST(A.dFecApeCta AS DATE),10), 
		FechaCancelac = ISNULL(LEFT(CAST(A.dFecCanCta AS DATE),10),''), A.cCodOficin, 
		Oficina = O.cDesOficin, A.cCodEstCta
INTO #curListPasiva
FROM AHOMCUENTA A
	INNER JOIN AHOTTipProduc B
		ON A.cCodTipPro = B.cCodTipPro
	--INNER JOIN AHOTEstCta D
		--ON D.cCodEstCta = A.cCodEstCta
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin 	
WHERE	A.cCodEstCta IN ('A','B') AND 
		A.cCodCliente NOT IN  (
		SELECT DISTINCT C.cCodCliente
		FROM [KPYMCRECONVEN] A 
			INNER JOIN [GENMCRECLI] B 
				ON B.cCodCtaCre = A.cCodCtaCre
			INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
				ON C.cCodCliente = B.cCodCliente	
		WHERE A.cEstCreCon IN ('F','H','I','G') )		
		--AND A.cCodCliente = '107011967513'
ORDER BY A.dFecApeCta, A.cCodCliente


/*
	SELECT * FROM #curListPasiva

	SELECT * FROM CMACHYOCLI_MANIANA.dbo.CLIMCLIENTES CLI 
	WHERE cNomCliente LIKE '%GARCIA%ARROYO%AGRI%' -- cCodCliente = '107011967513'


 */

 -- 02 
 
SELECT  A.cCodTipPro, A.ProductoAhorro, B.cCodTipSub, SubProductoAhorro = C.cDesTipAho,
		A.Cuenta, A.CodigoCliente, --A.cCodEstCta, A.EstadoCuenta,
		A.FechaApertura, A.FechaCancelac, A.cCodOficin, A.Oficina 
INTO #curListPasiva02
FROM  #curListPasiva A
	INNER JOIN [AHODCtaAhorro] B
		ON B.cCodCuenta = A.Cuenta
	INNER JOIN AHOTTipSubPro C
		ON C.cCodTipSub = B.cCodTipSub
WHERE A.cCodTipPro = '21' --AND C.cCodTipSub IN ('01','03','12')

UNION ALL

SELECT  A.cCodTipPro, A.ProductoAhorro, B.cCodTipSub, SubProductoAhorro = C.cDesTipAho,
		A.Cuenta, A.CodigoCliente, --A.cCodEstCta, A.EstadoCuenta,
		A.FechaApertura, A.FechaCancelac, A.cCodOficin, A.Oficina 
FROM  #curListPasiva A
	INNER JOIN [AHODCtaPlaFij] B
		ON B.cCodCuenta = A.Cuenta
	INNER JOIN AHOTTipSubPro C
		ON C.cCodTipSub = B.cCodTipSub
WHERE A.cCodTipPro = '22' 

UNION ALL

SELECT  A.cCodTipPro, A.ProductoAhorro, B.cCodTipSub, SubProductoAhorro = C.cDesTipAho,
		A.Cuenta, A.CodigoCliente, --A.cCodEstCta, A.EstadoCuenta,
		A.FechaApertura, A.FechaCancelac, A.cCodOficin, A.Oficina 
FROM  #curListPasiva A
	INNER JOIN [AHOMCuentaCts] B
		ON B.cCodCuenta = A.Cuenta
	INNER JOIN AHOTTipSubPro C
		ON C.cCodTipSub = B.cCodTipSub
WHERE A.cCodTipPro = '23' 

UNION ALL

SELECT  A.cCodTipPro, A.ProductoAhorro, B.cCodTipSub, SubProductoAhorro = C.cDesTipAho,
		A.Cuenta, A.CodigoCliente, --A.cCodEstCta, A.EstadoCuenta,
		A.FechaApertura, A.FechaCancelac, A.cCodOficin, A.Oficina 
FROM  #curListPasiva A
	INNER JOIN [AHODCtaProgra] B
		ON B.cCodCuenta = A.Cuenta
	INNER JOIN AHOTTipSubPro C
		ON C.cCodTipSub = B.cCodTipSub
WHERE A.cCodTipPro = '24' 

/*
	SELECT * FROM #curListPasiva02
	WHERE CodigoCliente = '107011967513'
	
	--'107012504683' -- '107011294675' -- '107010027038' -- '107011967513'
		--cCodOficin = '002' AND cCodTipSub = 12

*/

/*
	
	Nombre , DNI, Dirección y/o Domicilio, Distrito, Provincia, Departamento y Zona, Teléfono, calificación en el sistema,
	En cuantas entidades trabaja , Saldo deudor en el sistema financiera

*/

-- 03

SELECT	A.ProductoAhorro, A.SubProductoAhorro, A.Cuenta, CodOficina = A.cCodOficin, A.Oficina, G.nCodZona , Zona = G.cAbrZona,	
		A.CodigoCliente, NroDocumento = ISNULL(CLI.cNroDocIde, CLI.cNroDocTri),  NombreCliente =  CLI.cNomCliente, 
		NroTelefono = ISNULL(CLI.cNroTelPer,''),
		DireccionCliente = C.cDirCliente, Departamento  = DEP.cNomDepart , Provincia = PRO.cNomProvin, Distrito = dis.cNomDistri, 
		NombreZona = Z.cNomZona	, CLI.cCodSbs	
INTO #curListPasiva03
FROM #curListPasiva02 A
	INNER JOIN [Gentofizonas] F
		ON F.cCodOficin = A.cCodOficin and F.lEstZonOfi = '1'
	INNER JOIN [GentZonas] G
		ON G.nCodZona = F.nCodZona	
	
	INNER JOIN CMACHYOCLI_MANIANA.dbo.CLIMCLIENTES CLI 
		ON CLI.cCodCliente = A.CodigoCliente	
	LEFT JOIN CMACHYOCLI_MANIANA.DBO.[CLIMDirecc] C				
		ON CLI.cCodCliente = C.cCodCliente AND C.bDirPredet = 1	 
	INNER JOIN [GenTDepartame] DEP
		ON DEP.cCodDepart = C.cCodDepart
	INNER JOIN [GentProvincia] PRO
		ON pro.cCodProvin = C.cCodProvin and pro.cCodDepart = C.cCodDepart 
	INNER JOIN [GentDistrito] DIS
		ON dis.cCodDistri = C.cCodDistri and DIS.cCodProvin = C.cCodProvin 
			AND dis.cCodDepart = C.cCodDepart			 	
				
	INNER JOIN GENTZona Z
		ON Z.cCodZona = C.cCodZona 
			AND Z.cCodDepart = C.cCodDepart
			AND Z.cCodProvin = C.cCodProvin
			AND Z.cCodDistri = C.cCodDistri
ORDER BY A.FechaApertura, A.CodigoCliente

--(57,397 row(s) affected)

-- 04

/*
	SELECT * FROM #curListPasiva03
	WHERE CodigoCliente = '107011967513'

	SELECT * FROM #curListPasiva03
	WHERE NombreCliente LIKE '%ARROYO%GARC%'


*/

ALTER TABLE #curListPasiva03
ADD RccUltimo VARCHAR(12), DeudaTotal NUMERIC(14,4), CantEnt INT

CREATE NONCLUSTERED INDEX #curListPasiva03_Cuenta_IXN ON #curListPasiva03(Cuenta)
CREATE NONCLUSTERED INDEX #curListPasiva03_cCodSbs_IXN ON #curListPasiva03(cCodSbs)


SELECT A.*
INTO #curListPasiva0301
FROM #curListPasiva03 A
WHERE CodigoCliente NOT IN (SELECT  cCodCliPer FROM sipmpersonal 
							WHERE cCodCliPer IS NOT NULL AND cCodCliPer != '')


-- SELECT * FROM #curListPasiva0301

/*

SELECT  fecha= dFecIngIns,cCodCliPer,* 
FROM sipmpersonal 
WHERE cCodCliPer IS NULL OR cCodCliPer = ''
ORDER BY dFecIngIns
cNomPerson LIKE '%PEÑA%GARCIA%GUILLER%'


SELECT * FROM HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
--WHERE CLIM.cCodCliente IN
WHERE cNroDocIde IN (
SELECT  cCodCliPer FROM sipmpersonal WHERE cCodCliPer IS NOT NULL AND cCodCliPer != '')
--ORDER BY dFecIngIns

107020791260

SELECT * FROM HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
WHERE CLIM.cCodCliente = '107012504683'

-- ON SP.cCodPerson = CRE.cCodUsuAna	
*/

/*	
	SELECT * FROM #curListPasiva03
	WHERE cCodSbs IS NOT NULL AND cCodSbs != ''
*/

CREATE NONCLUSTERED INDEX #curListPasiva0301_Cuenta_IXN ON #curListPasiva0301(Cuenta)
CREATE NONCLUSTERED INDEX #curListPasiva0301_cCodSbs_IXN ON #curListPasiva0301(cCodSbs)

---------------------------------------------------------------------------------------------------------------------
	
DECLARE @codsbs VARCHAR(10) , @cali VARCHAR(15), @nroentidades INT, @deudat MONEY
DECLARE cCursor90 CURSOR FOR
			
	SELECT DISTINCT cCodSbs FROM #curListPasiva0301 WHERE cCodSbs IS NOT NULL AND cCodSbs != '' AND nCodZona = 7
	
OPEN cCursor90
FETCH cCursor90 into @codsbs
WHILE (@@FETCH_STATUS=0)
BEGIN
		  SET @cali = (SELECT CCLAFIN					    						
					    FROM CRICMACHYO_DIARIO.DBO.urirccmae
					   WHERE CCODSBS = @codsbs)		

		  SET @nroentidades = (SELECT NCANENT
								FROM CRICMACHYO_DIARIO.DBO.urirccmae								
								where CCODSBS = @codsbs)

		 SET @deudat = (SELECT SUM(NSALDOS)						
						FROM CRICMACHYO_DIARIO.DBO.urirccsal  
						WHERE CCODSBS = @codsbs AND LEFT(CCTACON,4) 
							IN ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426'))

		  Update #curListPasiva0301			 										
		  Set RccUltimo = @cali
		  where cCodSbs = @codsbs

		  Update #curListPasiva0301 			 										
		  Set CantEnt = @nroentidades
		  where cCodSbs = @codsbs

		  Update #curListPasiva0301			 										
		  Set DeudaTotal = @deudat
		  where cCodSbs = @codsbs

FETCH cCursor90 INTO @codsbs
END
CLOSE cCursor90
DEALLOCATE cCursor90

------------------------------------------------------------------------------------

/*
	
			
	SELECT * FROM #curListPasiva0301 WHERE cCodSbs IS NOT NULL AND cCodSbs != '' AND nCodZona = 2 -- 1

	SELECT nCodZona FROM #curListPasiva03 GROUP BY nCodZona 


	SELECT * FROM #curListPasiva03
	WHERE cCodSbs IS NOT NULL AND cCodSbs != '' 

*/
-- (55,971 row(s) affected)

SELECT A.CodigoCliente, CodigoConyugue = ISNULL(P.cCodConyug,''), NombreConyugue = C.cNomCliente, C.cCodSbs
INTO #curConyugue
FROM #curListPasiva03 A
	INNER JOIN CMACHYOCLI_MANIANA.DBO.CLIMPERNAT P	
		ON P.cCodCliente = A.CodigoCliente
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = P.cCodConyug


ALTER TABLE #curConyugue
ADD RccUltimo VARCHAR(12), DeudaTotal NUMERIC(14,4), CantEnt INT

CREATE NONCLUSTERED INDEX #curConyugue_cCodSbs_IXN ON #curConyugue(cCodSbs)

---------------------------------------------------------------------------------------------------------------

DECLARE @codsbs VARCHAR(10) , @cali VARCHAR(15), @nroentidades INT, @deudat MONEY
DECLARE cCursor03 CURSOR FOR
			
	SELECT DISTINCT cCodSbs FROM #curConyugue
	
OPEN cCursor03
FETCH cCursor03 into @codsbs
WHILE (@@FETCH_STATUS=0)
BEGIN
		  SET @cali = (select CCLAFIN
					   from CRICMACHYO_DIARIO.DBO.urirccmae
					   where CCODSBS = @codsbs)		
		  SET @nroentidades = (select NCANENT
					   from CRICMACHYO_DIARIO.DBO.urirccmae
					   where CCODSBS = @codsbs)

		 SET @deudat = (Select sum(NSALDOS)
					from CRICMACHYO_DIARIO.DBO.urirccsal  
					where CCODSBS = @codsbs and left(CCTACON,4) 
						in ('1411','1413','1414','1415','1416','1421','1423','1424','1425','1426'))

		  Update #curConyugue 			 										
		  Set RccUltimo = @cali
		  where cCodSbs = @codsbs

		  Update #curConyugue 			 										
		  Set CantEnt = @nroentidades
		  where cCodSbs = @codsbs

		  Update #curConyugue 			 										
		  Set DeudaTotal = @deudat
		  where cCodSbs = @codsbs

FETCH cCursor03 INTO @codsbs
END
CLOSE cCursor03
DEALLOCATE cCursor03

------------------------------------------------------------------------------------

SELECT * INTO #curConyugue01 FROM (SELECT TOP 1 * from #curConyugue) as tmp
DELETE FROM #curConyugue01
-- DROP TABLE FROM #curConyugue01

-------------------------------------------------------------------------------------

DECLARE @codcliente04 VARCHAR(12)
DECLARE cCursor04 CURSOR FOR
	
	SELECT DISTINCT CodigoCliente FROM #curConyugue

OPEN cCursor04
FETCH cCursor04 INTO @codcliente04
WHILE (@@FETCH_STATUS=0)
BEGIN	
	INSERT INTO #curConyugue01
	SELECT TOP 1 * FROM #curConyugue WHERE CodigoCliente = @codcliente04

FETCH cCursor04 INTO @codcliente04
END
CLOSE cCursor04
DEALLOCATE cCursor04

-------------------------------------------------------------------------------------------------------

/*
SELECT *
FROM #curConyugue01
ORDER BY CodigoCliente
*/

SELECT  CodigoCliente, CodigoConyugue, NombreConyugue, CodSBSConyuge = ISNULL(cCodSbs,''), RccUltimo = ISNULL(RccUltimo,0), 
		DeudaTotal = ISNULL(DeudaTotal,0), CantEnt = ISNULL(CantEnt,0)
INTO #curConyugue02
FROM #curConyugue01
ORDER BY CodigoCliente


-- SELECT * FROM #curConyugue02


SELECT  A.ProductoAhorro, A.SubProductoAhorro, A.Cuenta, Oficina = A.CodOficina + ' - ' + A.Oficina, A.Zona, A.CodigoCliente,
		A.NroDocumento, A.NombreCliente, A.NroTelefono, A.DireccionCliente, A.Departamento, A.Provincia, A.Distrito, A.NombreZona,
		--RccUltimo = ISNULL(A.RccUltimo,0),
		RccUltimoTitular = CASE A.RccUltimo 
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'
							WHEN 8 THEN 'NORMAL'
							ELSE 'NO REGISTRA' END,  
		DeudaTotal = ISNULL(A.DeudaTotal,0), CantEnt = ISNULL(A.CantEnt,0),		
		B.CodigoConyugue, B.NombreConyugue, 
		--RccUltimo = ISNULL(B.RccUltimo,0), 
		RccUltimoConyugue = CASE B.RccUltimo 
								WHEN 0 THEN 'NORMAL'					
								WHEN 1 THEN 'CPP'
								WHEN 2 THEN 'DEFICIENTE'
								WHEN 3 THEN 'DUDOSO'
								WHEN 4 THEN 'PERDIDA'
								WHEN 8 THEN 'NORMAL'
								ELSE 'NO REGISTRA' END,  
		DeudaTotal = ISNULL(B.DeudaTotal,0), 
		CantEnt = ISNULL(B.CantEnt,0)
FROM #curListPasiva03 A
	INNER JOIN #curConyugue02 B
		ON B.CodigoCliente =  A.CodigoCliente
WHERE A.cCodSbs IS NOT NULL AND A.cCodSbs != '' 
ORDER BY A.CodigoCliente

-- (28,094 row(s) affected)

/*
	
	DROP TABLE #curListPasiva0301
	DROP TABLE #curListPasiva03
	DROP TABLE #curListPasiva02
	DROP TABLE #curListPasiva
	DROP TABLE #curConyugue
	DROP TABLE #curConyugue02
	DROP TABLE #curConyugue01

*/
