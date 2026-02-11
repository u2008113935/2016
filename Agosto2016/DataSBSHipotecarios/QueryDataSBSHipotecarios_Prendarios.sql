
/*
	
	CAMPOS NOMBRE DEL CLIENTE, AGENCIA Y ZONA

*/


SET LANGUAGE spanish;

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij --, LEFT(CAST(dFecTipCam AS DATE),10)
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-08' -- LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij )


SELECT 
	   A.cCodCtaKpr, B.cCodCliente, NombreCliente = C.cNomCliente ,
	   nSaldoCapi = (A.nMonSalAct * CASE 
										WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
										ELSE 1 
								  END),
		nSaldoVig = (CASE 
						WHEN A.nDiaAtrCre <= 30 THEN A.nMonSalAct * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN  @lnTipCambio 
										ELSE 1 
									END
					   ELSE 0
					END),
		nSaldoVen = (CASE 
						WHEN A.nDiaAtrCre > 30 THEN A.nMonSalAct * 
									CASE 
										WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1 
									END
						  ELSE 0 
					 END),
		nSaldoJud = 0 , nSaldoRef = 0 ,					
		TipoCredito = P.cDesTipCre, ProductoCredito = P.cDesProCre, SubProductoCredito = P.cDesSubCre ,
		TasaInteres =	A.nTasintCom,			
		DesembolsoSoles =	CASE A.cCodTipMon
								WHEN '1' THEN A.nMonCreKpr
								WHEN '2' THEN @lnTipCambio * A.nMonCreKpr
							END,
		FechaDesembolso =  LEFT(CAST(A.dFecCreKpr AS DATE),10) ,		
		EstadoCredito = D.cDesEstKpr , 				 
		A.cCodUsuKpr , AsesorNegocios = SP.cNomPerson , Oficina = O.cDesOficin, Zona = ZON.cAbrZona	

-- INTO #curCredDes00  -- drop table #curCredDes00
--SELECT TOP 10 * 
FROM	[HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPRMCrePrenda A			
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENMCreCli B
		ON A.cCodCtaKpr = B.cCodCtaCre	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTSUBTIPCRE] P
		ON P.cCodTipCre = '03' AND P.cCodProduc = '13'
			AND P.cCodSubPro = '16' AND P.lEstado = '1'				
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuKpr
	--condicion credito 
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPRTEstCredito] D
		ON D.cCodEstKpr = A.cCodEstKpr				
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente = B.cCodCliente
WHERE --A.CESTCRECON IN ('F','H','G')
	--AND 
		A.cCodCtaKpr IN 
	(
	

	)

ORDER BY A.cCodCtaKpr , YEAR(A.dFecCreKpr) , MONTH(A.dFecCreKpr)


/*

SELECT * FROM KPRTEstCredito

*/