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

SELECT  A.cCodTipPro, ProductoAhorro = B.cDesTipPro, 		
		Cuenta = A.cCodCuenta, CodigoCliente = A.cCodCliente, A.cCodEstCta, 
		EstadoCuenta = D.cDesEstCta,
		FechaApertura = LEFT(CAST(A.dFecApeCta AS DATE),10), 
		FechaCancelac = ISNULL(LEFT(CAST(A.dFecCanCta AS DATE),10),''), A.cCodOficin, 
		Oficina = O.cDesOficin
INTO #curListPasiva
FROM SOFCMACHYO_DIARIO_NOCHE.dbo.AHOMCUENTA A
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipProduc B
		ON A.cCodTipPro = B.cCodTipPro
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTEstCta D
		ON D.cCodEstCta = A.cCodEstCta
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin 	
WHERE	A.cCodEstCta IN ('A','B') AND 
		A.cCodCliente IN (
		SELECT DISTINCT C.cCodCliente
		FROM [KPYMCRECONVEN] A 
			INNER JOIN [GENMCRECLI] B 
				ON B.cCodCtaCre = A.cCodCtaCre
			INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
				ON C.cCodCliente = B.cCodCliente	
		WHERE A.cEstCreCon = 'G' )
ORDER BY A.dFecApeCta, A.cCodCliente

-- (92,487 row(s) affected)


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

*/

SELECT  A.cCodTipPro, A.ProductoAhorro, B.cCodTipSub, SubProductoAhorro = C.cDesTipAho,
		A.Cuenta, A.CodigoCliente, A.cCodEstCta, A.EstadoCuenta,
		A.FechaApertura, A.FechaCancelac, A.cCodOficin, A.Oficina 
INTO #curListPasiva02
FROM  #curListPasiva A
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHODCtaAhorro] B
		ON B.cCodCuenta = A.Cuenta
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipSubPro C
		ON C.cCodTipSub = B.cCodTipSub
WHERE A.cCodTipPro = '21' AND C.cCodTipSub IN ('01','03','12')

UNION ALL

SELECT  A.cCodTipPro, A.ProductoAhorro, B.cCodTipSub, SubProductoAhorro = C.cDesTipAho,
		A.Cuenta, A.CodigoCliente, A.cCodEstCta, A.EstadoCuenta,
		A.FechaApertura, A.FechaCancelac, A.cCodOficin, A.Oficina 
FROM  #curListPasiva A
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHODCtaPlaFij] B
		ON B.cCodCuenta = A.Cuenta
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipSubPro C
		ON C.cCodTipSub = B.cCodTipSub
WHERE A.cCodTipPro = '22' 

UNION ALL

SELECT  A.cCodTipPro, A.ProductoAhorro, B.cCodTipSub, SubProductoAhorro = C.cDesTipAho,
		A.Cuenta, A.CodigoCliente, A.cCodEstCta, A.EstadoCuenta,
		A.FechaApertura, A.FechaCancelac, A.cCodOficin, A.Oficina 
FROM  #curListPasiva A
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHOMCuentaCts] B
		ON B.cCodCuenta = A.Cuenta
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipSubPro C
		ON C.cCodTipSub = B.cCodTipSub
WHERE A.cCodTipPro = '23' 

UNION ALL

SELECT  A.cCodTipPro, A.ProductoAhorro, B.cCodTipSub, SubProductoAhorro = C.cDesTipAho,
		A.Cuenta, A.CodigoCliente, A.cCodEstCta, A.EstadoCuenta,
		A.FechaApertura, A.FechaCancelac, A.cCodOficin, A.Oficina 
FROM  #curListPasiva A
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.[dbo].[AHODCtaProgra] B
		ON B.cCodCuenta = A.Cuenta
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.AHOTTipSubPro C
		ON C.cCodTipSub = B.cCodTipSub
WHERE A.cCodTipPro = '24' 


SELECT	ProductoAhorro, SubProductoAhorro, Cuenta, CodigoCliente, EstadoCuenta, FechaApertura,
		CodOficina = cCodOficin, Oficina	
FROM #curListPasiva02
ORDER BY FechaApertura, CodigoCliente

--(92,465 row(s) affected)

/*
	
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