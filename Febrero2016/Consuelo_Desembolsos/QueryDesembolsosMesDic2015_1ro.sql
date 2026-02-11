SET LANGUAGE spanish;	
	
DECLARE @nTipCamb MONEY
	set @nTipCamb = (
		SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
				nTipCambio = nTipCamFij
		FROM GENTTipCambio
		WHERE left(cast(dFecTipCam as date),10) = '2015-12-01' )


	Select * into #tab01 from (
	
	Select 		
			ROW_NUMBER() 
			OVER(PARTITION BY MONTH (CRE.DFECDESCRE)
					ORDER BY left(cast(CRE.dFecDesCre as date),10) ) AS Secuencia 
			,Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
			,NombreMes =DATENAME(month, CRE.DFECDESCRE)	
			-------------------------------------------------------------
			,CodigoCliente = CLI.cCodCliente 	
			--Datos del credito
			,CodigoCredito = CRE.cCodCtaCre			
			,CRE.cCodTipCre
			,TipoCredito=STC.cDesTipCre
			,SubTipoCredito=STC.cDesSubTip 
			,CRE.cCodProduc
			,ProductoCrediticio=STC.cDesProCre 
			,CRE.cCodSubPro	
			,SubProductoCrediticio=STC.cDesSubcRE 						
			,MontoDesemb = 				
			 case cre.cCodTipMon
			 when '1' then CRE.nMonCapDes  
			 when '2' then CRE.nMonCapDes * @nTipCamb
			 end 					 			 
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
			,FechaDesembolsoCredito = left(cast(CRE.dFecDesCre as date),10)
			,FechaCancelacionCredito = isnull(left(cast(CRE.dFecCulCre as date),10),'') 	
			,PlazoInicial = CRE.nNumDiaApr
			,CuotasAprobadas = CRE.nNumCuoApr
			,DiasGracia = CRE.nNumDiaGra
			,FormaPago= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)			
			,PlazoHastaLaCanc=
				ISNULL(
				DATEDIFF(day,left(cast(CRE.dFecDesCre as date),10),left(cast(CRE.dFecCulCre as date),10)),'')
			,DescripcionMotivoSalidaOperacion=ISNULL(M.cDesCotSalOpe,'')
			,SaldoSoles=
			 case cre.cCodTipMon
			 when '1' then (CRE.nMonCapDes - CRE.nMonCapPag) 
			 when '2' then (CRE.nMonCapDes - CRE.nMonCapPag) * @nTipCamb
			 end 		
			,SituacionCredito =
			 Case CRE.cEstCreCon
			 when 'G' then 'CANCELADO' 
			 ELSE D.cDesConCre
			 END
			--,EC.cDescriEst AS 'EstadoCredito'			
			,O.cDesOficin, Zona = ZON.cDesZona	
			,cCodModCre = 'KPY'
			,CRE.cCodUsuAna
			,CRE.cCodSolCre
			,CRE.cCodOficin
		FROM [KPYMCRECONVEN] CRE (NOLOCK)		
			INNER JOIN [GENMCRECLI] CLI 
				ON CLI.cCodCtaCre = CRE.cCodCtaCre		
			INNER JOIN KPYTSUBTIPCRE STC
				ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
				AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
			INNER JOIN KPYTEstCreCon EC 
				ON EC.cEstCreCon = CRE.cEstCreCon
			INNER JOIN GENTOficinas O 
				ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
			INNER JOIN Gentofizonas GOZ
				ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
			INNER JOIN GentZonas ZON
				ON ZON.nCodZona = GOZ.nCodZona	
			inner JOIN [sipmpersonal] SP 
				ON SP.cCodPerson = CRE.cCodUsuAna	
			--condicion credito 
			 INNER JOIN [KPYTConCredit] D
				ON D.cCondicCon = CLI.cCondicCon			
			 left join KPYDSalOpeCre S
				on S.cCodCtaCre = CRE.cCodCtaCre and S.lEstSalOpe = 1 
					and S.dFecRegOpe=left(cast(CRE.dFecCulCre as date),10)			
			 left join KPYTMotSalOpe M
				on M.cCodMotSalOpe = S.cCodMotSalOpe and M.lEstMotSalOpe = 1			 				
		WHERE CRE.cEstCreCon in ('F','H','G','I')					
			and left(cast(CRE.dFecDesCre as date),10) >= '2015-12-01'
			and left(cast(CRE.dFecDesCre as date),10) <= '2015-12-31'						
	

	union all		

	Select 				
			ROW_NUMBER() 
			OVER(PARTITION BY MONTH (PREN.dFecCreKpr)
					ORDER BY left(cast(PREN.dFecCreKpr as date),10) ) AS Secuencia 
			,Anio= year(PREN.dFecCreKpr), Mes = MONTH (PREN.dFecCreKpr)
			,NombreMes =DATENAME(month, PREN.dFecCreKpr)	
			-------------------------------------------------------------
			,CodigoCliente = CLI.cCodCliente 	
			--Datos del credito
			,CodigoCredito = PREN.cCodCtaKpr							
			,cCodTipCre='03'
			,TipoCredito= 'CONSUMO '
			,SubTipoCredito= 'PIGNORATICIOS' --STC.cDesSubTip 
			,cCodProduc='13'			
			,ProductoCrediticio= 'PRESTAMOS' --STC.cDesProCre 			
			,cCodSubPro='16'		
			,SubProductoCrediticio= 'CREDIJOYAS' --STC.cDesSubcRE 						
			,MontoDesemb = 
				Case PREN.cCodTipMon
				WHEN '1' THEN PREN.nMonCreKpr
				WHEN '2' THEN @nTipCamb * PREN.nMonCreKpr
				END							 			 
			,Moneda =
			 case PREN.cCodTipMon
			 when '1' then  'SOLES'
			 when '2' then  'DOLARES'
			 end 			
			,TEM= PREN.nTasIntKpr
			,TipoTasa = 'TT'
			,DetalleTipoTasa = 'DE TABLA'				
			,FechaDesembolsoCredito = left(cast(PREN.dFecCreKpr as date),10)
			,FechaCancelacionCredito = isnull(left(cast(PREN.dFecVenKpr as date),10),'') 
				
			,PlazoInicial = PREN.nDiaPlaKpr
			,CuotasAprobadas = PREN.nNumRenKpr
			,DiasGracia = 0
			,FormaPago= (PREN.nDiaPlaKpr * PREN.nNumRenKpr) 
			,PlazoHastaLaCanc=
				ISNULL(
				DATEDIFF(day,left(cast(PREN.dFecCreKpr as date),10),left(cast(PREN.dFecVenKpr as date),10)),'')

			,DescripcionMotivoSalidaOperacion = ISNULL(M.cDesCotSalOpe,'')
			,SaldoSoles=
			 case PREN.cCodTipMon
			 when '1' then PREN.nMonSalAct 
			 when '2' then PREN.nMonSalAct * @nTipCamb
			 end 		
			,SituacionCredito = EC.cDesEstKpr			 						
			,O.cDesOficin
			,Zona = ZON.cDesZona		
			,cCodModCre = 'KPR'	
			,PREN.cCodUsuKpr
			,cCodSolCre = ''
			,PREN.cCodOficin
	FROM [KPRMCREPRENDA] PREN (NOLOCK)								 						
			INNER JOIN [GENMCRECLI] CLI 
				ON CLI.cCodCtaCre = PREN.cCodCtaKpr
			INNER JOIN KPRTEstCredito  EC 			           
				ON EC.cCodEstKpr = PREN.cCodEstKpr
			INNER JOIN GENTOficinas O 
				ON O.cCodOficin = PREN.cCodOficin and O.lConEstado = '1'			
			INNER JOIN Gentofizonas GOZ
				ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
			INNER JOIN GentZonas ZON
				ON ZON.nCodZona = GOZ.nCodZona	
			inner JOIN [sipmpersonal] SP 
				ON SP.cCodPerson = PREN.cCodUsuKpr					
			left join KPYDSalOpeCre S
				on S.cCodCtaCre = PREN.cCodCtaKpr and S.lEstSalOpe = 1 
					and S.dFecRegOpe = left(cast(PREN.dFecVenKpr as date),10)			
			left join KPYTMotSalOpe M
				on M.cCodMotSalOpe = S.cCodMotSalOpe and M.lEstMotSalOpe = 1
	WHERE PREN.cCodEstKpr 
			in ('D','A','R','G','H')									
		and left(cast(PREN.dFecCreKpr as date),10) >= '2015-12-01'
		AND left(cast(PREN.dFecCreKpr as date),10) <= '2015-12-31'			

		)  as tmp

/*

DROP TABLE #tab01 

SELECT * FROM #tab01 A		-- (28,904 row(s) affected)  dic 2015
							-- (21,166 row(s) affected)  ene 2016
*/

-- SELECT * FROM #tab01 A


/*
SELECT cCodTipAct, cDesTipAct
FROM KPYTTipActa
WHERE lConEstado = 1
GROUP BY cCodTipAct, cDesTipAct
ORDER BY cCodTipAct

SELECT * FROM #tab01

DROP TABLE #tab01

*/


SELECT	cCodTipCre,TipoCredito,SubTipoCredito,cCodProduc,ProductoCrediticio,cCodSubPro,SubProductoCrediticio,		
		Cuentas = COUNT( DISTINCT (CodigoCredito))
FROM #tab01
WHERE	cCodTipCre IN ('02','12','03') 
		AND cCodModCre = 'KPY' 
		AND (SubProductoCrediticio NOT LIKE '%ADELANTO%SUELDO%')
GROUP BY cCodTipCre,TipoCredito,SubTipoCredito,cCodProduc,ProductoCrediticio,cCodSubPro,SubProductoCrediticio
	
