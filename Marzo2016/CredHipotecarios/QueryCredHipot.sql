/*
SELECT *
FROM CreditoHipotecario2015


SELECT *
FROM CredHipoDet

-----------------------------------------------

SELECT TOP 2 *
FROM CreditoHipotecario2015

SELECT TOP 2 *
FROM CredHipoDet

*/

SELECT  A.*, 
		BB.Producto, FechaDesembolso = LEFT(CAST(BB.FechaDesembolso AS DATE),10),
		BB.Destino, BB.Distrito, BB.Provincia, BB.Departamento, C1.cDirCliente,
		BB.EstadoGarantia, 
		SituacionGarantia = ISNULL(BB.SituacionGarantia,''), 
		--CLI.cCodLinCre, 
		B.cCodTipGar, B.cCodGarCli,
		FechaConstitGarantRRPP = LEFT(CAST(C.dFecConsGar AS DATE),10) , C1.cCodCliente, TitularGarantia = C1.cNomCliente
		,Direccion = D.cDirCliente	,--Referencia = D.cDirCliRef ,
		NombreZona = Z.cNomZona 		
		,DE.cNomDepart ,PR.cNomProvin ,DI.cNomDistri	
FROM CredHipoDet A
	INNER JOIN CreditoHipotecario2015 BB
		ON BB.DocumentoIdentidad = A.NroDocumento   
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[GENMCRECLI] CLI 
		ON CLI.cCodCtaCre COLLATE SQL_Latin1_General_CP1_CI_AS = A.CodigoCredito
	--INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] W
		--ON W.cCodCliente COLLATE SQL_Latin1_General_CP1_CI_AS = A.CodigoCliente
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.KPYDGarLinCre B	
		ON CLI.cCodLinCre = B.cCodLinCre			
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.DBO.CliMGarFisHipCli C
		ON C.cCodCliente = B.cCodCliente
		AND C.cCodGarCli = B.cCodGarCli 
		AND C.dFecConsGar IS NOT NULL				
	INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C1 
		ON C1.cCodCliente = B.cCodCliente
	LEFT JOIN HYO00402.CMACHYOCLI_MANIANA.DBO.CLIMGarCliente G
		ON G.cCodCliente = B.cCodCliente 
		AND G.cCodTipGar = B.cCodTipGar AND G.cCodGarCli = B.cCodGarCli
	LEFT JOIN HYO00402.CMACHYOCLI_MANIANA.DBO.CLIDDirGarant D
		ON D.cCodCliente = B.cCodCliente AND D.cCodGarCli = B.cCodGarCli 
	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTDepartame DE
		ON DE.cCodDepart = D.cCodDepart
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTProvincia PR
		ON PR.cCodProvin = D.cCodProvin AND PR.cCodDepart = D.cCodDepart
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTDistrito DI 
		ON DI.cCodDistri = D.cCodDistri AND DI.cCodDepart = D.cCodDepart AND DI.cCodProvin = D.cCodProvin
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTZona Z
		ON Z.cCodZona = D.cCodZona 
		AND Z.cCodDepart = D.cCodDepart AND Z.cCodProvin = D.cCodProvin AND Z.cCodDistri = D.cCodDistri
	
WHERE B.cCodEstGar = 'A'			
ORDER BY A.Anio,A.Mes


 
          
