/*

SELECT * FROM IngresoClienteOficina 

SELECT TOP 5 * FROM HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		--ON CLIM.cCodCliente = CLI.cCodCliente

*/

	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre


SELECT TOP 5 * FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENMCRECLI

SELECT TOP 5 * FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KPYMCRECONVEN


SELECT 
	CodigoExpeciente =  E.cCodExpCli , B.cCodCliente, C.cNomCliente, A.cCodOficin, Oficina = O.cDesOficin	
INTO #curTab01
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYMCRECONVEN] A 
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GENMCRECLI] B
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'	
	LEFT JOIN [HYO00402].CMACHYOCLI_MANIANA.DBO.CLIDExpediente E
		ON E.cCodClient = B.cCodCliente
WHERE B.cCodCliente COLLATE SQL_Latin1_General_CP1_CI_AS IN (SELECT CodigoCliente FROM IngresoClienteOficina)
	AND A.cCodOficin = '002' AND E.CTIPEXPCLI = 'K' AND E.lconEstado = 1 
ORDER BY B.cCodCliente

-- 120

/*
	SELECT * FROM #curTab01
	ORDER BY cCodOfiMod ASC

	SELECT * FROM IngresoClienteOficina 
*/

SELECT * FROM #curTab01


SELECT  B.CodigoExpeciente, A.CodigoCliente, B.cNomCliente, A.MontoIgresoNeto, A.Empleador,
		Oficina = B.cCodOficin + ' - ' + B.Oficina
FROM IngresoClienteOficina A 
	INNER JOIN #curTab01 B
		ON B.cCodCliente COLLATE SQL_Latin1_General_CP1_CI_AS = A.CodigoCliente 
ORDER BY A.CodigoCliente


-- DROP TABLE #curTab01

