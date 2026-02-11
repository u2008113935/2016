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

DECLARE @nTipCambio MONEY
SET @nTipCambio = 3.2890			


SELECT  
		Anio = YEAR(A.dFecAprCre) , Mes = MONTH(A.dFecAprCre), NombreMes = DATENAME(MONTH, A.dFecAprCre), Dia = DAY(A.dFecAprCre), 
		C.cCodCtaCre, A.cCodSolCre, 
		FechaSolicitud =  LEFT(CAST(A.dFecSolCre AS DATE),10) ,						
		FechaTasaEsp =  ISNULL(LEFT(CAST(E.dFecUsuApr AS DATE),10),'') ,								
		FechaDesem =  LEFT(CAST(C.dFecDesCre AS DATE),10) ,
		CodAsesor = A.cCodUsuAna, CodUsuApr = ISNULL(E.cCodUsuApr,''), A.cTipTasCom, 		
		TasaSolic = A.nTasIntCom , 
		TasaEspec = ISNULL(E.nTasIntApr, 0) , 
		TasaDesembol = C.nTasIntCom, 
		Moneda = CASE C.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				 END, 
		TipoCambio = @nTipCambio , 
		MontoSolicSoles = 
			CASE C.cCodTipMon
				WHEN '1' THEN A.nMonSolCre
				WHEN '2' THEN @nTipCambio * A.nMonSolCre
			END,										
		MontoAprobadoSoles = 
			ISNULL(
			CASE C.cCodTipMon
				WHEN '1' THEN E.nMonAprCre
				WHEN '2' THEN @nTipCambio * E.nMonAprCre
			END	, 0) ,
		MontoDesembolsadoSoles = 
			CASE C.cCodTipMon
				WHEN '1' THEN C.nMonCapDes
				WHEN '2' THEN @nTipCambio * C.nMonCapDes
			END

INTO #curTasas		-- DROP TABLE #curTasas

FROM KPYMCRECONVEN C 
	INNER JOIN KPYMSolicitud A
		ON A.cCodSolCre =  C.cCodSolCre
	LEFT JOIN KPYDSolTasEsp E
		ON E.cCodSolCre = A.cCodSolCre AND E.cEstSolTas = 'B'
WHERE A.dFecAprCre >= '20160101' 
	AND cEstCreCon IN ('F','H','G','I')	
	--AND A.cTipTasCom = 'TT'	
	--AND A.cCodSolCre = '0020114712'
ORDER BY YEAR(A.dFecSolCre), MONTH(A.dFecSolCre), DAY(A.dFecSolCre)

-- (168,255 row(s) affected)	
	
CREATE NONCLUSTERED INDEX #curTasas_cCodSolCre_IXN ON #curTasas (cCodSolCre)			
CREATE NONCLUSTERED INDEX #curTasas_cTipTasCom_IXN ON #curTasas (cTipTasCom)			
CREATE NONCLUSTERED INDEX #curTasas_CodAsesor_IXN ON #curTasas (CodAsesor)
CREATE NONCLUSTERED INDEX #curTasas_CodUsuApr_IXN ON #curTasas (CodUsuApr)



/*
	SELECT *
	FROM KPYDSolTasEsp
	WHERE nTasIntCom != nTasIntApr

	SELECT * FROM #curTasas 

*/

SELECT  A.* , 
		B.cCodTipTas ,B.cDesCorta, B.nJerAprTas, B.cNivAprTas,
		NombreGerente = ISNULL(P.cNomPerson,''), Gerencia = ISNULL(P.cCodAreaCmac,''), CodGer = ISNULL(P.cCodGruPer,'') ,
		NombreAsesor = PP.cNomPerson, PP.cCodAreaCmac, PP.cCodGruPer 
INTO #curTab02		-- DROP TABLE #curTab02
FROM #curTasas A
	INNER JOIN KPYTTipTasInt B
		ON B.cCodTipTas = A.cTipTasCom AND B.lConEstado = 1
	LEFT JOIN SIPMPersonal P
		ON P.cCodPerson = A.CodUsuApr	
	
	LEFT JOIN SIPMPersonal PP
		ON PP.cCodPerson = A.CodAsesor	
--WHERE A.cCodSolCre = '0020114712'
ORDER BY A.Mes, A.Dia

-- (168,255 row(s) affected)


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

SELECT  A.* , 
		CargoGerente = BB.cDesCarPer ,  AreaGerencia = RR.cDesAreaCmac ,
		Cargo = B.cDesCarPer ,  Area = R.cDesAreaCmac ,
		Zona = ISNULL(Z.Zona,'')
INTO #curTab03			-- DROP TABLE #curTab03
FROM #curTab02 A
	LEFT JOIN SIPTAreaCmac RR
		ON RR.cCodAreaCmac = A.Gerencia
	LEFT JOIN SIPTCARGOPER BB
		ON BB.cCodGruPer = A.CodGer	

	LEFT JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = A.cCodAreaCmac
	LEFT JOIN SIPTCARGOPER B
		ON B.cCodGruPer = A.cCodGruPer 	
	LEFT JOIN #curRegional Z
		ON 	Z.UsuJR = A.CodUsuApr
--WHERE A.cCodSolCre = '0020114712'
ORDER BY A.Anio, A.Mes

-- SELECT * FROM #curTab03

-- (168,255 row(s) affected)


SELECT  
		Anio, Mes, NombreMes, Dia, CodCredito = cCodCtaCre, CodSolicitud = cCodSolCre, FechaSolicitud, FechaTasaEsp, 
		FechaDesem, cTipTasCom,	TasaSolic,	TasaEspec,	TasaDesembol, Moneda, TipoCambio, MontoSolicSoles, MontoAprobadoSoles,
		MontoDesembolsadoSoles, cCodTipTas, cDesCorta, nJerAprTas, cNivAprTas, 
		CodUsuApr, NombreGerente, 
		CargoGer = ISNULL(RTRIM(CargoGerente) + ' ' + RTRIM(Zona),''), 
		AreaGer = ISNULL(RTRIM(AreaGerencia) + ' ' + RTRIM(Zona),''), 		
		CodAsesor, NombreAsesor, Cargo = RTRIM(Cargo) + ' ' + RTRIM(Zona), Area = RTRIM(Area) + ' ' + RTRIM(Zona) 			
		
INTO #curTab04		-- DROP TABLE #curTab04
FROM #curTab03
--WHERE cCodSolCre = '0020114712'
ORDER BY Anio, Mes, Dia
	

/*
	SELECT * FROM #curTab04		
	SELECT * FROM SIPMPersonal
	WHERE cCodPerson = 'TCHUPA'

	SELECT * FROM SIPTAreaCmac R
	SELECT * FROM SIPTCARGOPER B
*/

SELECT Z.nCodZona, Z.cAbrZona, P.cCodOficin, O.cDesOficin, P.cCodPerson, P.cNomPerson
INTO #curOficina		-- DROP TABLE #curOficina
FROM SIPMPersonal P
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] G
		ON G.cCodOficin = O.cCodOficin AND G.lEstZonOfi = '1'
	INNER JOIN [GentZonas] Z
		ON Z.nCodZona = G.nCodZona	
WHERE P.cCodPerson IN (SELECT CodAsesor FROM #curTab04)
ORDER BY Z.cAbrZona, P.cCodOficin

/*
	SELECT * FROM #curOficina
	SELECT * FROM #curTab04 
*/


SELECT A.* , B.nCodZona, B.cAbrZona, B.cCodOficin, B.cDesOficin
INTO #curTab05
FROM #curTab04 A
	LEFT JOIN #curOficina B
		ON B.cCodPerson = A.CodAsesor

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
WHERE CargoGer = 'JEFE DE NEGOCIOS REGIONALES LIMA SUR'

UPDATE #curTab05
SET nCodZona = 2 ,cAbrZona = 'CENTRO' , cCodOficin = 999, cDesOficin = 'CENTRO'				
WHERE CargoGer = 'JEFE DE NEGOCIOS REGIONALES CENTRO'

UPDATE #curTab05
SET nCodZona = 3 ,cAbrZona = 'CENTRO ORIENTE' , cCodOficin = 999, cDesOficin = 'CENTRO ORIENTE'				
WHERE CargoGer = 'JEFE DE NEGOCIOS REGIONALES CENTRO ORIENTE'

UPDATE #curTab05
SET nCodZona = 4 ,cAbrZona = 'LIMA NORTE' , cCodOficin = 999, cDesOficin = 'LIMA NORTE'				
WHERE CargoGer = 'JEFE DE NEGOCIOS REGIONALES LIMA NORTE'

UPDATE #curTab05
SET nCodZona = 5 ,cAbrZona = 'SELVA CENTRAL' , cCodOficin = 999, cDesOficin = 'SELVA CENTRAL'				
WHERE CargoGer = 'JEFE DE NEGOCIOS REGIONALES SELVA CENTRAL'

UPDATE #curTab05
SET nCodZona = 6 ,cAbrZona = 'CENTRO SUR' , cCodOficin = 999, cDesOficin = 'CENTRO SUR'				
WHERE CargoGer = 'JEFE DE NEGOCIOS REGIONALES CENTRO SUR'

UPDATE #curTab05
SET nCodZona = 7 ,cAbrZona = 'SUR' , cCodOficin = 999, cDesOficin = 'SUR'				
WHERE CargoGer = 'JEFE DE NEGOCIOS REGIONALES SUR'


SELECT 
		Anio, Mes, NombreMes, Dia, CodCredito, CodSolicitud, FechaSolicitud, FechaTasaEsp, FechaDesem, cTipTasCom, TasaSolic,
		TasaEspec, TasaDesembol, Moneda, TipoCambio, MontoSolicSoles, MontoAprobadoSoles, MontoDesembolsadoSoles, cCodTipTas, 
		cDesCorta, cNivAprTas, CodUsuApr, NombreGerente, CargoGer, AreaGer, CodAsesor, NombreAsesor, Cargo, Area, 
		cAbrZona, cDesOficin
FROM #curTab05		--	DROP TABLE #curTab05
ORDER BY Anio, Mes, Dia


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


