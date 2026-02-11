
	/*
		Se solicita la siguiente información la cartera Total del convenio 
		IDESI INSTITUTO DE DESARROLLO DEL SECTOR INFORMAL de la Agencia AYACUCHO que tenga la siguiente data; 
		Nombre de cliente, monto, plazo, días de atraso, destino, garantía, dirección domicilio, 
		dirección fuente de ingreso, nombre fiador, fiador si presenta créditos y si tiene atrasos, 
		asesor origen y asesor actual.
		
	*/
	
/*

SELECT *
FROM CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
--	ON CLIM.cCodCliente = CLI.cCodCliente
WHERE C.cNomCliente LIKE '%IDESI%'

DROP TABLE #curListCartera

*/

--SELECT C.* 
--FROM KPYMConvenios C
--WHERE C.cCodEstCon = 'A'
--		AND C.cDesConven LIKE '%IDESI%'


DECLARE		@lnTipCambio NUMERIC(14,4)																		

SELECT @lnTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '201601' --LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij 						

SELECT A.cCodCtaCre, B.cCodLinCre,B.cCodCliente,C.cNomCliente, 
	   DireccionCliente = ISNULL(DC.cDirCliente,''), CodigoCredito = A.cCodCtaCre,
	   P.cDesTipCre AS 'TipoCredito' ,P.cDesSubTip AS 'SubTipoCredito',			 					
	   P.cDesProCre AS 'ProductoCrediticio' ,P.cDesSubcRE AS 'SubProductoCrediticio', 										
	   A.nMonCapDes as 'MontoDesembolso', 		
	   CASE A.cCodTipMon
		WHEN '1' THEN 'SOLES'
		WHEN '2' THEN 'DOLARES'
	   END AS 'Moneda',
	   MontoDesembolsoenSoles = 
		 CASE A.cCodTipMon
			WHEN '1' THEN A.nMonCapDes
			WHEN '2' THEN @lnTipCambio * A.nMonCapDes
		 END,						   
	   SaldoCapi = (CASE 
						WHEN A.cEstCreCon IN ('F', 'H') THEN (A.nMonCapDes - A.nMonCapPag) * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),
		SaldoVig = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.cCodRefina = 'N' THEN A.nMonSalNor * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					END),
		SaldoVen = (CASE 
						WHEN A.cEstCreCon = 'F' and A.nMonSalVen > 0 THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ElSE 1
								END
						ELSE 0 
					END),
		SaldoJud = (CASE 
						WHEN A.cEstCreCon = 'H' THEN A.nMonSalVen * 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1
								END
						ELSE 0 
					END),
		SaldoRef = (CASE 
						WHEN A.cEstCreCon = 'F' AND A.nMonSalNor > 0 AND A.cCodRefina = 'S' THEN A.nMonSalNor	* 
								CASE 
									WHEN A.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1
									END
						ELSE 0 
					 END),
		A.cEstCreCon, E.cDescriEst, FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10),
		PlazoCuotaEnDias	= A.nNumDiaApr,
		CuotasAprobadas	= A.nNumCuoApr,
		DiasGracia			= A.nNumDiaGra,
		PlazoTotalEnDias	= ((A.nNumDiaApr * A.nNumCuoApr) + A.nNumDiaGra),				
		A.cCodOficin, O.cDesOficin, Co.cCodConven,Co.cDesConven, 
		DestinoCredito = ISNULL(I.cDescriDes,'NO REGISTRA'), A.cCodFueIng, 
		NombreFuenteIngreso = ISNULL(FI.cNomEmp,''),
		DireccionFuenteIngreso = ISNULL(FI.cDirEmp,'')
--INTO #curListCartera 
FROM	KPYMCREconven A
	INNER JOIN GENMCreCli B 				
		ON A.cCodCtaCre = B.cCodCtaCre		
	INNER join KPYMConvenios Co
		ON Co.cCodConven = A.cCodConven and Co.cCodEstCon = 'A'
	INNER JOIN GENTOficinas O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente	
	INNER JOIN [KPYTSUBTIPCRE] P
		ON P.cCodTipCre = A.cCodTipCre AND P.cCodProduc = A.cCodProduc 
			AND P.cCodSubPro = A.cCodSubPro AND P.lEstado = '1'
	LEFT JOIN KPYTEstCreCon E 
		ON E.cEstCreCon = A.cEstCreCon	
	LEFT join KPYTDesCreCon I
		ON I.cCodDesCre = A.cCodDesCre	AND I.lConEstado = 1
	LEFT JOIN CMACHYOCLI_MANIANA.dbo.[CLIMDirecc] DC				
		ON DC.cCodCliente = C.CCODCLIENTE and DC.bDirPredet = '1'	
	LEFT JOIN CMACHYOCLI_MANIANA.dbo.CLIDFUEINGRESO FI
		ON FI.cCodCliente = C.cCodCliente AND FI.cCodFueIng = A.cCodFueIng
WHERE A.CESTCRECON IN ('F','H','G','I')	AND Co.cCodConven = 'IDESI' AND A.cCodOficin = '025'
ORDER BY A.cCodCtaCre
	
-- SELECT * FROM #curListCartera  -- (51 row(s) affected)

