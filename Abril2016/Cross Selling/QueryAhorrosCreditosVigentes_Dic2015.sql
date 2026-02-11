/*
	BD de clientes que tengan cuentas de ahorros y otros servicios , y que no cuenten con ningun tipo
	de credito vigente (que nunca hayan tenido credito).
	
	cLIENTES DE AHORRO QUE HAYAN TENIDO Algun tipo de credito CANCELADO.

*/

/*

SELECT DISTINCT C.cCodCliente
	/*
	C.cCodCliente, A.cCodCtaCre, A.cEstCreCon, A.cCodTipCre, A.dFecDesCre, A.dFecCulCre
	*/
FROM [KPYMCRECONVEN] A 
	INNER JOIN [GENMCRECLI] B 
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente	
WHERE A.cEstCreCon = 'G'
ORDER BY C.cCodCliente, A.dFecDesCre
-- (1,581,395 row(s) affected)
-- (483,858 row(s) affected)

*/

SELECT  
	TOP 10
	A.cCodTipPro, ProductoAhorro = B.cDesTipPro, 		
	Cuenta = A.cCodCuenta, CodigoCliente = A.cCodCliente, --A.cCodEstCta, 
	EstadoCuenta = D.cDesEstCta,
	FechaApertura = LEFT(CAST(A.dFecApeCta AS DATE),10), 
	FechaCancelac = ISNULL(LEFT(CAST(A.dFecCanCta AS DATE),10),''), A.cCodOficin, 
	Oficina = O.cDesOficin
--INTO #curListPasiva
FROM AHOMCUENTA A
	INNER JOIN AHOTTipProduc B
		ON A.cCodTipPro = B.cCodTipPro
	INNER JOIN AHOTEstCta D
		ON D.cCodEstCta = A.cCodEstCta
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin 	
WHERE	A.cCodEstCta IN ('A','B') AND 
		A.cCodCliente IN (
		SELECT DISTINCT C.cCodCliente
		FROM [KPYMCRECONVEN] A 
			INNER JOIN [GENMCRECLI] B 
				ON B.cCodCtaCre = A.cCodCtaCre
			INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C 
				ON C.cCodCliente = B.cCodCliente	
		WHERE A.cEstCreCon IN ('F','H') )
ORDER BY A.dFecApeCta, A.cCodCliente

-- (54,489 row(s) affected)


/*

DROP TABLE #curListPasiva

SELECT *
FROM SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipProduc

SELECT *
FROM SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTEstCta

SELECT TOP 10 cCodTipPro,*
FROM SOFCMACHYO_DIARIO_NOCHE.dbo.AHOMCUENTA A

SELECT *
FROM SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipSubPro
ORDER BY cCodTipPro

SELECT TOP 1 * FROM SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHODCtaAhorro] B
SELECT TOP 1 * FROM SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipSubPro C

SELECT TOP 1 * FROM AHODCtaAhorro

SELECT LEN(cCodCuenta) FROM AHODCtaAhorro 


SELECT * FROM KPYGARFIA
 

SELECT * FROM KPYMCRECARFIA 
WHERE cCodCliente IN ()


*/

SELECT  A.cCodTipPro, A.ProductoAhorro, B.cCodTipSub, SubProductoAhorro = C.cDesTipAho,
		A.Cuenta, A.CodigoCliente, --A.cCodEstCta, A.EstadoCuenta,
		A.FechaApertura, A.FechaCancelac, A.cCodOficin, A.Oficina 
INTO #curListPasiva02
FROM  #curListPasiva A
	INNER JOIN [AHODCtaAhorro] B
		ON B.cCodCuenta = A.Cuenta
	INNER JOIN AHOTTipSubPro C
		ON C.cCodTipSub = B.cCodTipSub
WHERE A.cCodTipPro = '21' AND C.cCodTipSub IN ('01','03','12')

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


SELECT	A.ProductoAhorro, A.SubProductoAhorro, A.Cuenta, A.CodigoCliente, --EstadoCuenta, 
		A.FechaApertura, CodOficina = A.cCodOficin, A.Oficina, Zona = G.cDesZona	
INTO #curListPasiva03
FROM #curListPasiva02 A
	INNER JOIN [Gentofizonas] F
		ON F.cCodOficin = A.cCodOficin and F.lEstZonOfi = '1'
	INNER JOIN [GentZonas] G
		ON G.nCodZona = F.nCodZona		
ORDER BY A.FechaApertura, A.CodigoCliente

--(54,482 row(s) affected)


SELECT  Zona = ISNULL(Zona,'CO'), CodOficina = ISNULL(CodOficina,'CO'), Oficina = ISNULL(Oficina,'CO'), 
		ClientesAhorroCreditoVigente  = COUNT(DISTINCT (CodigoCliente))
FROM #curListPasiva03
GROUP BY GROUPING SETS((Zona, CodOficina, Oficina),())
ORDER BY Zona, CodOficina, Oficina


/*
	
	DROP TABLE #curListPasiva03
	DROP TABLE #curListPasiva02
	DROP TABLE #curListPasiva

*/

-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------

/*
SELECT TOP 10 *
FROM SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHODCtaAhorro] F
       INNER JOIN SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHOMCUENTA] C
             ON F.cCodCuenta = C.cCodCuenta
       INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipSubPro DETA
             ON F.cCodTipSub = DETA.cCodTipSub
WHERE C.cCodEstCta NOT IN ('X','C')
       AND C.cCodTipPro = '21'

 
 
SELECT TOP 100 *
FROM   SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHODCtaPlaFij] F
       INNER JOIN SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHOMCUENTA] C
             ON F.cCodCuenta = C.cCodCuenta
       INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipSubPro DETA
             ON F.cCodTipSub = DETA.cCodTipSub
WHERE  C.cCodEstCta NOT IN ('X','C')
       AND C.cCodTipPro = '22'

 
SELECT  TOP 10 *
FROM SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHOMCuentaCts] F
       INNER JOIN SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHOMCUENTA] C
             ON F.cCodCuenta = C.cCodCuenta
       INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipSubPro DETA
             ON F.cCodTipSub = DETA.cCodTipSub
WHERE C.cCodEstCta NOT IN ('X','C')
       AND C.cCodTipPro = '23'
       --AND C.cCodMoneda = '1'

 
SELECT TOP 10 *
FROM SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHODCtaProgra] F
       INNER JOIN SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHOMCUENTA] C
             ON F.cCodCuenta = C.cCodCuenta
       INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipSubPro DETA
             ON F.cCodTipSub = DETA.cCodTipSub
WHERE C.cCodEstCta NOT IN ('X','C')
       AND C.cCodTipPro = '24'

*/