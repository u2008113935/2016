
/*

	Buen día estimados Para solicitarlos se me pueda brindar información del numero de operaciones desembolsados 
	en el rango de 200 a 10000 soles de la zona centro (por agencias) desde el mes de diciembre del 2015 hasta 
	setiembre del 2016

*/


SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
SET @nTipCamb = 1 --3.4700

SELECT  		
	Anio= YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
	,NombreMes =DATENAME(MONTH, CRE.DFECDESCRE)	
	,CodigoCliente = CLI.cCodCliente, CLI.cCondicCon ,CodigoCredito = CRE.cCodCtaCre			
	,CRE.cCodTipCre	,CRE.cCodProduc	,CRE.cCodSubPro		,cre.cCodTipMon
	,MontoDesemb = 				
	case cre.cCodTipMon
			 when '1' then CRE.nMonCapDes  
			 when '2' then CRE.nMonCapDes * @nTipCamb
			 end 					 			 
	 ,nSaldoCapi = (CASE 
						WHEN CRE.cEstCreCon IN ('F', 'H') 
							THEN (CRE.nMonCapDes - CRE.nMonCapPag) * 
					CASE 
						WHEN CRE.cCodTipMon = '2' THEN @nTipCamb 
								ELSE 1 
							END
						ELSE 0 
					 END)	
	,Moneda =
	case cre.cCodTipMon
	 when '1' then  'SOLES'
	 when '2' then  'DOLARES'
	 end 			
	,TEM= CRE.nTasintCom
	,TipoTasa = CRE.cTipTasCom
	,DetalleTipoTasa =
	Case CRE.cTipTasCom
		When 'TM' THEN 'ESPECIAL MAYOR'
		When 'TT' THEN 'DE TABLA'
		When 'TM' THEN 'DE ADMINISTRAC'
		When 'TJ' THEN 'DE JEFATURA'
		When 'TG' THEN 'DE GERENCIA'
		When 'ES' THEN 'GER OPE/FINAN'
		ELSE CRE.cTipTasCom END			
	,FechaDesembolso = left(cast(CRE.dFecDesCre as date),10)
	,FechaCancelacion = isnull(left(cast(CRE.dFecCulCre as date),10),'') 	
	,PlazoInicial = CRE.nNumDiaApr ,CuotasAprobadas = CRE.nNumCuoApr
	,DiasGracia = CRE.nNumDiaGra
	,FormaPago= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)			
	,PlazoHastaLaCanc=
	ISNULL(
		DATEDIFF(day,left(cast(CRE.dFecDesCre as date),10),left(cast(CRE.dFecCulCre as date),10)),'')		 		
	,Estado = CRE.cEstCreCon , cCodModCre = 'KPY', CRE.cCodOficin

INTO #curTab01					

FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre			
										
WHERE CRE.cEstCreCon IN ('F','H','G','I')					
	AND LEFT(cast(CRE.dFecDesCre as date),10) >= '2015-12-01'
	AND LEFT(cast(CRE.dFecDesCre as date),10) <= '2016-09-30'				
	
UNION ALL		

SELECT		
	Anio= year(PREN.dFecCreKpr), Mes = MONTH (PREN.dFecCreKpr)
	,NombreMes =DATENAME(month, PREN.dFecCreKpr)	
	,CodigoCliente = CLI.cCodCliente , CLI.cCondicCon,CodigoCredito = PREN.cCodCtaKpr							
	,cCodTipCre='03'	
	,cCodProduc='13'				
	,cCodSubPro='16'			
	,PREN.cCodTipMon	      
	,MontoDesemb = 
		Case PREN.cCodTipMon
		WHEN '1' THEN PREN.nMonCreKpr
		WHEN '2' THEN @nTipCamb * PREN.nMonCreKpr
		END							 			 
	,nSaldoCapi = (PREN.nMonSalAct * CASE 
										WHEN PREN.cCodTipMon = '2' THEN  @nTipCamb 
										ELSE 1 
								  END)
	,Moneda =
		case PREN.cCodTipMon
		when '1' then  'SOLES'
		when '2' then  'DOLARES'
		end 			
	,TEM= PREN.nTasIntKpr
	,TipoTasa = 'TT'
	,DetalleTipoTasa = 'DE TABLA'				
	,FechaDesembolso = left(cast(PREN.dFecCreKpr as date),10)
	,FechaCancelacion = isnull(left(cast(PREN.dFecVenKpr as date),10),'') 				
	,PlazoInicial = PREN.nDiaPlaKpr
	,CuotasAprobadas = PREN.nNumRenKpr
	,DiasGracia = 0
	,FormaPago= (PREN.nDiaPlaKpr * PREN.nNumRenKpr) 
	,PlazoHastaLaCanc=
		ISNULL(
		DATEDIFF(day,left(cast(PREN.dFecCreKpr as date),10),left(cast(PREN.dFecVenKpr as date),10)),'')
	,Estado = '', cCodModCre = 'KPR', PREN.cCodOficin 	
FROM [KPRMCREPRENDA] PREN (NOLOCK)								 						
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = PREN.cCodCtaKpr	
WHERE PREN.cCodEstKpr IN ('D','A','R','G','H')						  
		AND LEFT(CAST(PREN.dFecCreKpr AS DATE),10) >= '2015-12-01'
		AND LEFT(CAST(PREN.dFecCreKpr AS DATE),10) <= '2016-09-30'			


-- SELECT * FROM #curTab01


ALTER TABLE #curTab01
ADD nTipCambio MONEY, dFecTipCam char(7)
------------------------------------------------------

--DECLARE @nTipCambio MONEY,	@dFecTipCam DATE	
-- Drop table #tc
SELECT * INTO #tc FROM (
SELECT dFecTipCam = RTRIM(LEFT(CAST(dFecTipCam AS DATE),7)) ,nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7) >='2015-12'
	AND LEFT(CAST(dFecTipCam AS DATE),7) <='2016-09' 
GROUP BY LEFT(CAST(dFecTipCam AS DATE),7),nTipCamFij 
) AS tmp

-- SELECT * FROM #tc

CREATE NONCLUSTERED INDEX #curTab01_CodigoCredito_IXN ON #curTab01 (CodigoCredito)


Declare @ccodcred varchar(18), @nTipCambio MONEY, @dFecTipCam char(7), @fecdes char(7)
--Set @ccodcred = '107007101005311781'			
Declare cTC11 CURSOR FOR	
	Select DISTINCT CodigoCredito FROM #curTab01 -- WHERE Anio = '2011'					
OPEN cTC11
FETCH cTC11 into @ccodcred
WHILE (@@FETCH_STATUS=0)
BEGIN	
						
	Set @fecdes = (Select RTRIM(left(cast(FechaDesembolso as date),7)) 
					from #curTab01 	
					Where CodigoCredito = @ccodcred)			

	Set @nTipCambio = (Select rtrim(nTipCambio) from #tc 
						where dFecTipCam = @fecdes)

	Set @dFecTipCam = (Select rtrim(dFecTipCam) from #tc 
						where dFecTipCam = @fecdes)				
								
	UPDATE #curTab01
	SET nTipCambio = @nTipCambio, dFecTipCam = @dFecTipCam
	WHERE CodigoCredito = @ccodcred																	
				
FETCH cTC11 INTO @ccodcred
END
CLOSE cTC11
DEALLOCATE cTC11	
			
------------------------------------------------------------

-- SELECT *  FROM #curTab01

SELECT	A.Anio, A.Mes, A.NombreMes, A.CodigoCliente, A.CodigoCredito, 
		--A.cCodTipCre, A.cCodProduc, A.cCodSubPro, 		
		TipoCredito = STC.cDesTipCre , SubTipoCredito = STC.cDesSubTip, 
		ProductoCrediticio=STC.cDesProCre ,SubProductoCrediticio = STC.cDesSubcRE, 						
		--A.cCodTipMon, 
		A.MontoDesemb, A.Moneda, A.nTipCambio,	A.dFecTipCam,
		MontoDesembolsadoSoles =	
			CASE 
				WHEN A.cCodTipMon = '1' THEN A.MontoDesemb
				WHEN A.cCodTipMon = '2' THEN A.MontoDesemb * A.nTipCambio
			END,
		A.TEM, A.TipoTasa,	A.DetalleTipoTasa,
		A.FechaDesembolso,	A.FechaCancelacion,	A.PlazoInicial,	A.CuotasAprobadas,	
		A.DiasGracia, A.FormaPago,	A.PlazoHastaLaCanc,	--cCodModCre,
		EstadoCredito = CASE A.Estado
							WHEN 'G' THEN 'CANCELADO' 
							ELSE D.cDesConCre
							END,	 
		O.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona				

INTO #curTab02		-- DROP TABLE #curTab02

FROM #curTab01 A
	INNER JOIN KPYTSUBTIPCRE STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
			AND A.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon
	INNER JOIN GENTOficinas O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN Gentofizonas GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN GentZonas ZON
		ON ZON.nCodZona = GOZ.nCodZona	
--WHERE A.Anio = '2011'
ORDER BY A.Anio, A.Mes


/*

	Buen día estimados Para solicitarlos se me pueda brindar información del numero de operaciones desembolsados 
	en el rango de 200 a 10000 soles de la zona centro (por agencias) desde el mes de diciembre del 2015 hasta 
	setiembre del 2016

*/

SELECT * FROM #curTab02

SELECT 
		Anio, Mes, NombreMes, Zona, cCodOficin, Oficina, MontoDesembolsadoSoles =  SUM(MontoDesembolsadoSoles), 
		Operaciones = COUNT(CodigoCredito)
FROM #curTab02
WHERE Zona = 'CENTRO'
	AND MontoDesembolsadoSoles >= 200 
	AND MontoDesembolsadoSoles <= 10000 
GROUP BY Anio, Mes, NombreMes, Zona, cCodOficin, Oficina
ORDER BY Anio, Mes, cCodOficin


DROP TABLE #curTab01
DROP TABLE #curTab02
DROP TABLE #tc