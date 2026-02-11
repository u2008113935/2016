

/*
	Buenas Noches:
	Estimados Señores:
	Reciban un cordial saludo y solicitarles la elaboración de la data de nuestros clientes de acuerdo a los 
	siguientes parámetros: 
	- NOMBRE COMPLETO/RAZÓN SOCIAL 	- AGENCIA 	- RUC  	- DIRECCIÓN DE DOMICILIO 	-DIRECCIÓN DEL NEGOCIO
	-TELEFONOS Y CELULARES 	- DESTINO COMPRA DE ACTIVO FIJO: 
																A.- CREDIRUEDAS
																B.- TERRENO/LOCALES COMERCIALES/DEPOSITOS.
																C.-  EMPRESARIAL - ACTIVO FIJO
	
*/



SELECT  
	A.cCodCtaCre, B.cCodCliente, A.cCodSolCre , A.cCodOficin, A.cCodDesCre , 
	B.cCondicCon,	A.cCodUsuAna,						
    FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10)
INTO #curLisSalPro 
FROM	KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre	
WHERE A.CESTCRECON IN ('F','H','G')		
		
-- DROP TABLE #curLisSalPro

-- SELECT * FROM #curLisSalPro
-- (2,102,161 row(s) affected)

CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCliente_IXN ON #curLisSalPro(cCodCliente)
CREATE NONCLUSTERED INDEX #curLisSalPro_cCodCtaCre_IXN ON #curLisSalPro(cCodCtaCre)

SELECT  TOP 1 			
		cCodCtaCre, cCodCliente, cCodSolCre, cCodOficin, cCodDesCre, FechaDesembolso 
INTO #curLisSalPro01
FROM #curLisSalPro
ORDER BY cCodCliente

DELETE FROM #curLisSalPro01

-- SELECT * FROM #curLisSalPro01

-- DROP TABLE #curLisSalPro01
-------------------------------------------------------------------------------------------------------

DECLARE @cCodCliente CHAR(12)			  		
			
DECLARE cCursor89 CURSOR FOR	
		
	SELECT DISTINCT cCodCliente FROM #curLisSalPro				

OPEN cCursor89
FETCH cCursor89 INTO @cCodCliente
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #curLisSalPro01
	SELECT   			
		cCodCtaCre, cCodCliente, cCodSolCre, cCodOficin, cCodDesCre, FechaDesembolso 
	FROM #curLisSalPro
	WHERE FechaDesembolso IN (SELECT MAX(FechaDesembolso) FROM #curLisSalPro WHERE cCodCliente = @cCodCliente)
			AND cCodCliente = @cCodCliente

FETCH cCursor89 INTO @cCodCliente
END
CLOSE cCursor89
DEALLOCATE cCursor89

-------------------------------------------------------------------------------------------------------

/*
SELECT * FROM #curLisSalPro01
ORDER BY cCodCliente
*/

CREATE NONCLUSTERED INDEX #curLisSalPro01_cCodCliente_IXN ON #curLisSalPro01(cCodCliente)

SELECT  DISTINCT 			
		cCodCtaCre, cCodCliente, cCodSolCre, cCodOficin, cCodDesCre, FechaDesembolso 
INTO #curLisSalPro02
FROM #curLisSalPro01
ORDER BY cCodCliente

DROP TABLE #curLisSalPro02
-- (642,612 row(s) affected)

CREATE NONCLUSTERED INDEX #curLisSalPro02_cCodCliente_IXN ON #curLisSalPro02(cCodCliente)

-- DROP TABLE #curLisSalPro02

/*

SELECT * FROM #curLisSalPro02
WHERE cCodCliente = '107010718479'
ORDER BY cCodCliente 


SELECT  cCodCliente, COUNT(cCodCliente)
FROM #curLisSalPro02
GROUP BY cCodCliente
HAVING COUNT(cCodCliente) > 1
ORDER BY COUNT(cCodCliente) ASC 


SELECT   
		cCodCliente, cCodModCre, cCodOficin, cCodDesCre, FechaDesembolso
FROM #curLisSalPro02
WHERE cCodCliente = '107010718479'
ORDER BY cCodCliente 


SELECT  C.cCodTipDocId
FROM CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
GROUP BY C.cCodTipDocId


SELECT   
		cCodCliente, cCodModCre, cCodOficin, cCodDesCre, FechaDesembolso
FROM #curLisSalPro02
WHERE cCodCliente = '107010718479'
ORDER BY cCodCliente 

*/

SELECT   
		--A.cCodCtaCre, A.cCodSolCre, 
		A.cCodCliente, C.cNomCliente, NroDocumento = C.cNroDocTri, 
		cCodTipDocId = ISNULL(C.cCodTipDocId,'9'), TipoDocumento = 'RUC',
		TipoPersona = PC.cDesClaPer, 		
		A.cCodDesCre, DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA'),		
		Telefono = ISNULL(C.cNroTelPer,''), Direccion = C.cDirCliente, 
		Departamento = ISNULL(DE.cNomDepart,DE1.cNomDepart) , Provincia = ISNULL(PR.cNomProvin,PR1.cNomProvin) , 
		Distrito = ISNULL(DI.cNomDistri,DI1.cNomDistri) ,							 				
		A.FechaDesembolso , A.cCodOficin, Oficina = O.cDesOficin
FROM #curLisSalPro02 A
	LEFT JOIN CMACHYOCLI_MANIANA.dbo.CLIMPERJUR PJ
		ON PJ.cCodCliente = A.cCodCliente
	LEFT JOIN CMACHYOCLI_MANIANA.dbo.CLIMPERNAT PN 
		ON PN.cCodCliente = A.cCodCliente
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente = A.cCodCliente
	LEFT JOIN GENTClaPersona PC
		ON PC.cCodClaPer = C.cCodClaPer AND PC.lConEstado = 1
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = 1		
		 														
	LEFT JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = A.cCodDesCre AND D2.lConEstado = 1   	 

	LEFT JOIN GENTDepartame DE
		ON DE.cCodDepart = PJ.cCodDepOri
	LEFT JOIN GENTProvincia PR
		ON PR.cCodProvin = PJ.cCodProOri AND PR.cCodDepart = PJ.cCodDepOri
	LEFT JOIN GENTDistrito DI 
		ON DI.cCodDistri = PJ.cCodDisOri AND DI.cCodProvin = PJ.cCodProOri AND DI.cCodDepart = PJ.cCodDepOri 

	LEFT JOIN GENTDepartame DE1
		ON DE1.cCodDepart = PN.cCodDepNac
	LEFT JOIN GENTProvincia PR1
		ON PR1.cCodProvin = PN.cCodProNac AND PR1.cCodDepart = PN.cCodDepNac
	LEFT JOIN GENTDistrito DI1 
		ON DI1.cCodDistri = PN.cCodDisNac AND DI1.cCodProvin = PN.cCodProNac AND DI1.cCodDepart = PN.cCodDepNac 

WHERE   C.cNroDocTri != ''
		AND D2.cDescriDes LIKE 'ACTIVO%FIJO%'
ORDER BY A.cCodCliente 

-- ( 1,792 row(s) affected)
-- (12,084 row(s) affected)



SELECT TOP 5 * FROM CMACHYOCLI_MANIANA.dbo.CLIMCLIENTES C 
SELECT TOP 5 * FROM CMACHYOCLI_MANIANA.dbo.CLIMPERNAT PN 
SELECT TOP 5 * FROM CMACHYOCLI_MANIANA.dbo.CLIMPERJUR PJ 

SELECT * FROM KPYTTipDesCre DD WHERE lEstTipDes = 1				   
SELECT * FROM KPYTDesCreCon D2 WHERE lConEstado = 1  AND cDescriDes LIKE 'ACTIVO%FIJO%'
SELECT * FROM KPRTEstCredito
SELECT * FROM GENTTipDocIde


/*
	DROP TABLE #curLisSalPro02
	DROP TABLE #curLisSalPro01
	DROP TABLE #curLisSalPro

*/