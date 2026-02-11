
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
	   A.cCodCtaCre, B.cCodCliente, NombreCliente = C.cNomCliente ,
	   nSaldoCapi = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),		
		nSaldoVen = (CASE 
						WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ElSE 1
								END
						ELSE 0 
					END),
		nSaldoJud = (CASE 
						WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1
								END
						ELSE 0 
					END),					
		 TipoCredito = P.cDesTipCre, ProductoCredito = P.cDesProCre, SubProductoCredito = P.cDesSubCre ,
		TasaInteres =	A.nTasintCom,			
		DesembolsoSoles =	CASE A.cCodTipMon
								WHEN '1' THEN A.nMonCapDes
								WHEN '2' THEN @lnTipCambio * A.nMonCapDes
							END,
		FechaDesembolso =  LEFT(CAST(A.dFecDesCre AS DATE),10) ,		
		EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
		A.cCodUsuAna , AsesorNegocios = SP.cNomPerson , Oficina = O.cDesOficin, Zona = ZON.cAbrZona	

-- INTO #curCredDes00  -- drop table #curCredDes00
--SELECT TOP 10 * 
FROM	[HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYMCREconven A			
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND A.cCodSubPro = P.cCodSubPro AND P.lEstado = '1'	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna
	--condicion credito 
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon			 		
				
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMCLIENTES] C
		ON C.cCodCliente = B.cCodCliente
WHERE --A.CESTCRECON IN ('F','H','G')
	--AND 
		A.cCodCtaCre IN 
	(


	)
ORDER BY A.cCodCtaCre , YEAR(A.dFecDesCre) , MONTH(A.dFecDesCre)

