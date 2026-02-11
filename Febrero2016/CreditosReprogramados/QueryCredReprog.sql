/*
SELECT cCodReprog 
FROM KPYMCREconven  
WHERE cestcrecon = 'f'
*/

/*
	DROP TABLE #curListCredReprog
*/

DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = ( SELECT nTipCambio = nTipCamFij FROM GENTTipCambio
					WHERE left(cast(dFecTipCam as date),10) ='2016-02-01')

SELECT  CLI.cCodCliente AS 'CodigoCliente' ,CLIM.cNomCliente AS 'NombreCliente',
		A.cCodCtaCre AS 'CodigoCredito'	, 
		--A.cCodReprog, B.cCtaCreRef, B.cCodEstRef, B.cMotCamPla, C.cCodMotCamPla, 
		MotivoCambio = C.cDesMotCam,   
		STC.cDesTipCre AS 'TipoCredito' ,STC.cDesSubTip AS 'SubTipoCredito',			 
		STC.cDesProCre AS 'ProductoCrediticio' , STC.cDesSubcRE AS 'SubProductoCrediticio', 										
		CASE A.cCodTipMon
			WHEN '1' THEN 'SOLES'
			WHEN '2' THEN 'DOLARES'
			end AS 'Moneda',		
		MontoDesembolsoenSoles = 
		CASE A.cCodTipMon
			WHEN '1' THEN A.nMonCapDes
			WHEN '2' THEN @nTipCambio * A.nMonCapDes
		END,						
		SaldoCapitalSoles = (CASE WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) 
							* CASE WHEN A.cCodTipMon = '2' THEN @nTipCambio ELSE 1 END
					  ELSE 0 END),			
		EstadoCredito = 
			CASE A.cEstCreCon
				WHEN 'G' THEN 'CANCELADO' 
				ELSE D.cDesConCre
			END,
		DiasdeMora = A.nDiaAtrCre, 														 
		Left(cast(A.dFecDesCre as date),10) as 'FechaDesembolso',										
		Oficina = A.cCodOficin + ' - ' + O.cDesOficin ,Zona = ZON.cAbrZona	
--INTO #curListCredReprog
FROM KPYMCREconven A
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = A.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
			AND A.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	LEFT JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = A.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	--condicion credito 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 		
	INNER JOIN kpydcrerefina B 
		ON B.cCtaCreRef = A.cCodCtaCre
	INNER JOIN kpytmotcampla C
		ON C.cCodMotCamPla = B.cMotCamPla
WHERE	A.CESTCRECON IN ('F','H') AND A.cCodReprog = 'S' AND A.cCodOficin IN ('095','030')
		AND B.cCodEstRef = 'R' AND B.cMotCamPla IN ('2','6') 
--GROUP BY cCodReprog 


/*
SELECT * FROM #curListCredReprog
SELECT cCodCtaCre FROM #curListCredReprog

SELECT  *
FROM kpydcrerefina
WHERE   cCtaCreRef IN (SELECT cCodCtaCre FROM #curListCredReprog)
		--cCtaCreAnt IN (SELECT cCodCtaCre FROM #curListCredReprog)
		AND cCodEstRef = 'R'
		--AND cMotCamPla = '2' 



SELECT *
FROM kpytmotcampla


*/