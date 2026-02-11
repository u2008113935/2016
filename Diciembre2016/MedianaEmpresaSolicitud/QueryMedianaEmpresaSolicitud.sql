

SET LANGUAGE spanish;
		
DECLARE @lnTipCambio MONEY

SET @lnTipCambio = (
	SELECT nTipCamFij
	FROM GENTTipCambio
	WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = '2016-12' 
	GROUP BY nTipCamFij 
	)

SELECT  Anio = YEAR(A.dFecDesCre), Mes = MONTH(A.dFecDesCre) , NombreMes = DATENAME(MONTH,A.dFecDesCre), 		
		CodigoCliente = CLI.cCodCliente, NombreCliente = CLIM.cNomCliente, 								
		CodigoCredito = A.cCodCtaCre,	
		TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, ProductoCrediticio = STC.cDesProCre , 
		SubProductoCrediticio = STC.cDesSubcRE, 											
		EstadoCredito =
		 CASE A.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END,		
		A.cCodUsuAna , A.cCodSolCre , A.nMonCapDes , 
		Moneda =
			CASE A.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
			END ,
		MontoDesembSoles = 				
			CASE A.cCodTipMon
				WHEN '1' THEN A.nMonCapDes  
				WHEN '2' THEN A.nMonCapDes * @lnTipCambio
			 END, 					 			 							
		TEM = A.nTasintCom , 
		FechaSolictud = LEFT(CAST(S.dFecSolCre AS DATE),10),		
		FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10), 			
		DifFecDesFecSol = DATEDIFF(DAY, S.dFecSolCre, A.dFecDesCre),
		CuotasAprobadas = A.nNumCuoApr , PlazoDias = A.nNumDiaApr, 								
		CodAsesorActual = A.cCodUsuAna , NombreAsesor = SP.cNomPerson , Oficina = O.cDesOficin , Zona = ZON.cAbrZona
		 		
INTO #curTad01 

FROM	KPYMCREconven A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre
	INNER JOIN KPYMSolicitud S
		ON S.cCodSolCre = A.cCodSolCre		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = A.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
			AND A.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	LEFT JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = A.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuAna					
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon	 		

WHERE A.CESTCRECON IN ('F','H','G')
	AND A.cCodTipCre = '12'
	AND A.dFecDesCre BETWEEN '20160101' AND '20161130'


-- 139

-------------------------------------------------------------------------------------------------------------------


SELECT *
FROM #curTad01


SELECT  Anio, Mes, NombreMes,  Promedio = AVG(DifFecDesFecSol) , Maximo = MAX(DifFecDesFecSol) , 
		Minino = MIN(DifFecDesFecSol) , PromedioMontoDes = AVG(MontoDesembSoles)
FROM #curTad01
GROUP BY Anio, Mes, NombreMes


-- DROP TABLE #curTad01