

	-- drop table #tab01
SELECT * INTO #tab01 FROM (
SELECT 		
	CodOficinaCliente = C.cCodOficina,OficinaCliente = O2.cDesOficin,CodigoCliente = C.cCodCliente 		
	,NombreCliente = C.cNomCliente,TipoPersona = T.CdesCorta,CodigoSBS = C.CCODSBS
	,CodRelacionInstituc = RI.cCodRelIns,RelacionInstituc = RI.cDesRelIns,Email = isnull(C.cCorEleCli,'NO REGISTRA')
	,FechaInicioSistFinan = left(cast(C.dFecIniSisF as date),10)
	,FechaInicioEnCajaHyo = left(cast(C.dFecIniCmac as date),10)
	,CIUU = isnull(C.cCodCiiu,'9999')
	,DescActividad = isnull(CI.cdesactivi,'OTRAS ACTIVIDADES NO ESPECIFICADAS')
	,CodSecEcomomico = isnull(C.cCodSecEco,'O')											
	,DescSecEcomomico = isnull(SE.cDesSecEco,'OTRAS ACTIVIDADES DE SERVICIOS COMUNITARIOS,SOCIALES Y PERSONALES')								
	,TipoDocumento = Td.cCodTipDocId ,DescripTipDoc =  TD.cDesCorta												
	,DocTributario = isnull(C.cNroDocIde,C.cNroDocTri)	
	,MontoNivelIngreso = C.nMonNivIng ,FechaRegistro = left(cast(C.dFecReg as date),10)
	,UsuarioModif = C.cUsuMod ,FechaModif =  left(cast(C.dFecMod as date),10)
	,CodOfinaModif = C.cCodOfiMod ,NombOfinaModif = O1.cDesOficin															
	--,C.cDatAdicio
	,TelefonoCliente = C.cNroTelPer ,Direccion = DC.cDirCliente --, ReferenDirecc = isnull(DC.cDirCliRef,'')
	,CodZona = Z.cCodZona, ZonaNDomi = Z.cNomZona ,CodDepartDomi = isnull(DC.cCodDepart,'0')
	,DepartDomi = isnull(DEP1.cNomDepart,'NO INDICADO'),CodProvinDomi = isnull(DC.cCodProvin,'0')
	,ProvinDomi = isnull(PRO1.cNomProvin,'NO INDICADO'),CodDistriDomi = isnull(DC.cCodDistri,'0')
	,DistriDomi = isnull(DIS1.cNomDistri,'NO INDICADO'),MontoNivelIngDolare = isnull(C.nMonNivingDol,0.00)
	,MontoNivelIngTC = isnull(C.nMonNivIngTC,0.00),CodNivelEmpresa = C.cCodNivEmp ,DescripNivEmpr = NE.cDesNivEmp	
	,CodZonaCRedito = C.nCodZonCre,DescripZonaCredito = TZ.cDesZonCre
	,EstadoClienteEsp =  isnull(C.cEstCE,'NO REGISTRA'),NumRPM = isnull(C.cNroRpmPer,'')
	,CodCIIC3ra = C.cCodCiuDet ,DescripCIUU3ra =  DCIIU.cdesactivi ,CodSolitud	= CRE.cCodSolCre																			 
	,CodEstCred = CRE.cEstCreCon ,DetalleEstCred = EC.cDescriEst ,NumCuoApro = CRE.nNumCuoApr
	,MontoAprobCred = CRE.nMonAprCre ,MontoCapDesemb = CRE.nMonCapDes ,MontoMoraPagada = CRE.nMonMorPag
	,CRE.cCodTipCre ,STC.cDesTipCre AS 'TipoCredito' ,STC.cDesSubTip AS 'SubTipoCredito'	
	,CRE.cCodProduc ,STC.cDesProCre AS 'ProductoCrediticio' ,CRE.cCodSubPro
	,STC.cDesSubcRE AS 'SubProductoCrediticio' ,CodTipRecurso = CRE.cCodTipRec
	,DescTipRecurso = TR.cDesTipRec ,CRE.cCodTipMon 
	,Moneda = 
		CASE CRE.cCodTipMon
			WHEN '1' THEN 'SOLES'
			WHEN '2' THEN 'DOLARES'
		END			
	,CodDestinoCred = CRE.cCodDesCre ,DescDestinoCredito = D2.cDescriDes ,TasaInteresCred = CRE.nTasIntCom
	,DiasAtraso = CRE.nDiaAtrCRE ,FecDesemCred = left(cast(CRE.dFecDesCre as date),10)
	,FecReestruct = isnull(left(cast(CRE.dFecResCre as date),10),'')
	,FecRepro = isnull(left(cast(CRE.dFecRepCre as date),10),'') ,CodigoAsesor = CRE.cCodUsuAna
	,NombreAsesor = SP.cNomPerson	,CredNormaloRefinan = CRE.cCreNorRef
	,CredJudicial = CRE.cCodJudici	,CreCastig = CRE.cCodCastig ,CodigoFuenteIngreso = CRE.cCodFueIng
	,GarantiasdelCredito = CRE.cSolGarCre ,InstCredito = CRE.cCodInsCre ,InstFinanciera = CRE.cCodInsFin
	,FlagMiVivienda = CRE.lFlgMiVivi ,MontoCuotaInicial = CRE.nMonCuoIni ,CondicionNormal =  CRE.cCondicNor
	,CondicionVencido = CRE.cCondicVen ,MontoSalgoRepro = isnull(CRE.nMonSalRep,0.00)
	,CodOficinaCredito = CRE.cCodOficin ,OficinaCredito = O.cDesOficin	
	,TasaCostoEfectivoAnual = isnull(CRE.nCosEfeAct,0.00)
	,NumeroDependientes =  isnull(P.cNroPerCar,'0') ,CodNivelInstruccion = isnull(P.cCodNivIns,'0')
	,DesNivelInstruccion = isnull(NI.cDesCorta,'NO INDICADO')
	,NumEntRCC = ISNULL(B.NCANENT,'0'), CalifRCC = isnull(B.CCLAFIN,'0')
	,CalifRCCDet =
		CASE B.CCLAFIN
			WHEN '0' THEN 'NORMAL'
			WHEN '1' THEN 'CPP'
			WHEN '2' tHEN 'DEFICIENTE'
			WHEN '3' tHEN 'DUDOSO'
			WHEN '4' tHEN 'PERDIDA'
			ELSE '0' 
		END
	,Porcen0 = isnull(B.NPORCAL0,'0.00') ,Porcen1 = isnull(B.NPORCAL1,'0.00')
	,Porcen2 = isnull(B.NPORCAL2,'0.00') ,Porcen3 = isnull(B.NPORCAL3,'0.00')
	,Porcen4 = isnull(B.NPORCAL4,'0.00')					
	,CodigoCredito = CRE.cCodCtaCre ,LineaCredito = G.cCodLinCre ,TipoTasa = CRE.cTipTasCom									
	,DetalleTipoTasa =
		CASE CRE.cTipTasCom
			WHEN 'TM' THEN 'ESPECIAL MAYOR'
			WHEN 'TT' THEN 'DE TABLA'
			WHEN 'TM' THEN 'DE ADMINISTRAC'
			WHEN 'TJ' THEN 'DE JEFATURA'
			WHEN 'TG' THEN 'DE GERENCIA'
			WHEN 'ES' THEN 'GER OPE/FINAN'
		    ELSE CRE.cTipTasCom 
		END	 					
	,PlazoInicial = CRE.nNumDiaApr ,CuotasAprobadas = CRE.nNumCuoApr
	,DiasGracia = CRE.nNumDiaGra ,FormaPago= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
	,CodigoRecurso = CRE.cCodRecurs	,CodigoPlazo = CRE.cCodPlazo	
	,CreditoNormalRefinanciado = CRE.cCreNorRef	,CódigoRefinanciamiento = CRE.cCodRefina	
	,CodigoReprogramacion = CRE.cCodReprog																	
FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] G 
		ON G.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = G.cCodCliente
	INNER JOIN GENTTipDocIde TD
		ON TD.cCodTipDocId = C.cCodTipDocId
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'	
					--condicion credito 
	INNER JOIN [KPYTConCredit] D
		ON D.cCondicCon = G.cCondicCon		
	INNER JOIN GENTClaPersona T
		ON T.cCodClaPer = C.cCodClaPer	
					--inner join [HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae B			
	INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.URIRCCMAE B
		ON B.CCODSBS   = C.CCODSBS
		--ON B.CCODSBS  COLLATE SQL_Latin1_General_CP1_CI_AS = C.CCODSBS
						--on B.cCodSbs = C.CCODSBS
	INNER join CMACHYOCLI.dbo.CLIMPERNAT P				
		ON P.cCodCliente = C.CCODCLIENTE 														
	LEFT JOIN CMACHYOCLI.dbo.CLIMPERJur J
		ON J.cCodCliente = C.CCODCLIENTE 
	INNER JOIN CMACHYOCLI.dbo.[CLIMDirecc] DC							
		ON DC.cCodCliente = G.CCODCLIENTE and DC.bDirPredet = '1'
	INNER JOIN [GenTDepartame] DEP1
		ON DEP1.cCodDepart = DC.cCodDepart
	INNER JOIN [GentProvincia] PRO1
		ON pro1.cCodProvin = DC.cCodProvin and pro1.cCodDepart = DC.cCodDepart
	INNER JOIN [GentDistrito] DIS1
		ON dis1.cCodDistri = DC.cCodDistri	 and dis1.cCodProvin = DC.cCodProvin 
			and dis1.cCodDepart = DC.cCodDepart			
	INNER JOIN GENTZona Z
		ON Z.cCodZona = DC.cCodZona 
			AND  Z.cCodDepart = DC.cCodDepart
			AND Z.cCodProvin = DC.cCodProvin
			AND Z.cCodDistri = DC.cCodDistri	
	INNER JOIN GENTCodCiiu CI
		ON CI.cCodCiiu = C.cCodCiiu									
	INNER JOIN KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre
	INNER JOIN KpyMSolicitud S
		ON S.cCodSolCre = CRE.cCodSolCre
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna
	INNER JOIN KPYMConvenios CO 
		ON CO.cCodConven = CRE.cCodConven 		
	LEFT JOIN gentgruconv GGC
		ON GGC.cCodGruCon =  CO.cSectorCon						
	LEFT JOIN KpyTZonCreCli TZ
		ON TZ.nCodZonCre = C.nCodZonCRE
			AND TZ.lconEstado = '1' 
	INNER JOIN GENTRelInstitu RI
		ON RI.cCodRelIns = C.cCodRelIns
	INNER JOIN GENTNivEmpres NE
		ON NE.cCodNivEmp = C.cCodNivEmp
	INNER JOIN GENTSecEcon SE
		ON SE.cCodSecEco = C.cCodSecEco					--/*
	LEFT JOIN [GENTOficinas] O1 
		ON O1.cCodOficin = C.cCodOfiMod and O1.lConEstado = '1'							
	LEFT JOIN [GENTOficinas] O2 
		ON O2.cCodOficin = C.cCodOficina and O2.lConEstado = '1'			
	INNER JOIN GENDCodCiiu DCIIU
		ON DCIIU.ccodciudet = C.ccodciudet
	INNER JOIN KPYTTipRecurs TR
		ON TR.cCodTipRec = CRE.cCodTipRec
	INNER JOIN GENTNivInstru NI
		ON NI.cCodNivIns = P.cCodNivIns and NI.lConEstado = '1'												
WHERE CRE.cEstCreCon IN ('F','H')	
	AND CRE.cCodTipCre = '04'
			--Order By C.cCodCliente	
	) AS TMP	
			
			-- (1,454 row(s) affected)  
	
CREATE NONCLUSTERED INDEX #tab01_CodigoCliente_IXN ON #tab01(CodigoCliente)
CREATE NONCLUSTERED INDEX #tab01_CodigoCredito_IXN ON #tab01(CodigoCredito)	
CREATE NONCLUSTERED INDEX #tab01_LineaCredito_IXN ON #tab01(LineaCredito)
CREATE NONCLUSTERED INDEX #tab01_CodigoSBS_IXN ON #tab01(CodigoSBS)
CREATE NONCLUSTERED INDEX #tab01_CodigoFuenteIngreso_IXN ON #tab01(CodigoFuenteIngreso)

			/*
					Select * from #tab01
					-- (1,454 row(s) affected) -- JULIO 2015
					-- (1,500 row(s) affected) -- DICIEMBRE 2015 
			*/
	
	--02 Cliente registro cred hipotecario en el SF
	-- CMESPRO : 20150831

	/*
			Select top 10 * from [HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae A			
			Select top 10 * from [HYO00402].CRICMACHYO_DIARIO.dbo.urirccsal B	
			Select top 10 * from [HYO00402].CRICMACHYO_DIARIO.dbo.URIRCCMIFI F
				Select * from [HYO00402].CRICMACHYO_DIARIO.dbo.URIRCCMIFI F
				Where cNomIFI like '%caja%huancayo%'
				-- cCodIFI 00107		
	*/

		--  DROP TABLE #sbs01

SELECT * INTO #sbs01 FROM (
SELECT A.CCODSBS, A.CAPEPAT, A.CAPEMAT, A.CAPECAS,A.CPRINOM,A.CSEGNOM,A.CNUDOCI, A.NCANENT
					,B.CCODEMP, B.CTIPCRE, B.CCTACON, B.NSALDOS, B.CCALEMP	
FROM [HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae A	
	INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.urirccsal B	
		ON A.CCODSBS = B.CCODSBS		
WHERE LEFT(B.Cctacon, 4) 
		IN ('1411','1413', '1414','1415','1416','1421','1423','1424','1425','1426')
		AND B.CTIPCRE = '13'
		AND A.CCODSBS  -- = '0061152997'
			IN (SELECT DISTINCT (CodigoSBS) FROM #tab01 )
				-- Order By A.CCODSBS
				) AS tmp

		/*
			Select * from #sbs01
			Order By CCODSBS
		*/

		CREATE NONCLUSTERED INDEX #sbs01_CCODSBS_IXN ON #sbs01(CCODSBS)
				
	/*
			Select * from #sbs01
			Order By CCODSBS
		
			Select len(CCODSBS) from #sbs01
			Order By CCODSBS
				
			Select CTIPCRE
			From [HYO00402].CRICMACHYO_DIARIO.dbo.urirccsal B			
			Group By CTIPCRE

			Select *
			From [HYO00402].CRICMACHYO_DIARIO.dbo.urirccsal B			
			Where CCODEMP = '00107'
	*/
	
			Select * into #sbs02 from (Select top 1 * from #sbs01) as tmp
			Delete from #sbs02			


	--03 INSERTANDO UN SOLO CREDITO
	------------------------CURSOR SOLO UN CREDITO -----------------------------------
		Declare @CCODSBS char(10)			  		
			
			Declare cCursor01 CURSOR FOR	
			
			Select distinct CCODSBS from #sbs01 (NOLOCK) 					

			OPEN cCursor01
			FETCH cCursor01 into @CCODSBS
			WHILE (@@FETCH_STATUS=0)
			BEGIN	

			Insert Into #sbs02
				
				Select top 1 					
					CCODSBS,CAPEPAT,CAPEMAT,CAPECAS,CPRINOM,CSEGNOM,CNUDOCI,NCANENT,CCODEMP,CTIPCRE,CCTACON
					,NSALDOS,CCALEMP
				from #sbs01
				where CCODSBS = @CCODSBS																			
				
			FETCH cCursor01 INTO @CCODSBS
			END
			CLOSE cCursor01
			DEALLOCATE cCursor01

		-----------------------------------------------------------------------------
			/*
				Select * from #sbs02
					-- (1,427 row(s) affected)
			*/

		CREATE NONCLUSTERED INDEX #sbs02_CCODSBS_IXN ON #sbs02(CCODSBS)


		SELECT * into #tab02 from (
					Select A.* 
						,CredHipSistFinan =
							Case when CCODSBS is null or ccodsbs = '' then 'NO'
							ELSE 'SI' END						
					From #tab01 A
						INNER join #sbs02 B
							on A.CodigoSBS = B.cCodSBS
						) as tmp

			-- (1,453 row(s) affected)

			CREATE NONCLUSTERED INDEX #tab02_CodigoCliente_IXN ON #tab02(CodigoCliente)
			CREATE NONCLUSTERED INDEX #tab02_CodigoCredito_IXN ON #tab02(CodigoCredito)	
			CREATE NONCLUSTERED INDEX #tab02_LineaCredito_IXN ON #tab02(LineaCredito)
			CREATE NONCLUSTERED INDEX #tab02_CodigoSBS_IXN ON #tab02(CodigoSBS)
			CREATE NONCLUSTERED INDEX #tab02_CodigoFuenteIngreso_IXN ON #tab02(CodigoFuenteIngreso)


	/*
			select * from #tab01	
			
			Select * from GENTNivInstru

			select * from [HYO00402].CMACHYOCLI_MANIANA.dbo.CLIMEmpleador

			select * from GENTRelInstitu where lConEstado = '1'
			select * from SIPTRelInstitu where lConEstado = '1'

			Select * from GENTNivEmpres

	*/			
		
		
		/*
			Select cEstCE,* from [HYO00402].CMACHYOCLI_MANIANA.dbo.CLIMClientes where cEstCE is not null
			Select top 5 cEstCE,* from [HYO00402].CMACHYOCLI_MANIANA.dbo.CLIMRegCE

			Select top 10 *  from GENDCodCiiu
			Select * from GENDCodCiiu

			Select cCodTipRec,* from KPYDRecurso
			Select cCodTipRec,* from KPYTTipRecurs

			Select top 5 * from KPYDGARLINCRE
			

			Select * from GENDGarantia
			Where lconestado = '1'

			Select * from GENDSubTipGar
			Where lconestado = '1'

			Select * from GENDTipGaran
			Where lconestado = '1'

			Select * from GENTSubTipGar
			Where lconestado = '1'

			Select * from GENTTipGaran
			Where lEstTipGar = '1'

			Select * from KJUTTipGar

			Select * from KPYDGarLinCre

		*/


		--09 FUENTES DE ingreso
		-- drop table #ficod
		Select * into #ficod from (
			Select  
				A.cCodCliente, A.cCodFueIng, A.cCodTipFIn					
				,TipoFuenteIngreso = 
					Case A.cCodTipFIn
					when 'D' then 'DEPENDIENTE'
					when 'I' then 'INDEPENDIENTE'
					else 'NO REGISTRA' 
					END					
				,NombreFuenteIngreso = A.cNomEmp
			--from [HYO00402].CMACHYOCLI_MANIANA.dbo.CLIDFUEINGRESO A(NOLOCK)	
			FROM CMACHYOCLI.dbo.CLIDFUEINGRESO A
				inner join #tab02 B
					on A.cCodCliente = B.CodigoCliente	
						and B.CodigoFuenteIngreso = A.cCodFueIng
			--where B.CodigoCliente = '107010001983'
			) as tmp

		/*
				Select * from #ficod
				Order By cCodCliente

				Select cCodCliente,count(cCodCliente) from #ficod
				Group By cCodCliente
				Having count(cCodCliente) > 1
		*/

		CREATE NONCLUSTERED INDEX #ficod_cCodCliente_IXN ON #ficod(cCodCliente)	

		-- drop table #fi
		Select * into #fi from (
			Select top 1 cCodCliente,cCodFueIng,cCodTipFIn,TipoFuenteIngreso
			From #ficod
			) as tmp

		Delete from #fi

		-----------------------------------------------------------------------
		Declare @codclient char(12)			  		
			
		Declare cFI CURSOR FOR	

			Select distinct cCodCliente from #ficod (NOLOCK) 								

			OPEN cFI
			FETCH cFI into @codclient
			WHILE (@@FETCH_STATUS=0)
			BEGIN	

			Insert Into #fi								
					Select top 1 cCodCliente,cCodFueIng,cCodTipFIn,TipoFuenteIngreso
					From #ficod
					where cCodCliente = @codclient											
				
			FETCH cFI INTO @codclient
			END
			CLOSE cFI
			DEALLOCATE cFI	
	--------------------------------------------------------------------------------------	
		CREATE NONCLUSTERED INDEX #fi_cCodCliente_IXN ON #fi(cCodCliente)	
	-------------------------------------------------------------------------------------

		/*
				Select * from #fi

				Select cCodCliente,count(cCodCliente) from #fi
				Group By cCodCliente
				Having count(cCodCliente) > 1
		*/

		-- drop table #tab02
		Select * into #tab03 from (
				Select A.* , B.*
				From #tab02 A
					inner join #fi B
					 on A.CodigoCliente = B.cCodCliente
				) as tmp

		--(1,452 row(s) affected)

			CREATE NONCLUSTERED INDEX #tab03_CodigoCliente_IXN ON #tab03(CodigoCliente)
			CREATE NONCLUSTERED INDEX #tab03_CodigoCredito_IXN ON #tab03(CodigoCredito)	
			CREATE NONCLUSTERED INDEX #tab03_LineaCredito_IXN ON #tab03(LineaCredito)
			CREATE NONCLUSTERED INDEX #tab03_CodigoSBS_IXN ON #tab03(CodigoSBS)
			CREATE NONCLUSTERED INDEX #tab03_CodigoFuenteIngreso_IXN ON #tab03(CodigoFuenteIngreso)
			
			/*
					Select * from #tab02

					Select nMonTasGar,* from KPYDGARLINCRE
					Where cCodLinCre = '0020075279'
			*/

	-----------------------------------------------------------------------------------------------------
		
	--09 AGREGANDO GARANTIAS
		
			-- Drop table #tab077
			Select * into #tab077 from (
				Select A.CodigoCredito, GARLIN.cCodLinCre, CodigoGarantia = GARLIN.CCODGARCLI 
				,CodCliente = GARLIN.CCODCLIENTE 
				,TipoGarantia = GARLIN.CCODTIPGAR				
				,DescripcionTipoGarantia = TIPGAR.CDESTIPGAR
				, Moneda = GARLIN.CCODTIPMON 
				,MontoTasacionGarantia =  sum(isnull(GARLIN.nMonTasGar,0)) 	
				,MontoTasacionGarantiaSoles =  
					Case GARLIN.CCODTIPMON
					when '1'  then  sum(isnull(GARLIN.nMonTasGar,0)) 	
					when '2' then  sum(isnull(GARLIN.nMonTasGar,0)) * GARLIN.nTipCamGar			
					end																
				
				From #tab03 A										
					inner join KPYDGARLINCRE GARLIN (NOLOCK) 
						on GARLIN.cCodLinCre = A.LineaCredito
					inner JOIN GENDGARANTIA TIPGAR (NOLOCK)
						ON TIPGAR.CCODgarant = GARLIN.CCODTIPGAR and TIPGAR.lconestado = 1				
					INNER join CMACHYOCLI.dbo.CLIMGarCliente CG
						on CG.cCodCliente = GARLIN.cCodCliente 
							and CG.cCodTipGar = GARLIN.cCodTipGar
							and CG.cCodGarCli = GARLIN.cCodGarCli
					INNER join CMACHYOCLI.dbo.CLIDDirGarant CD
						on CD.cCodCliente = GARLIN.cCodCliente 
							and CD.cCodGarCli = GARLIN.cCodGarCli 			
				Where GARLIN.cCodEstGar = 'A'				
				Group By A.CodigoCredito, GARLIN.cCodLinCre , GARLIN.CCODGARCLI
				,GARLIN.CCODCLIENTE , GARLIN.CCODTIPGAR, GARLIN.CCODTIPMON	
				,TIPGAR.CDESTIPGAR ,GARLIN.nTipCamGar		
				) as tmp
		/*	
			Select * from #tab077
			Where CodCliente = '107014739098'
			Order By CodCliente

			Select CodCliente, count(CodCliente) from #tab077
			Group By CodCliente
			Having count(CodCliente) > 1

			Select cCodLinCre, count(cCodLinCre) from #tab077
			Group By cCodLinCre
			Having count(cCodLinCre) > 1			

			Select * from #tab077
			Where cCodLinCre = '0150019275'
		*/
				----------------------------------------------------------------------------------------
									
					-- drop table #tab078
					Select * into #tab078 from 
							(select top 1 cCodLinCre,DescripcionTipoGarantia
								,MontoTasacionGarantiaSoles
							from #tab077 ) as tmp
					-- Select * from #tab078
					Delete from #tab078

					  --UNA SOLA GARANTIA
					  Insert Into #tab078
							Select cCodLinCre,DescripcionTipoGarantia
								,MontoTasacionGarantiaSoles
							from #tab077 
							where cCodLinCre in (
									Select cCodLinCre --, count(CodigoGarantia) 
									from #tab077 
									Group By cCodLinCre
									Having count(CodigoGarantia) = 1 )
					  					  
					 -- MAS DE 2 GARANTIAS					 
					 -- drop table #tab079
					 Select * into #tab079 from 
						( select top 1 
							cCodLinCre,DescripcionTipoGarantia
							,MontoTasacionGarantiaSoles
							from #tab077 ) as tmp
					 -- Select * from #tab079
					 Delete from #tab079
					
					 -- drop table #tab079
					  Insert Into #tab079							
					  Select cCodLinCre,DescripcionTipoGarantia
							,MontoTasacionGarantiaSoles
					  from #tab077 
					  where cCodLinCre in (
									Select cCodLinCre --, count(CodigoGarantia) 
									from #tab077 
									Group By cCodLinCre
									Having count(CodigoGarantia) > 1 )
					  					  				
									
	----------------------------cursor -----------------------
					Declare @codLinCre char(18) 
				
					Declare cG01 CURSOR FOR
						select distinct cCodLinCre from #tab079 (NOLOCK)
					OPEN cG01
					FETCH cG01 into @codLinCre
					WHILE (@@FETCH_STATUS=0)
					BEGIN				
						Insert into #tab078
							Select top 1					
							cCodLinCre,DescripcionTipoGarantia='GarantiasMixtas'
							,MontoTasacionGarantiaSoles=sum(MontoTasacionGarantiaSoles)							
							from #tab079
							Where cCodLinCre = @codLinCre
							Group By cCodLinCre							

					FETCH cG01 INTO @codLinCre
					END
					CLOSE cG01
					DEALLOCATE cG01

			-------------------------------------------------------------------		
					
					-- Select * from #tab078
					

			--05 CRUCE
			-- Drop table #tab03
			Select * into #tab04 from (
				Select A.*					
					,B.DescripcionTipoGarantia,B.MontoTasacionGarantiaSoles		
				from #tab03 A				
					INNER join #tab078 B
						on B.cCodLinCre = A.LineaCredito
						) as tmp	

			CREATE NONCLUSTERED INDEX #tab04_CodigoCliente_IXN ON #tab04(CodigoCliente)
			CREATE NONCLUSTERED INDEX #tab04_CodigoCredito_IXN ON #tab04(CodigoCredito)	
			CREATE NONCLUSTERED INDEX #tab04_LineaCredito_IXN ON #tab04(LineaCredito)
			CREATE NONCLUSTERED INDEX #tab04_CodigoSBS_IXN ON #tab04(CodigoSBS)
			CREATE NONCLUSTERED INDEX #tab04_CodigoFuenteIngreso_IXN ON #tab04(CodigoFuenteIngreso)

		/*
				Select * from #tab04
					-- (1,388 row(s) affected)
		*/
		-------------------------------------------------------------------
		
		--03 CRUCE CON el PLAN PAGOS
			-- Drop table #tab03
		Select * into #tab061 from (	
			SELECT A.CodigoCredito 
				  ,PcCodCtaCre=B.cCodCtaCre,B.cCodPlaPag,B.cNumCuoPla,B.dFecVenPag
				  ,B.dFecPagCuo,B.NDIAVENCUO, B.cCodEstCuo 				  									 						 							
			FROM #tab04 A
				INNER JOIN [KPYDPLANPAGCRE] B
					ON B.cCodCtaCre = A.CodigoCredito
			GROUP BY B.cCodCtaCre,B.cCodPlaPag,B.cNumCuoPla,B.dFecVenPag,B.dFecPagCuo
					,B.NDIAVENCUO, B.cCodEstCuo 
					,A.CodigoCredito 
				--HAVING B.cCodPlaPag  = MAX (B.cCodPlaPag)
				--ORDER BY CCODCLIENTE 	
			) AS tmp

			-- Select * from #tab061

			--*****************************INDEXANDO*******************************
			
			CREATE NONCLUSTERED INDEX #tab061_CodigoCredito_IXN ON #tab061(CodigoCredito)
			CREATE NONCLUSTERED INDEX #tab061_PcCodCtaCre_IXN ON #tab061(PcCodCtaCre)
			CREATE NONCLUSTERED INDEX #tab061_cCodPlaPag_IXN ON #tab061(cCodPlaPag)
			CREATE NONCLUSTERED INDEX #tab061_cNumCuoPla_IXN ON #tab061(cNumCuoPla)									
			CREATE NONCLUSTERED INDEX #tab061_NDIAVENCUO_IXN ON #tab061(NDIAVENCUO)	

			--------------------***************************************************								

			--04 AGREGANDO CAMPOS PARA MORA PROMEDIO Y MAXIMA
				ALTER TABLE #tab061
				ADD MoraPromedio decimal (10, 5), MoraMax decimal (10,5)
					--,SumaDiasMora NUMERIC (10, 2)				
				
				/*

					SELECT * FROM #tab061	
					where CodigoCredito = '107004101005845063'

				*/
			------------ACTUALIZANDO LOS NEGATIVOS A 0-----
				UPDATE #tab061
				SET NDIAVENCUO = 0
				WHERE NDIAVENCUO < 0			
						
			--Select * from #tab03

	--05 INSERTANDO MORA PROMEDIO Y MORA MAXIMO.

			------------------CURSOR MORA PROMEDIO Y MORA MAXIMA --------------------------------
				Declare @ccodcliente1 char(12), @codcred char(18)
					,@MoraPromedio1 decimal (10, 5), @MoraMax1 decimal (10, 5)		
				
					Declare cCredCanc CURSOR FOR	
						Select distinct CodigoCredito from #tab061 (NOLOCK) 										

					OPEN cCredCanc
						FETCH cCredCanc into @codcred
						WHILE (@@FETCH_STATUS=0)
						BEGIN							
					
							set @MoraPromedio1 =
								(Select 
								 ceiling(avg (P.NDIAVENCUO))
								from [#tab061] P
								where P.CodigoCredito = @codcred									
									AND P.cCodPlaPag in  
										(select max(cCodPlaPag) from [#tab061] (NOLOCK)
											where CodigoCredito = @codcred))									
			
							set @MoraMax1 =
								(Select 				 
								 max (
								 (CASE WHEN P.NDIAVENCUO > 0 				 				 
								 THEN P.NDIAVENCUO
								 ELSE 0 END)) 
								from [#tab061] P
								where P.CodigoCredito = @codcred									
									AND cCodPlaPag in  
										(select max(cCodPlaPag) from [#tab061] (NOLOCK)
											where CodigoCredito = @codcred))								
																																																				
							UPDATE #tab061
							SET MoraPromedio = @MoraPromedio1
							WHERE CodigoCredito = @codcred 										

							UPDATE #tab061
							SET MoraMax = @MoraMax1
							WHERE CodigoCredito = @codcred 																							

						FETCH cCredCanc INTO @codcred
						END
						CLOSE cCredCanc
						DEALLOCATE cCredCanc

			-----------------------------------------------------------------------------

			--06 DISTINCT POR CADA CLIENTE
						
				-- Drop table #tab062
				Select * into #tab062 from 
					(SELECT top 1  		
						CodigoCredito, MoraPromedio, MoraMax
					 FROM #tab061
					 ) as tmp
				
				Delete from #tab062

				-- Select * from #tab062
				-- Drop table #tab062
				
	--07 INSERTANDO UN SOLO CREDITO
				------------------------CURSOR SOLO UN CREDITO -----------------------------------
	Declare @codcred01 char(18)			  		
			
		Declare cFI CURSOR FOR	
			
			Select distinct CodigoCredito from #tab061 (NOLOCK) 					

			OPEN cFI
			FETCH cFI into @codcred01
			WHILE (@@FETCH_STATUS=0)
			BEGIN	

			Insert Into #tab062
				
				Select top 1
					CodigoCredito, MoraPromedio, MoraMax
				from #tab061
				where CodigoCredito = @codcred01																		
				
			FETCH cFI INTO @codcred01
			END
			CLOSE cFI
			DEALLOCATE cFI

		-----------------------------------------------------------------------------
		
				-- Select * from #tab062 order by CodigoCredito
				-- (102,105 row(s) affected)

		--*****************************INDEXANDO*************************************
		CREATE NONCLUSTERED INDEX #tab062_CCODCLIENTE_IXN ON #tab062(CodigoCredito)
		--------------------*********************************************************			
	
		/*
				Select * from #tab062		
		*/

		Select * into #tab05 from (
				Select A.*, B.MoraPromedio, B.MoraMax 
				from #tab04 A				
					Inner join #tab062 B
					 on A.CodigoCredito = B.CodigoCredito
					 ) as tmp

		/*
			 Select * from #tab05
				-- (1,388 row(s) affected)
		*/

			CREATE NONCLUSTERED INDEX #tab05_CodigoCliente_IXN ON #tab05(CodigoCliente)
			CREATE NONCLUSTERED INDEX #tab05_CodigoCredito_IXN ON #tab05(CodigoCredito)	
			CREATE NONCLUSTERED INDEX #tab05_LineaCredito_IXN ON #tab05(LineaCredito)
			CREATE NONCLUSTERED INDEX #tab05_CodigoSBS_IXN ON #tab05(CodigoSBS)
			CREATE NONCLUSTERED INDEX #tab05_CodigoFuenteIngreso_IXN ON #tab05(CodigoFuenteIngreso)

		/*
			Select * from #tab05
			Where LineaCredito = '0010201544'

			Select DescripcionTipoGarantia from #tab05 
			Group By DescripcionTipoGarantia

			
			Select A.CodigoCredito, GARLIN.cCodLinCre, CodigoGarantia = GARLIN.CCODGARCLI 
				,CodCliente = GARLIN.CCODCLIENTE 
				,TipoGarantia = GARLIN.CCODTIPGAR				
				,DescripcionTipoGarantia = TIPGAR.CDESTIPGAR
				, TIPGAR.*														
				From #tab05 A										
					inner join KPYDGARLINCRE GARLIN (NOLOCK) 
						on GARLIN.cCodLinCre = A.LineaCredito
					inner JOIN GENDGARANTIA TIPGAR (NOLOCK)
						ON TIPGAR.CCODgarant = GARLIN.CCODTIPGAR and TIPGAR.lconestado = 1				
					INNER join [HYO00402].CMACHYOCLI_MANIANA.dbo.CLIMGarCliente CG
						on CG.cCodCliente = GARLIN.cCodCliente 
							and CG.cCodTipGar = GARLIN.cCodTipGar
							and CG.cCodGarCli = GARLIN.cCodGarCli
					INNER join [HYO00402].CMACHYOCLI_MANIANA.dbo.CLIDDirGarant CD
						on CD.cCodCliente = GARLIN.cCodCliente 
							and CD.cCodGarCli = GARLIN.cCodGarCli 			
				Where GARLIN.cCodEstGar = 'A'		
						AND GARLIN.CCODTIPGAR = 'NRDOI'						
						AND GARLIN.cCodLinCre = '0010201544' 

			Select * from GENDGARANTIA where ccodgarant = 'NRDOI' AND lconestado = '1'
			Select * from GENDGARANTIA where ccodgarant = 'NRDOI' AND lconestado = '1'
				/*
					ccodgarant	cdestipgar
					NRDOI		DOCUMENTO DE INMUEBLE INSCRITO
				*/
			*/

	--
			Select * into #tab06 from (
				Select A.*, RegGarHipot = 
								Case when A.DescripcionTipoGarantia like '%hipo%' 
											or A.DescripcionTipoGarantia like '%mixtas%' then 'SI'
								ELSE 'NO' END 
						  , RegGarNRDOI = 
								Case when A.DescripcionTipoGarantia like '%DOCUMENTO%INMUEBLE%INSCRITO%' then 'SI'
								ELSE 'NO' END 
				from #tab05 A
				-- Where LineaCredito = '0010201544'
				) as tmp

				
			CREATE NONCLUSTERED INDEX #tab06_CodigoCliente_IXN ON #tab06(CodigoCliente)
			CREATE NONCLUSTERED INDEX #tab06_CodigoCredito_IXN ON #tab06(CodigoCredito)	
			CREATE NONCLUSTERED INDEX #tab06_LineaCredito_IXN ON #tab06(LineaCredito)
			CREATE NONCLUSTERED INDEX #tab06_CodigoSBS_IXN ON #tab06(CodigoSBS)
			CREATE NONCLUSTERED INDEX #tab06_CodigoFuenteIngreso_IXN ON #tab06(CodigoFuenteIngreso)


		/*
			Select  
				*
			from #tab06
			Order By CodigoCliente				
				-- (1,388 row(s) affected)	
				
			Select top 2 * from [HYO00402].CMACHYOCLI_MANIANA.DBO.CLIDDireccion DD
					SELECT cCodConDom
					from [HYO00402].CMACHYOCLI_MANIANA.DBO.CLIDDireccion DD
					GROUP BY cCodConDom

			Select * from GENTConDomici CD where lConEstado = '0'
				
					left join [HYO00402].CMACHYOCLI_MANIANA.DBO.CLIDDireccion DD
						on DD.cCodCliente = C.cCodCliente
					left join GENTConDomici CD
						on CD.cCodConDom = DD.cCodConDom

			------------------------------------------------------------------
		*/

			SELECT * INTO #tab07 from (
					Select  A.*, CodTipoVivienda = isnull(DD.cCodConDom,0) 
							, TipoVivienda =
								Case DD.cCodConDom 
									when '0' then 'NO INDICADO'
									when '1' then 'PROPI0'
									when '2' then 'ALQUILADA'
									when '3' then 'EN USO O USUFRUCTO'									
									when '4' then 'PROPIA AUTOFINANCIADA'
									when '5' then 'PROPIA HEREDADO'
									when '6' then 'FAMILIAR'
									when '7' then 'ALQUILADO'
									when '8' then 'OTROS'
									else 'NO INDICADO' END																								
					From #tab06 A
						LEFT JOIN CMACHYOCLI.DBO.CLIDDireccion DD
							on DD.cCodCliente = A.cCodCliente
					-- Order By A.CodigoCliente	
					) as tmp

			CREATE NONCLUSTERED INDEX #tab07_CodigoCliente_IXN ON #tab07(CodigoCliente)
			CREATE NONCLUSTERED INDEX #tab07_CodigoCredito_IXN ON #tab07(CodigoCredito)	
			CREATE NONCLUSTERED INDEX #tab07_LineaCredito_IXN ON #tab07(LineaCredito)
			CREATE NONCLUSTERED INDEX #tab07_CodigoSBS_IXN ON #tab07(CodigoSBS)
			CREATE NONCLUSTERED INDEX #tab07_CodigoFuenteIngreso_IXN ON #tab07(CodigoFuenteIngreso)
	

SELECT   
	CodOficinaCliente,OficinaCliente,CodigoCliente,NombreCliente,TipoPersona,CodigoSBS
	,CodRelacionInstituc,RelacionInstituc,Email,FechaInicioSistFinan,FechaInicioEnCajaHyo,CIUU
	,DescActividad,CodSecEcomomico,DescSecEcomomico,TipoDocumento,DescripTipDoc,DocTributario
	,MontoNivelIngreso,FechaRegistro,UsuarioModif,FechaModif,CodOfinaModif,NombOfinaModif
	,TelefonoCliente,Direccion,CodZona,ZonaNDomi,CodDepartDomi,DepartDomi,CodProvinDomi,ProvinDomi
	,CodDistriDomi,DistriDomi,MontoNivelIngDolare,MontoNivelIngTC,CodNivelEmpresa,DescripNivEmpr
	,CodZonaCRedito,DescripZonaCredito,EstadoClienteEsp,NumRPM,CodCIIC3ra,DescripCIUU3ra,CodSolitud
	,CodEstCred,DetalleEstCred,NumCuoApro,MontoAprobCred,MontoCapDesemb,MontoMoraPagada,cCodTipCre
	,TipoCredito,SubTipoCredito,cCodProduc,ProductoCrediticio,cCodSubPro,SubProductoCrediticio
	,CodTipRecurso,DescTipRecurso,cCodTipMon,Moneda,CodDestinoCred,DescDestinoCredito
	,TasaInteresCred,DiasAtraso ,MoraPromedio,	MoraMax
	,FecDesemCred,FecReestruct,FecRepro,	CodigoAsesor
	,NombreAsesor,CredNormaloRefinan,CredJudicial,	CreCastig
	,CodigoFuenteIngreso, cCodTipFIn,	TipoFuenteIngreso
	,GarantiasdelCredito,	InstCredito,	InstFinanciera
	,DescripcionTipoGarantia	,MontoTasacionGarantiaSoles
	,FlagMiVivienda,	MontoCuotaInicial
	,CondicionNormal,	CondicionVencido,	MontoSalgoRepro,	CodOficinaCredito,	OficinaCredito
	,TasaCostoEfectivoAnual,	NumeroDependientes,	CodNivelInstruccion,	DesNivelInstruccion
	,NumEntRCC,CalifRCC,	CalifRCCDet,	Porcen0,	Porcen1,	Porcen2,	Porcen3,	Porcen4
	,CodigoCredito,	LineaCredito	
	,TipoTasa,	DetalleTipoTasa,	PlazoInicial,	CuotasAprobadas,	DiasGracia,	FormaPago
	,CodigoRecurso	,CodigoPlazo,	CreditoNormalRefinanciado,	CódigoRefinanciamiento
	,CodigoReprogramacion	,CredHipSistFinan,	RegGarHipot,	RegGarNRDOI
	,CodTipoVivienda	,TipoVivienda
INTO  #tab08
FROM #tab07

SELECT * FROM #tab08


SELECT	
		CodOficinaCliente,	OficinaCliente,	NombreCliente,	TipoPersona,	RelacionInstituc,	Email,	FechaInicioSistFinan,	
		FechaInicioEnCajaHyo,	DescSecEcomomico,	DescripTipDoc,	NroDNI = DocTributario , MontoNivelIngreso,	NombOfinaModif,	
		TelefonoCliente,	Direccion,	ZonaNDomi,	DepartDomi,	ProvinDomi,	DistriDomi,	MontoNivelIngDolare, MontoNivelIngTC,	
		DescripNivEmpr,	DescripZonaCredito,	NumRPM,	DescripCIUU3ra,	CodEstCred,	DetalleEstCred,	NumCuoApro,	MontoAprobCred,
		MontoCapDesemb,	MontoMoraPagada,	TipoCredito,	SubTipoCredito,	ProductoCrediticio,	SubProductoCrediticio,	DescTipRecurso,
		Moneda,	DescDestinoCredito,	TasaInteresCred, DiasAtraso, FecDesemCred,	FecReestruct,	CodigoAsesor,	NombreAsesor,	
		CredNormaloRefinan,	CredJudicial,	CreCastig,	TipoFuenteIngreso,	GarantiasdelCredito,	DescripcionTipoGarantia,
		CodOficinaCredito,	OficinaCredito,	DesNivelInstruccion,	NumEntRCC,	DetalleTipoTasa,	PlazoInicial,	CodigoPlazo,	
		CreditoNormalRefinanciado,	CódigoRefinanciamiento,	CodigoReprogramacion,	CredHipSistFinan,	RegGarHipot,	RegGarNRDOI,	
		CodTipoVivienda,	TipoVivienda

FROM #tab08


		/*
			Drop Table #tab01
			Drop Table #tab02
			Drop Table #tab03			
			Drop Table #tab04
			Drop Table #tab05
			Drop Table #tab06
			Drop Table #tab07
			Drop Table #tab08
			Drop Table #tab062
			Drop Table #tab061
			Drop Table #tab078
			Drop Table #tab077
			Drop Table #tab079
			Drop Table #fi								
			Drop Table #ficod

		*/