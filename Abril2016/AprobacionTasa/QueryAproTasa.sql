/*
/***********************************************************************
*	Copyright © 2014 CMAC Huancayo -. All rights reserved.  
*                                           
*	Objetivo : Aprueba/Deniega solicitud de tasa especial
*  
*	Escrito por: 			Fernando E. Astuhuaman Aliaga
*	Email/Movil/Phone:		fastuhuaman@cajahuancayo.com.pe
*  
*	Fecha creacion: 2014.02.17
*  
*	Sistema / Modulo:	VITALIS / CREDITOS
*
*	Modificaciones:    
*		Fecha  		Responsable		Descripcion del cambio
*	2014.06.04		FASTUH			Se agrego estado de la solicitud en el filtro
*
*	Sintaxis de ejemplo:  
		EXEC KPY_AprSolTasEsp_sp 'A'
*
**************************************************************************/  
CREATE PROCEDURE [dbo].[KPY_AprSolTasEsp_sp]
	@x_cCodSolCre	CHAR(10),
	@x_cEstSolTas	CHAR(1),
	@x_cComAutDen	VARCHAR(MAX),
	@x_nTasIntApr	DECIMAL(10,4),
	@x_cCodUsuReg	CHAR(6)
	
AS
SET NOCOUNT ON
BEGIN
	--=========================================
	-- ACTUALIZA ESTADOS
	--=========================================
	BEGIN TRANSACTION

		UPDATE KPYDSolTasEsp
		SET cEstSolTas = @x_cEstSolTas,
			cComObsApr = @x_cComAutDen,
			nTasIntApr = @x_nTasIntApr,
			cCodUsuApr = @x_cCodUsuReg,
			dFecUsuApr = GETDATE()
		WHERE cCodSolCre = @x_cCodSolCre
			AND cEstSolTas = 'A'
		IF @@ERROR != 0
		BEGIN
			ROLLBACK TRANSACTION
			RETURN
		END

	COMMIT TRANSACTION
	
END

-------------------------------------------------------------


SELECT TOP 10 dFecUsuApr,*
FROM KPYDSolTasEsp
WHERE cEstSolTas = 'B'
 
DROP TABLE #curTab01

*/

SET LANGUAGE spanish;

SELECT  Anio = YEAR(dFecUsuApr) , Mes = MONTH(dFecUsuApr), NombreMes = DATENAME(MONTH,dFecUsuApr), Dia = DAY(dFecUsuApr), 
		cCodUsuApr, cTipTasCom, --cCodOficin, 
		--Cantidad = COUNT (DISTINCT(cCodSolCre)), 
		cCodSolCre, MontoAprobadoCredito = nMonAprCre, TasaInteresAprobada = nTasIntApr
INTO #curTab01
FROM KPYDSolTasEsp
WHERE cEstSolTas = 'B'  AND dFecUsuApr >= '20150101' 
/*
GROUP BY	cCodUsuApr, cTipTasCom, --cCodOficin, 
			YEAR(dFecUsuApr), MONTH(dFecUsuApr), DATENAME(MONTH,dFecUsuApr),DAY(dFecUsuApr) , nMonAprCre, nTasIntApr
*/
ORDER BY YEAR(dFecUsuApr), MONTH(dFecUsuApr), DAY(dFecUsuApr)

/*
	SELECT *
	FROM KPYDSolTasEsp
	WHERE nTasIntCom != nTasIntApr
*/

/*

	SELECT * FROM #curTab01 

*/


SELECT  A.* , 
		B.cCodTipTas ,B.cDesCorta, B.nJerAprTas, B.cNivAprTas,
		P.cNomPerson, P.cCodAreaCmac, P.cCodGruPer 
INTO #curTab02
FROM #curTab01 A
	INNER JOIN KPYTTipTasInt B
		ON B.cCodTipTas = A.cTipTasCom AND B.lConEstado = 1
	INNER JOIN SIPMPersonal P
		ON P.cCodPerson = A.cCodUsuApr	
ORDER BY A.Mes, A.Dia

-- (15,169 row(s) affected)


/*
	SELECT * FROM #curTab02

	DROP TABLE #curTab02
	SELECT * FROM SIPTAreaCmac R
	SELECT * FROM SIPTCARGOPER B

*/


--/*

/*	
	SELECT * FROM #curRegional
	DROP TABLE #curRegional
*/

CREATE TABLE #curRegional (IdZ INT, Zona CHAR(20), UsuJR CHAR(20), NombreJR CHAR(50))
INSERT INTO #curRegional VALUES (1, 'LIMA SUR', 'JDELAR', 'DE LA ROSA/GUILLERMO,JAISON JOEL')
INSERT INTO #curRegional VALUES (2, 'CENTRO', 'TCENTE', 'CENTENO/DIAZ,TEOBALDO JOSUE')
INSERT INTO #curRegional VALUES (3, 'CENTRO ORIENTE', 'CMARTI', 'MARTINEZ/ROJAS,CHRISTIAN ALDO')
INSERT INTO #curRegional VALUES (4, 'LIMA NORTE', 'JCUBAS', 'CUBAS/LAZARO,JHON EDGAR')
INSERT INTO #curRegional VALUES (5, 'SELVA CENTRAL', 'NCARVO', 'CARVO/PAUTRAT,NESTOR AUGUSTO')
INSERT INTO #curRegional VALUES (6, 'CENTRO SUR', 'EPANDO', 'PANDO/MAYTA,EDGAR PEDRO')
INSERT INTO #curRegional VALUES (7, 'SUR', 'GCHOQU', 'CHOQUE/LOZA,GUIDO')


--*/

/*
nCodZona	cDesZona		
1			LIMA SUR		
2			CENTRO			
3			CENTRO ORIENTE	
4			LIMA NORTE		
5			SELVA CENTRAL	
6			CENTRO SUR		
7			SUR				

SELECT TOP 5 * FROM [Gentofizonas] GOZ
--ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
SELECT * FROM [GentZonas] ZON
--ON ZON.nCodZona = GOZ.nCodZona	

SELECT A.* 
FROM #curTab02 A 
WHERE cNomPerson LIKE '%CHOQUE%GUIDO%'


*/

SELECT A.* , Cargo = B.cDesCarPer , Zona = ISNULL(Z.Zona,'') , Area = R.cDesAreaCmac
INTO #curTab03
FROM #curTab02 A
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = A.cCodAreaCmac
	INNER JOIN SIPTCARGOPER B
		ON B.cCodGruPer = A.cCodGruPer 	
	LEFT JOIN #curRegional Z
		ON 	Z.UsuJR = A.cCodUsuApr
ORDER BY A.Anio, A.Mes


SELECT  Anio, Mes, NombreMes, Dia, cCodSolCre, MontoAprobadoCredito,	TasaInteresAprobada,
		CodigoTipoTasa = cCodTipTas, DescripcionTipoTasa = cDesCorta, Nivel = cNivAprTas,
		Usuario = cCodUsuApr, Nombre = cNomPerson, Cargo = RTRIM(Cargo) + ' ' + RTRIM(Zona), Area = RTRIM(Area) + ' ' + RTRIM(Zona)
INTO #curTab04
FROM #curTab03
ORDER BY Anio, Mes, Dia
	
/*
	SELECT * FROM #curTab04		
	SELECT * FROM SIPMPersonal
	WHERE cCodPerson = 'TCHUPA'

	SELECT * FROM SIPTAreaCmac R
	SELECT * FROM SIPTCARGOPER B
*/

SELECT Z.nCodZona, Z.cAbrZona, P.cCodOficin, O.cDesOficin, P.cCodPerson, P.cNomPerson
INTO #curOficina
FROM SIPMPersonal P
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] G
		ON G.cCodOficin = O.cCodOficin AND G.lEstZonOfi = '1'
	INNER JOIN [GentZonas] Z
		ON Z.nCodZona = G.nCodZona	
WHERE P.cCodPerson IN (SELECT Usuario FROM #curTab04)
ORDER BY Z.cAbrZona, P.cCodOficin

/*
	SELECT * FROM #curOficina
	SELECT * FROM #curTab04 
*/


SELECT A.* , B.nCodZona, B.cAbrZona, B.cCodOficin, B.cDesOficin
INTO #curTab05
FROM #curTab04 A
	LEFT JOIN #curOficina B
		ON B.cCodPerson = A.Usuario

-- DROP TABLE #curTab05

-----------------------------------------------------------------------------------------

/*

SELECT Cargo, Area,  cAbrZona,  cDesOficin
FROM #curTab05
WHERE Cargo  LIKE '%JEFE%NEGOCIOS%REGIONALES%'
GROUP BY Cargo, Area,  cAbrZona,  cDesOficin

SELECT * FROM #curTab05
WHERE -- Nivel = 'JNR' AND 
	Cargo = 'JEFE DE NEGOCIOS REGIONALES SUR'
ORDER BY Cargo

SELECT * FROM GentZonas WHERE cAbrZona = 'SUR'

*/

UPDATE #curTab05
SET nCodZona = 1 ,cAbrZona = 'LIMA SUR' , cCodOficin = 999, cDesOficin = 'LIMA SUR'				
WHERE Cargo = 'JEFE DE NEGOCIOS REGIONALES LIMA SUR'

UPDATE #curTab05
SET nCodZona = 2 ,cAbrZona = 'CENTRO' , cCodOficin = 999, cDesOficin = 'CENTRO'				
WHERE Cargo = 'JEFE DE NEGOCIOS REGIONALES CENTRO'

UPDATE #curTab05
SET nCodZona = 3 ,cAbrZona = 'CENTRO ORIENTE' , cCodOficin = 999, cDesOficin = 'CENTRO ORIENTE'				
WHERE Cargo = 'JEFE DE NEGOCIOS REGIONALES CENTRO ORIENTE'

UPDATE #curTab05
SET nCodZona = 4 ,cAbrZona = 'LIMA NORTE' , cCodOficin = 999, cDesOficin = 'LIMA NORTE'				
WHERE Cargo = 'JEFE DE NEGOCIOS REGIONALES LIMA NORTE'

UPDATE #curTab05
SET nCodZona = 5 ,cAbrZona = 'SELVA CENTRAL' , cCodOficin = 999, cDesOficin = 'SELVA CENTRAL'				
WHERE Cargo = 'JEFE DE NEGOCIOS REGIONALES SELVA CENTRAL'

UPDATE #curTab05
SET nCodZona = 6 ,cAbrZona = 'CENTRO SUR' , cCodOficin = 999, cDesOficin = 'CENTRO SUR'				
WHERE Cargo = 'JEFE DE NEGOCIOS REGIONALES CENTRO SUR'

UPDATE #curTab05
SET nCodZona = 7 ,cAbrZona = 'SUR' , cCodOficin = 999, cDesOficin = 'SUR'				
WHERE Cargo = 'JEFE DE NEGOCIOS REGIONALES SUR'


SELECT Anio,Mes,NombreMes,Dia,cCodSolCre,MontoAprobadoCredito,TasaInteresAprobada,CodigoTipoTasa,DescripcionTipoTasa,Nivel,Usuario,
		Nombre,Cargo,Area,Zona = cAbrZona, Oficina = cDesOficin
FROM #curTab05

/*
SELECT cCodUsuApr, cNomPerson, cNivAprTas
FROM #curTab02
WHERE cNivAprTas = 'JNR'
GROUP BY cCodUsuApr, cNomPerson, cNivAprTas

SELECT A.*
FROM KPYDDetReempl A   
WHERE A.cEstAsiCar = 'R'
*/


/*

	DROP TABLE #curTab01
	DROP TABLE #curTab02
	DROP TABLE #curTab03
	DROP TABLE #curTab04
	DROP TABLE #curTab05
	DROP TABLE #curRegional

*/


/*
SELECT cNivAprTas FROM #curTab02  group by cNivAprTas

SELECT * FROM #curTab02 WHERE cCodUsuApr = 'JPOMAP'

SELECT  *
		--cCodTipTas, cDesCorta, nJerAprTas, cNivAprTas
FROM #curTab02
--WHERE cNivAprTas = 'GDN' 

SELECT cNivAprTas FROM #curTab02 GROUP BY cNivAprTas

SELECT * FROM KPYDNivAprTas
SELECT * FROM KPYTTipTasInt

SELECT * FROM KPYDSolTasEsp
			  KPYDSolTasEsp


SELECT TOP 5 * FROM  KPYDNivAprTas B  


SELECT *
FROM KPYDDetReempl 
WHERE cEstAsiCar = 'R' 
		AND dFecIniCar >= '2016-01-01'
		--AND  (SELECT cCodUsuApr FROM #curTab01)
		

SELECT TOP 10 *
FROM KPYDDetReempl A   
WHERE A.cEstAsiCar = 'R' 
*/


/*

SELECT *
FROM KPYTTipTasInt  
WHERE lConEstado = 1

SELECT * FROM SIPMPersonal A

*/

/*
SELECT @nNivAprUsu = B.nJerAprTas  

SELECT TOP 5 *
FROM SIPMPersonal A  
	INNER JOIN  SELECT * FROM KPYDNivAprTas B  
		ON A.cCodGruPer = B.cNivAprTas  
WHERE A.cCodEstPer = 'A'  
   AND B.lConEstado = 1  
   AND A.cCodGruPer ='013'  
   AND A.cCodPerson = @x_cCodUsuReg  
*/
-------------------------------------------------------------

  
 /* 
/***********************************************************************  
* Copyright  2005 CMAC Huancayo -. All rights reserved.    
*                                             
* Objetivo : Valida nivel de aprobación de tasas especiales que tiene el sistema  
*    
* Escrito por:    GREGORIO LOPEZ PINTO  
* Email/Movil/Phone:  glopez@cmac-huancayo.com.pe  
*    
* Fecha creacion: 2003.06.01  
*    
* Sistema / Modulo: VITALIS / CREDITOS  
*  
* Modificaciones:      
*  Fecha    Responsable  Descripcion del cambio  
* 2014.06.04  FASTUH   Se agrego cruce con nueva tabla de niveles de aprobación.   
*  
* Sintaxis de ejemplo:    
  EXEC KPY_ValNivAprTasEsp_sp  
*  
**************************************************************************/    
CREATE PROCEDURE [dbo].[KPY_ValNivAprTasEsp_sp]  
 @x_cCodSolCre CHAR(10),  
 @x_cCodTipTas CHAR(2),  
 @x_cCodUsuReg CHAR(6),  
 @x_cMenVal  VARCHAR(250) OUTPUT  
  
AS  
SET NOCOUNT ON  
BEGIN  
 --===============================  
 -- DECLARA VARIABLES  
 --===============================  
 DECLARE @lcCodOficin CHAR(3),  
   @nNivAprReq INT,  
   @nNivAprUsu INT   
   
 --===============================  
 -- ASIGNA VALORES   
 --===============================  
 SET @x_cMenVal = 'OK'  
  
 SELECT @lcCodOficin = cCodOficin   
 SELECT TOP 5 *
 FROM KPYDSolTasEsp  
 WHERE cCodSolCre = @x_cCodSolCre  
  
 SELECT @nNivAprReq = ISNULL(nJerAprTas,0)  
 select *
 FROM KPYTTipTasInt  
 WHERE lConEstado = 1  
  AND cCodTipTas = @x_cCodTipTas  
  
 --===================================  
 -- OBTIENE NIVEL DE APROBACION    
 --===================================  
 SELECT @nNivAprUsu = ISNULL(MAX(B.nJerAprTas),0)   
 SELECT TOP 10 *
 FROM KPYDDetReempl A   
	WHERE A.cEstAsiCar = 'R'  
  INNER JOIN SELECT TOP 5 * FROM KPYDNivAprTas B  
   ON A.cCodCargo = B.cNivAprTas  
 WHERE A.cEstAsiCar = 'R'  
  AND B.lConEstado = 1  
  AND A.cCodPerson = 'EVICUN'
  --AND GETDATE() >=CASE WHEN cMerIni = 'P.M.'   
  --    THEN DATEADD(hh,12,CAST(CONVERT(CHAR(10),A.dFecIniCar,102) + ' ' + A.cHoraIni AS DATETIME))  
  --    ELSE CAST(CONVERT(CHAR(10),A.dFecIniCar,102) + ' ' + A.cHoraIni AS DATETIME)  
  --   END  
  --AND GETDATE() <=CASE WHEN cMerFin = 'P.M.'  
  --    THEN DATEADD(HH,12,CAST(CONVERT(CHAR(10),A.dFecFinCar,102) + ' ' + A.cHoraFin AS DATETIME))  
  --    ELSE CAST(CONVERT(CHAR(10),A.dFecFinCar,102) + ' ' + A.cHoraFin AS DATETIME)  
  --   END  
  
-- SET @nNivAprUsu = ISNULL(@nNivAprUsu,0)  
  
 IF @nNivAprUsu = 1  
 BEGIN   
  SELECT @nNivAprUsu = B.nJerAprTas  
  SELECT TOP 5 *
  FROM SIPMPersonal A  
   INNER JOIN SELECT TOP 5 * FROM  KPYDNivAprTas B  
    ON A.cCodGruPer = B.cNivAprTas  
  WHERE A.cCodEstPer = 'A'  
   AND B.lConEstado = 1  
   AND A.cCodGruPer ='013'  
   AND A.cCodPerson = @x_cCodUsuReg  
 END   
   
 SET @nNivAprUsu = @nNivAprUsu 
   
 --IF @nNivAprUsu < @nNivAprReq  
 BEGIN  
 -- SET @x_cMenVal = 'Usuario no cuenta con Nivel de Aprobación.'  
  RETURN  
 END   
    
END  
  
  
-------------------------------------------------------

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/***********************************************************************
*	Copyright © 2014 CMAC Huancayo -. All rights reserved.  
*                                           
*	Objetivo : Aprueba/Deniega solicitud de tasa especial
*  
*	Escrito por: 			Fernando E. Astuhuaman Aliaga
*	Email/Movil/Phone:		fastuhuaman@cajahuancayo.com.pe
*  
*	Fecha creacion: 2014.02.17
*  
*	Sistema / Modulo:	VITALIS / CREDITOS
*
*	Modificaciones:    
*		Fecha  		Responsable		Descripcion del cambio
*	2014.06.04		FASTUH			Se agrego estado de la solicitud en el filtro
*
*	Sintaxis de ejemplo:  
		EXEC KPY_AprSolTasEsp_sp 'A'
*
**************************************************************************/  
CREATE PROCEDURE [dbo].[KPY_AprSolTasEsp_sp]
	@x_cCodSolCre	CHAR(10),
	@x_cEstSolTas	CHAR(1),
	@x_cComAutDen	VARCHAR(MAX),
	@x_nTasIntApr	DECIMAL(10,4),
	@x_cCodUsuReg	CHAR(6)
	
AS
SET NOCOUNT ON
BEGIN
	--=========================================
	-- ACTUALIZA ESTADOS
	--=========================================
	BEGIN TRANSACTION

		UPDATE KPYDSolTasEsp
		SET cEstSolTas = @x_cEstSolTas,
			cComObsApr = @x_cComAutDen,
			nTasIntApr = @x_nTasIntApr,
			cCodUsuApr = @x_cCodUsuReg,
			dFecUsuApr = GETDATE()
		WHERE cCodSolCre = @x_cCodSolCre
			AND cEstSolTas = 'A'
		IF @@ERROR != 0
		BEGIN
			ROLLBACK TRANSACTION
			RETURN
		END

	COMMIT TRANSACTION
	
END
*/


