SELECT * FROM RevisionExp


SELECT A.cCodCtaCre,B.cCodCliente, E.cCodExpCli 
INTO #curTabla01
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYMcreconven] A
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GENMCRECLI] B
		ON A.cCodCtaCre = B.cCodCtaCre			
	LEFT JOIN [HYO00402].CMACHYOCLI_MANIANA.DBO.CLIDExpediente E
		ON E.cCodClient = B.cCodCliente
WHERE A.cCodCtaCre COLLATE SQL_Latin1_General_CP1_CI_AS	
							IN  (SELECT Credito FROM RevisionExp )
	AND E.CTIPEXPCLI='K' AND E.lconEstado = 1 				

/*	
	
	SELECT *  FROM #curTabla01
	DROP TABLE #curTabla01

*/

SELECT A.Nro, A.Agencia, B.cCodCliente, A.Cliente, NroExpediente = B.cCodExpCli, A.Credito,
	   A.Moneda, A.Desembolso, A.Cuotas, A.Plazo, A.TipoCredito, A.Producto, A.SubProducto,
	   A.Estado, A.FechaDesembolso, A.AsesorOrigen, A.AsesorActual, A.UsuarioAprobacion,
	   A.TipodeSupervision
FROM RevisionExp A
	LEFT JOIN #curTabla01 B
		ON B.cCodCtaCre COLLATE SQL_Latin1_General_CP1_CI_AS = A.Credito
ORDER BY A.Cliente