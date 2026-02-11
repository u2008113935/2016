
/*

SELECT TOP 10 * --TPR
FROM [DETSBS]



SELECT TCRI
FROM [DETSBS]
GROUP BY TCRI


SELECT TCRI
FROM [DETSBS]
WHERE TCRI = 'CRED. HIPOTECARIOS PARA VIVIENDA'
-- (3,048 row(s) affected)



SELECT A.*
FROM [DETSBS] A
	INNER JOIN KPYMCRECONVEN B
		ON B.cCodCtaCre = A.CCR		
WHERE B.cCodTipCre = '04'
	--TCRI = 'CRED. HIPOTECARIOS PARA VIVIENDA'


SELECT cCodTipCre, cDesTipCre
FROM KPYTSUBTIPCRE
WHERE lEstado = '1'
GROUP BY cCodTipCre, cDesTipCre

*/

SET LANGUAGE SPANISH;


SELECT  
		Anio = YEAR(A.dFecDesCre), Mes = MONTH(A.dFecDesCre), NombreMes =  DATENAME (MONTH,A.dFecDesCre) ,
		CodigoCredito = D.CCR, MontoOtorgado = D.MORG, -- D.FOT, 
		STC.cDesTipCre AS 'TipoCredito', STC.cDesSubTip AS 'SubTipoCredito'	,STC.cDesProCre AS 'ProductoCrediticio', 			 
		STC.cDesSubcRE AS 'SubProductoCrediticio' ,
		FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10),		
		FecConstitGarantia = ISNULL(LEFT(CAST(V.dFecConsGar AS DATE),10),''), 
		FecFinProyecto = 
			CASE T.cCodTipBie
				WHEN '01' THEN ''
				WHEN '02' THEN ISNULL(LEFT(CAST(V.dFecConsGar AS DATE),10),'')
			ELSE '' END, 
		FecEntregaInmueble = 
			CASE T.cCodTipBie
				WHEN '01' THEN ''
				WHEN '02' THEN ISNULL(LEFT(CAST(V.dFecConsGar AS DATE),10),'')
			ELSE '' END, 
		Modalidad = 
		CASE T.cCodTipBie
			WHEN '01' THEN 'BIEN FUTURO'
			WHEN '02' THEN 'BIEN TERMINADO'
		ELSE 'NO REGISTRA' END,
		CodigoCliente = D.CCL, --B.cCodCliente, 
		NombreCliente = C.cNomCliente, --B.cCodLinCre , 
		G.cCodTipGar, DescrGarantia = GG.cdestipgar , G.cCodGarCli, --A.cCodSolCre, 
		EstadoGarantia = E.cDescriEst ,
		CodigoGarante = G.cCodCliente, NombreGarante = CC.cNomCliente ,
		Direccion = DD.cDirCliente	,Referencia = DD.cDirCliRef ,
		NombreZona = Z.cNomZona , DE.cNomDepart , PR.cNomProvin , DI.cNomDistri				

--INTO #curTab00   -- DROP TABLE #curTab00 
FROM [DETSBS] D
	INNER JOIN KPYMCRECONVEN A
		ON A.cCodCtaCre = D.CCR		
	INNER JOIN GENMCRECLI B 
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente	
	LEFT JOIN KPYDGarLinCre G	
		ON G.cCodLinCre = B.cCodLinCre 	AND G.cCodTipGar != 'PEFIS'	AND G.cCodEstGar = 'A' 
	LEFT JOIN CMACHYOCLI.DBO.CliMGarFisHipCli V
		ON V.ccodcliente = G.cCodCliente AND V.cCodGarCli = G.cCodGarCli 
	LEFT JOIN KPYDDatAdiHip T
		ON T.cCodSolCre = A.cCodSolCre
	LEFT JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CC 
		ON CC.cCodCliente = G.cCodCliente	
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
		AND A.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'

	LEFT JOIN CMACHYOCLI..CLIDDirGarant DD
		ON DD.cCodCliente = G.cCodCliente AND DD.cCodGarCli = G.cCodGarCli 
	INNER JOIN GENTDepartame DE
		ON DE.cCodDepart = DD.cCodDepart
	INNER JOIN GENTProvincia PR
		ON PR.cCodProvin = DD.cCodProvin AND PR.cCodDepart = DD.cCodDepart
	INNER JOIN GENTDistrito DI 
		ON DI.cCodDistri = DD.cCodDistri AND DI.cCodDepart = DD.cCodDepart AND DI.cCodProvin = DD.cCodProvin
	INNER JOIN GENTZona Z
		ON Z.cCodZona = DD.cCodZona 
		AND Z.cCodDepart = DD.cCodDepart AND Z.cCodProvin = DD.cCodProvin AND Z.cCodDistri = DD.cCodDistri
	INNER JOIN KPYTEstGarLin E
		ON E.cCodEstGar = G.cCodEstGar
	INNER JOIN GENDGarantia GG
		ON GG.ccodgarant = G.cCodTipGar AND GG.lconestado = 1

WHERE A.cCodTipCre = '04' 	
	AND A.dFecDesCre >= '20160501' AND A.dFecDesCre <= '20160831'
	--AND V.dFecConsGar >= A.dFecDesCre
	--AND T.cCodTipBie = '01' 	
	--AND C.cNomCliente LIKE '%WITTING%TRUJILLO%STACY%'
ORDER BY A.dFecDesCre

-- 310

/*

SELECT *
FROM GENDGarantia
WHERE lconestado = 1
		and ccodgarant LIKE '%RPHIP%'

SELECT *
FROM CMACHYOCLI_201603.dbo.[CLIMCLIENTES] C 
WHERE C.cNomCliente LIKE '%WITTING%TRUJILLO%STACY%'

SELECT T.*
FROM KPYDDatAdiHip T


SELECT T.cCodTipBie
FROM KPYDDatAdiHip T
GROUP BY T.cCodTipBie

-- cCodCliente = '107023632065'

SELECT *
FROM KPYDGarLinCre
WHERE cCodLinCre = '0150021539'
--cCodCliente = '107023632065'


SELECT A.cCodCtaCre ,B.cCodCliente, B.cCodLinCre
FROM KPYMCRECONVEN A		
	INNER JOIN GENMCRECLI B 
		ON B.cCodCtaCre = A.cCodCtaCre
WHERE B.cCodCliente = '107023632065'

-- cCodCtaCre = '107015101002084578'

SELECT * FROM [DETSBS] WHERE CCR = '107015101002084578'

*/

-- (274 row(s) affected)

-- (568 row(s) affected)

-- (955 row(s) affected)

-- Código de tipo de bien. (01->bien futuro,02->bien terminado.)

/*

		SELECT dFecConsGar,*
		FROM CMACHYOCLI_201603.DBO.CliMGarTitValCli 
		WHERE ccodcliente = '107020774630'
		

		SELECT dFecConsGar,*
		FROM CMACHYOCLI_201603.DBO.CliMGarFisHipCli
		WHERE ccodcliente = '107020774630'
				
		SELECT *
		FROM KPYDGarLinCre G	
		WHERE ccodcliente = '107021313582'

SELECT cCodTipBie,*
FROM KPYDDatAdiHip 

SELECT cCodTipBie
FROM KPYDDatAdiHip 
GROUP BY cCodTipBie


-- (2,786 row(s) affected) 
-- (2,861 row(s) affected)


-- DROP TABLE #curTab00


SELECT * FROM KPYDGarLinCre
WHERE cCodCliente = '107016056339' 
	AND cCodLinCre = '0200039542'
	AND cCodEstGar = 'A'


SELECT *
FROM GENDGARANTIA
WHERE ccodgarant IN ('PEFIS','RPHIP')

SELECT TOP 10 * FROM KPYDGarLinCre
SELECT TOP 10 * FROM GENDGARANTIA

*/


/***********************************************************************************************************************************************************************************************
*	Copyright © 2009 CMAC Huancayo -. All rights reserved.  
*                                           
*	Objetivo:				Retrorna los datos de las garantias de titulo valor
*  
*	Escrito por: 			PEREZ PEREZ, JOSE JESUS
*	Email/Movil/Phone:		operez@cajahuancayo.com.pe	
*  
*	Fecha creación:			2009.07.01
*  
*	Sistema / Modulo:	VITALIS / CREDITOS
*
*	Modificaciones:
*			Fecha   		Responsable   	Motivo
*
*	Sintaxis de ejemplo:  
		KPY_RetDatTitval_sp
			@x_cCodCliente = '107010252826',  
			@x_cCodGarCli = '001'

*
***********************************************************************************************************************************************************************************************/  

/*

CREATE PROCEDURE [dbo].[KPY_RetDatTitval_sp]     
	@x_cCodCliente CHAR(12),  
	@x_cCodGarCli  CHAR(3)  
  
AS  

SET NOCOUNT ON 

SELECT	cCodCliente,cCodGarCli,cCodISIN,cCodTipEmi,cCodDeuVin,
		cCodGarCom,dFecConsGar,dFecVenGar,cPlaLiqGar,dFecUltVal,
		cMonedaGar,cMonedaIndGar,cPlaClaExtGar,cCodEmpClaExt,
		cCodClaRieExt,dFecUltClaExt,lTipCtaGar,cCodCuenta
FROM CMACHYOCLI.DBO.CliMGarTitValCli
WHERE	ccodcliente = @x_ccodcliente 
		AND ccodgarcli = @x_ccodgarcli  

*/

