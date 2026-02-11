

/*

Buenas noches, mediante la presente solicito información sobre las tasaciones de las garantias hipotecariso de los 
creditos Mivivienda, con los siguientes parametros: Nombre del cliente, DNI del cliente, Valor Comercial, 
Valor de Realización, Valor de Edificación, Valor de gravamen y Situación de la garantía (Constituida / No constituida)

*/


--01

DECLARE		@lnTipCambio NUMERIC(14,4)	
		
SET @lnTipCambio = (
SELECT nTipCamFij --, LEFT(CAST(dFecTipCam AS DATE),10)
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-08' -- LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij )


SELECT A.cCodCtaCre, B.cCodCliente, A.cEstCreCon, A.cCodRefina,
	   nSaldoCapi = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),
		nSaldoVig = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.cCodRefina = 'N' THEN A.nMonSalNor * 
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
		nSaldoRef = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 AND A.cCodRefina = 'S' THEN A.nMonSalNor	* 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1
									END
						ELSE 0 
					 END),
	
		cCodModCre = 'KPY', A.cCodTipCre, A.cCodProduc, A.cCodSubPro, 	
		TasaInteres =	A.nTasintCom,						
		A.cCodUsuAna , A.cCodOficin	, B.cCondicCon , B.cCodLinCre , A.cCodSolCre

INTO #curLisSalPro 

FROM	[HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYMCREconven A			
			INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENMCreCli B
				ON A.cCodCtaCre = B.cCodCtaCre		
WHERE A.CESTCRECON IN ('F','H')	
		AND A.cCodTipCre = '04'


--02 

SELECT  * 		
INTO #curLisSalPro01
FROM #curLisSalPro
WHERE nSaldoCapi > 0


/*
	DROP TABLE #curLisSalPro
	DROP TABLE #curLisSalPro01

	SELECT  SaldoCapital = SUM(nSaldoCapi) , SaldoAtrasado = SUM(nSaldoVen) + SUM(nSaldoJud) 		
	FROM #curLisSalPro01

*/

--03 GARANTIAS

/*

DECLARE @cCodLinCre CHAR(10)

DECLARE @lccodmotsol CHAR (1) , @cCodMonLin CHAR(1) , @nTipCamGar DECIMAL(14,4) , @nTipCamFij DECIMAL(14,3) 
             
----HALLAMOS TIPO DE MONEDA DE LINEA
SELECT @cCodMonLin = cMonedaLin  , @nTipCamGar = nTipCambio 
FROM KPYMLinCreCli 
WHERE cCodLinCre = @cCodLinCre 
       
DECLARE @lCurGarGra TABLE (cCodCliente CHAR(12), cCodGarCli CHAR(3), nMonGraGar NUMERIC (14,2),
                           nMonGarOri NUMERIC(14,2), nMonGarOriSol NUMERIC(14,2), nMonTasGar NUMERIC(14,2),
                           nMonTasGarSol NUMERIC(14,2), nTipCamTas DECIMAL(14,4), cTipMonGar CHAR(1))
       
*/

/*

SELECT * FROM #curLisSalPro01
-- (3,192 row(s) affected)

SELECT TOP 5 * FROM KPYDGarLinCre
SELECT TOP 5 * FROM CMACHYOCLI..CLIMGARCLIENTE


SELECT @cCodMonLin = cMonedaLin  , @nTipCamGar = nTipCambio 
FROM KPYMLinCreCli 
WHERE cCodLinCre = @cCodLinCre 

SELECT @lccodmotsol = ccodmotsol 
FROM KPYMSOLICITUD
WHERE CCODLINCRE = @cCodLinCre

SELECT TOP 5 * FROM KPYMLinCreCli
SELECT TOP 5 * FROM KPYMSOLICITUD


SELECT * 
FROM KPYDGARLINCRE  
WHERE cCodLinCre = '0010202235'

-- nMonTasGar 17000.00

SELECT B.*
FROM KPYDGarLinCre A     
	INNER JOIN CMACHYOCLI..CLIMGARCLIENTE B
		ON A.CCODCLIENTE = B.CCODCLIENTE    
			AND A.CCODGARCLI = B.CCODGARCLI 
WHERE A.cCodLinCre = '0010202235'

*/

-- Valor Comercial, Valor de Realización, Valor de Edificación, Valor de gravamen y 
-- Situación de la garantía (Constituida / No constituida)


SELECT  nValComGar, nValReaGar , *		
FROM KPYDDatAdiHip


SELECT  CodigoCliente = C.cCodCliente , CodigoCredito = C.cCodCtaCre , A.cCodLinCre , CodigoGarante = A.cCodCliente, A.cCodGarCli, 		
		C.cCodSolCre , A.cCodTipGar ,
		ValorComercial = 
			CASE 
				WHEN C.cCodCliente != A.cCodCliente THEN  H.nValComGar --'NO CONSTITUIDO'					
				WHEN C.cCodCliente = A.cCodCliente THEN --'CONSTITUIDO'
													CASE 
														WHEN B.cCodTipMon = '1' THEN  ISNULL(B.nMonGarOriSol ,0.00) 		
														ELSE B.nMonGarOri 
													END
			ELSE 'NO REGISTRA'
			END,			
			
		ValorGravamen = 
			CASE 
				WHEN B.cCodTipMon = '1' THEN ISNULL(A.nMonGraGarSol,0.00) 		
				ELSE A.nMonGraGar 
			END,
		ValorRealizacion = 
			CASE 
				WHEN C.cCodCliente != A.cCodCliente THEN  H.nValReaGar --'NO CONSTITUIDO'					
				WHEN C.cCodCliente = A.cCodCliente THEN --'CONSTITUIDO'
													ISNULL(CASE		
															WHEN A.cCodTipMon = '1' THEN B.nMonTasGarSol 
															ELSE B.nMonTasGar 
														   END,0.00)
			ELSE 'NO REGISTRA'
			END,			
			                                                                                                         
        ValorEdificacion = 
			ISNULL(CASE 
						WHEN A.cCodTipMon = '1' THEN B.nMonValEdiSol 
						ELSE B.nMonValEdi 
					END,0.00),
		SituacionGarantia =			
			CASE 
				WHEN C.cCodCliente != A.cCodCliente THEN 'NO CONSTITUIDO'
				WHEN C.cCodCliente = A.cCodCliente THEN 'CONSTITUIDO'
			ELSE 'NO REGISTRA'
			END,
		H.nValComGar , H.nValReaGar ,			
		FechaConstitGarantRRPP = ISNULL(LEFT(CAST(G.dFecConsGar AS DATE),10),'') ,				
		B.nTipCamTas, B.cCodTipMon , cCodMonLin = L.cMonedaLin , nTipCamGar = L.nTipCambio , lccodmotsol = S.ccodmotsol 
INTO #curGarantias01
FROM KPYDGarLinCre A     
	INNER JOIN CMACHYOCLI..CLIMGARCLIENTE B			   
		ON A.CCODCLIENTE = B.CCODCLIENTE    
			AND A.CCODGARCLI = B.CCODGARCLI 
	INNER JOIN #curLisSalPro01 C
		ON C.cCodLinCre = A.cCodLinCre 
	INNER JOIN KPYMLinCreCli L
		ON L.cCodLinCre = C.cCodLinCre
	INNER JOIN KPYMSOLICITUD S
		ON  S.CCODLINCRE = C.cCodLinCre 
	
	LEFT JOIN CMACHYOCLI.DBO.CliMGarFisHipCli G
		ON G.cCodCliente = B.cCodCliente
		AND G.cCodGarCli = B.cCodGarCli           
	
	LEFT JOIN KPYDDatAdiHip H
		ON H.cCodSolCre = C.cCodSolCre

WHERE A.cCodEstGar = 'A'
	--AND A.cCodTipGar != 'PEFIS'	 
	--AND C.cCodCliente = A.cCodCliente 
	--AND C.cCodCliente = '107010581588' --'107011356652'
ORDER BY C.cCodCtaCre
-- (3,276 row(s) affected) SIN FILTRO
-- (2,220 row(s) affected) CON FILTRO AND C.cCodCliente = A.cCodCliente
-- (4,378 row(s) affected) SIN FILTRO
------------------------------------------------------------

-- DROP TABLE #curGarantias01

/*

SELECT * 
FROM CMACHYOCLI.DBO.CliMGarFisHipCli G
WHERE G.cCodCliente = '107010581588'
	AND cCodGarCli = '003'


-- DROP TABLE #curGarantias01



SELECT * FROM #curGarantias01
WHERE CodigoCliente = '107011356652'

*/

-- CONSOLIDANDO

/*
	SELECT * FROM #curLisSalPro01 A
*/


SELECT  --A.* --, 
		CodigCredito = A.cCodCtaCre , CodigoCliente = A.cCodCliente ,  NroDocumento = ISNULL(C.cNroDocIde ,C.cNroDocTri) ,
		NombreCliente = C.cNomCliente , TipoGarantia = B.cCodTipGar , 
		ValorComercial = ISNULL(B.ValorComercial,0) , B.ValorGravamen , ValorRealizacion = ISNULL(B.ValorRealizacion,0) , 
		B.ValorEdificacion , B.SituacionGarantia , B.FechaConstitGarantRRPP ,
		TipoCredito = P.cDesTipCre , SubTipoCredito = P.cDesSubTip , ProductoCrediticio = P.cDesProCre , SubProducto = P.cDesSubcRE , 	
		B.CodigoGarante , NroDocGarante = ISNULL(CC.cNroDocIde , CC.cNroDocTri) ,
		NombreGarante = CC.cNomCliente
		--B.*
FROM #curLisSalPro01 A
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = A.cCodCliente   
	
	LEFT JOIN #curGarantias01 B
		ON B.CodigoCredito = A.cCodCtaCre

	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CC 
		ON CC.cCodCliente = B.CodigoGarante   
	
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
		AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'

WHERE P.cDesSubCre LIKE '%MIVIVIENDA%'
ORDER BY A.cCodCtaCre
-- (2,230 row(s) affected)    
	
/*
	   
SELECT * FROM #curGarantias01

SELECT * FROM [KPYTSUBTIPCRE]
WHERE lEstado = 1 AND cCodTipCre = '04'

*/




/*
	
	DROP TABLE #curLisSalPro
	DROP TABLE #curLisSalPro01

	DROP TABLE #curGarantias01

*/