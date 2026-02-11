

/*

SELECT  TOP 2
		A.CCODSBS, A.CAPEPAT, A.CAPEMAT, A.CAPECAS,A.CPRINOM,A.CSEGNOM, A.CNUDOCI, 
		A.NCANENT ,A.NPORCAL0, A.NPORCAL1, A.NPORCAL2, A.NPORCAL3, A.NPORCAL4, 
		A.CCLAFIN,B.CCODEMP, B.CTIPCRE, B.CCTACON, B.NSALDOS, B.CCALEMP,				
		C.cCodIFI, C.cNomIFI
FROM [HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae A	
	INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.urirccsal B	
		ON A.CCODSBS = B.CCODSBS
	INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.URIRCCMIFI C	
		on C.cCodIFI = B.cCodEmp and C.lConEstado = 1	
WHERE LEFT(B.Cctacon, 4) 
			IN ('1411','1413', '1414','1415','1416','1421','1423','1424','1425','1426')					
		AND A.CNUDOCI IN (SELECT DISTINCT  FROM  )	

*/

SELECT	CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, CodSBS= CLIM.cCodSbs,
		CLIM.cNroDocIde, CRE.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cDesZona,	
		CodigoCredito = CRE.cCodCtaCre, TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, 
		ProductoCrediticio = STC.cDesProCre, SubProductoCrediticio = STC.cDesSubcRE  												
FROM [KPYMCRECONVEN] CRE 
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona
WHERE CRE.cEstCreCon IN ('F','H')
	-- AND CLIM.cNroDocIde IN ()	
	AND CRE.cCodCtaCre IN (
	)
ORDER BY CLIM.cNomCliente