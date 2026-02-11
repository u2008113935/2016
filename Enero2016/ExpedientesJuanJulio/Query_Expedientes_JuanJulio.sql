	SELECT * FROM ExpMaricalCaceres

	Select Credito, count(Credito) from ExpMaricalCaceres
	Group by Credito
	Having count(Credito) > 1

		
		/*
			Select * from #t00
			Select * from [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GENTOficinas] O
			Where cDesOficin like '%barranca%'
		*/

		-- Drop table #t01
		select * into #t01 from (
			Select A.cCodCtaCre,B.cCodCliente, E.cCodExpCli 
			FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYMcreconven] A
				inner join [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GENMCRECLI] B
					on A.cCodCtaCre = B.cCodCtaCre			
				left join [HYO00402].CMACHYOCLI_MANIANA.DBO.CLIDExpediente E
					on E.cCodClient = B.cCodCliente
			where A.cCodCtaCre COLLATE SQL_Latin1_General_CP1_CI_AS	
							in  (select Credito from ExpMaricalCaceres )
				and E.CTIPEXPCLI='K' AND E.lconEstado = 1 				
			--order by cCodCtaCre
			) as tmp
		
			-- Select * from #t01
			-- Drop Table #t01
SELECT A.Nro, A.Agencia, B.cCodCliente, A.Cliente, NroExpediente = B.cCodExpCli,A.Credito,
	   A.Moneda, A.Desembolso, A.Cuotas, A.Plazo, A.TipodeCredito, A.Producto, A.SubProducto,
	   A.Estado, A.FechaDesembolso, A.AsesorOrigen, A.AsesorActual, A.UsuariodeAprobacion,
	   A.TipodeSupervision
FROM ExpMaricalCaceres A
	LEFT JOIN #t01 B
		ON B.cCodCtaCre COLLATE SQL_Latin1_General_CP1_CI_AS	 = A.Credito
ORDER BY Nro
