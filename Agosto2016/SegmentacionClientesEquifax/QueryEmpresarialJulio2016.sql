
	/*
	
			EMPRESARIAL

			Agencia, Tipo de Persona, Calificación, Sexo, Edad, Profesión, estado Civil,
			Carga Familiar, Ventas, Otros Ingresos, Obligaciones del Negocio, 
			Gastos Familiares, Ratio de apalancamiento, ROA, ROE, Tipo de Garantía
			Tipo de Moneda del último crédito, Religión, Promedio de atrasos (máximo),
			atraso de cuota (máximo), Región/provincia/distrito/zona,
			Actividad Económica, Sector Económico, 
			Tipo de cliente (persona natural o jurídica), Tipo de Documento de Identificación
			Numero de documento de identificación,
			Antigüedad de la Actividad, Número de entidades financieras
			Número de Tarjetas de créditos no utilizadas,
			Años que trabaja con la Caja,
			Código de Clasificación de Cartera 
				(00: NORMAL 01:CPP 02: DEFICIENTE 03: DUDOSO 04: PERDIDA),
			Código del Producto, Código del Sub producto, Tipo de tasa compensatoria
			Plazo del crédito, Plan de inversión 

	*/

	/*
	SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
	DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
		set @nTipCambio = (
			SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
				nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE left(cast(dFecTipCam as date),10) ='2015-09-01'				
				)
	--Select @nTipCambio

	--Select * into #tab01 from (

	Select 		
			ROW_NUMBER() 
			OVER(PARTITION BY CLI.cCodCliente
					ORDER BY left(cast(CRE.dFecDesCre as date),10) ) AS Secuencia 				
			,CLI.cCodCliente AS 'CodigoCliente'		
			,CLIM.cNomCliente AS 'NombreCliente'
			,DireccionDomicilio = REPLACE(rtrim(DC.cDirCliente),'.','')	
			,DireccionReferencia = DC.cDirCliRef
			,Zona = cNomZona
			,DIS1.cNomDistri as 'Distrito'		 					 			
			,PRO1.cNomProvin AS 'Provincia' 			
			,DEP1.cNomDepart AS 'Departamento'	
			--Datos del credito			
			,CRE.cCodCtaCre AS 'CodigoCredito'
			,CLI.cCodLinCre			
			,STC.cDesTipCre AS 'TipoCredito'
			,STC.cDesSubTip AS 'SubTipoCredito'			 
			,STC.cDesProCre AS 'ProductoCrediticio' 			 
			,STC.cDesSubcRE AS 'SubProductoCrediticio' 										
			,CRE.nMonCapDes as 'MontoDesembolso' 
			,(CRE.nMonCapDes - CRE.nMonCapPag) AS 'SaldoCapital'
			,case cre.cCodTipMon
			when '1' then 'SOLES'
			when '2' then 'DOLARES'
			end AS 'Moneda'
			,TipoCambio = @nTipCambio
			,MontoDesembolsoenSoles = 
				case cre.cCodTipMon
				WHEN '1' THEN CRE.nMonCapDes
				WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
				END					
			,SaldoCapitalenSoles = 
				case cre.cCodTipMon
				WHEN '1' THEN (CRE.nMonCapDes - CRE.nMonCapPag)
				WHEN '2' THEN @nTipCambio * (CRE.nMonCapDes - CRE.nMonCapPag)
				END								
			,TEM=CRE.nTasintCom	
			,NumeroCuotas=CRE.nNumCuoApr
			,EstadoCredito =
			 Case CRE.cEstCreCon
			 when 'G' then 'CANCELADO' 
			 ELSE D.cDesConCre
			 END														 
			,left(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolsoCredito'
			,Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
			,NombreMes =DATENAME(month, CRE.DFECDESCRE)	
			--,CRE.cEstCreCon
			--,EC.cDescriEst AS 'EstadoCredito'			
			,CRE.cCodUsuAna AS 'CodAsesorActual'
			,SP.cNomPerson AS 'NombreAsesorActual'	
			,Oficina = O.cDesOficin										
			,Zona = ZON.cDesZona											
	FROM [KPYMCRECONVEN] CRE (NOLOCK)		
			INNER JOIN [GENMCRECLI] CLI 
				ON CLI.cCodCtaCre = CRE.cCodCtaCre
			INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
				ON CLIM.cCodCliente = CLI.cCodCliente
			INNER JOIN [KPYTSUBTIPCRE] STC
				ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
				AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
			INNER JOIN KPYTEstCreCon EC 
				ON EC.cEstCreCon = CRE.cEstCreCon
			INNER JOIN [GENTOficinas] O 
				ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
			INNER JOIN [Gentofizonas] GOZ
				ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
			INNER JOIN [GentZonas] ZON
				ON ZON.nCodZona = GOZ.nCodZona	
			inner JOIN [sipmpersonal] SP 
				ON SP.cCodPerson = CRE.cCodUsuAna	
			--condicion credito 
			 INNER JOIN [KPYTConCredit] D
				ON D.cCondicCon = CLI.cCondicCon			 

			left join HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMDirecc] DC				
				on DC.cCodCliente = CLIM.CCODCLIENTE and DC.bDirPredet = '1'
			
			INNER JOIN [GenTDepartame] DEP1
				ON DEP1.cCodDepart = DC.cCodDepart
			INNER JOIN [GentProvincia] PRO1
				ON pro1.cCodProvin = DC.cCodProvin and pro1.cCodDepart = DC.cCodDepart
			INNER JOIN [GentDistrito] DIS1
				ON dis1.cCodDistri = DC.cCodDistri	 and dis1.cCodProvin = DC.cCodProvin 
					and dis1.cCodDepart = DC.cCodDepart					
			
			INNER JOIN GENTZona Z
				ON Z.cCodZona = DC.cCodZona 
					and Z.cCodDepart = DC.cCodDepart
					and Z.cCodProvin = DC.cCodProvin
					and Z.cCodDistri = DC.cCodDistri						 								

		WHERE CRE.cEstCreCon in ('F','H','I','G')	
			and CRE.cCodTipCre in ('02','09','10','11','12','13')							
		
		*/

		-------------------------------------------------------------------------------

		/*

		Select 
			cCodTipCre,cCodSubTip,cCodProduc,cCodSubPro,cDesTipCre,cDesSubTip
			,cDesProCre,cDesSubCre, lEstado 
		From [KPYTSUBTIPCRE]
		Where lEstado = '1'  
			-- and cDesSubCre like '%EMPRESARIAL%' 
			and cCodTipCre in ('02','09','11','12','13')
			-- and cCodTipCre = '03'
			-- and cCodTipCre = '04'
		Order By cCodTipCre,cCodSubTip,cCodProduc,cCodSubPro
		-- ('02','05','06','07','08','09','10','11','12','13')	
		*/

	/*
	SET LANGUAGE spanish;
	--Tipo cambio a junio 2015
	DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
	set @nTipCambio = (
		SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
			nTipCambio = nTipCamFij
		FROM GENTTipCambio
		WHERE left(cast(dFecTipCam as date),10) ='2015-09-01'				
				)
	--Select @nTipCambio
	*/

	--Select * into #tab01 from (

	/*
	Select 		
			/*
			ROW_NUMBER() 
			OVER(PARTITION BY CLI.cCodCliente
					ORDER BY left(cast(CRE.dFecDesCre as date),10) ) AS Secuencia 				
			*/

			C.cCodCliente AS 'CodigoCliente'		
			--,CLIM.cNomCliente AS 'NombreCliente'			
			,CodOficina = CRE.cCodOficin
			,Oficina = O.cDesOficin
			--Datos del credito			
			,CANT_CRED = count(CRE.cCodCtaCre) 						
			,TipoPersona = T.CdesCorta
			,CREDITOS_MICROEMPRESAS =
				Case when CRE.cCodTipCre = '02' then count(CRE.cCodCtaCre)
				else 0 end										
			,EMPRESARIAL  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '01' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIVIP_EMPRESA =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '02' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,PRESTAMITO =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '03' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDICASA_HABITACIONAL_COMERCIAL  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '04' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIGAS_VEHICULAR =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '05' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,PROYECTOS_CONSTRUCCION =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '06' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CRED_ENT_TECNICAS  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '07' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,AUTOMÁTICO  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '08' 
				then count(CRE.cCodCtaCre)
				else 0 end			
			,AGROPECUARIO  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '09' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,SOLIDARIO  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '10' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIMUJER  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '11' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CARTAS_FIANZAS  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '12' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,LEASING  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '13' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIRUEDAS  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '14' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDI_ECOLOGICO  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '15' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,PROMOTOR_INMOBILIARIO  =
				Case when CRE.cCodTipCre = '02' and CRE.cCodSubPro = '16' 
				then count(CRE.cCodCtaCre)
				else 0 end	


			,EMP_DEL_SISTEMA_FINANCIERO =
				Case when CRE.cCodTipCre = '09' then count(CRE.cCodCtaCre)
				else 0 end	
			,EMP_IFIS_IMFS   =
				Case when CRE.cCodTipCre = '09' and CRE.cCodSubPro = '01' 
				then count(CRE.cCodCtaCre)
				else 0 end					
				
					
			,CREDITO_GRANDES_EMPRESAS =
				Case when CRE.cCodTipCre = '11' then count(CRE.cCodCtaCre)
				else 0 end

			,EMPRESARIAL  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '01' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIVIP_EMPRESA  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '02' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,PROYECTOS_DE_CONSTRUCCION  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '03' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CRED_ENT_TECNICAS  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '04' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,AGROPECUARIO  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '05' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CARTAS_FIANZAS  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '06' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,LEASING  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '07' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,PROMOTOR_INMOBILIARIO  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '08' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIGAS_VEHICULAR  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '09' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,SOLIDARIO  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '10' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDICASA_HABITACIONAL_COMERCIAL  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '13' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,AUTOMATICO  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '14' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDI_ECOLOGICO  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '15' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIRUEDAS  =
				Case when CRE.cCodTipCre = '11' and CRE.cCodSubPro = '16' 
				then count(CRE.cCodCtaCre)
				else 0 end			
				

			,CREDITO_MEDIANAS_EMPRESAS =
				Case when CRE.cCodTipCre = '12' then count(CRE.cCodCtaCre)
				else 0 end
			,EMPRESARIAL  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '01' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIVIP_EMPRESA =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '02' 
				then count(CRE.cCodCtaCre)
				else 0 end				
			,CREDICASA_HABITACIONAL_COMERCIAL  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '04' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIGAS_VEHICULAR =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '05' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,PROYECTOS_CONSTRUCCION =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '06' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CRED_ENT_TECNICAS  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '07' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,AUTOMÁTICO  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '08' 
				then count(CRE.cCodCtaCre)
				else 0 end			
			,AGROPECUARIO  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '09' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CARTAS_FIANZAS  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '10' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,LEASING  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '11' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIRUEDAS  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '12' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,PROMOTOR_INMOBILIARIO  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '13' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,SOLIDARIO  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '15' 
				then count(CRE.cCodCtaCre)
				else 0 end										
			,CREDI_ECOLOGICO  =
				Case when CRE.cCodTipCre = '12' and CRE.cCodSubPro = '17' 
				then count(CRE.cCodCtaCre)
				else 0 end		
				

			,CREDITO_PEQUENIA_EMPRESAS =
				Case when CRE.cCodTipCre = '13' then count(CRE.cCodCtaCre)
				else 0 end
			,EMPRESARIAL  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '01' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIVIP_EMPRESA =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '02' 
				then count(CRE.cCodCtaCre)
				else 0 end				
			,CREDICASA_HABITACIONAL_COMERCIAL  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '04' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIGAS_VEHICULAR =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '05' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,PROYECTOS_CONSTRUCCION =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '06' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CRED_ENT_TECNICAS  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '07' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,AUTOMÁTICO  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '08' 
				then count(CRE.cCodCtaCre)
				else 0 end			
			,AGROPECUARIO  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '09' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,SOLIDARIO  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '10' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIMUJER  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '11' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CARTAS_FIANZAS  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '12' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,LEASING  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '13' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDIRUEDAS  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '14' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,CREDI_ECOLOGICO  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '15' 
				then count(CRE.cCodCtaCre)
				else 0 end	
			,PROMOTOR_INMOBILIARIO  =
				Case when CRE.cCodTipCre = '13' and CRE.cCodSubPro = '16' 
				then count(CRE.cCodCtaCre)
				else 0 end					
				
			/*
			,CRE.cCodTipCre
			,TipoCredito = STC.cDesTipCre
			,STC.cDesSubTip AS 'SubTipoCredito'			 
			,STC.cDesProCre AS 'ProductoCrediticio' 			 
			,STC.cDesSubcRE AS 'SubProductoCrediticio' 													
			,NumeroCuotas=CRE.nNumCuoApr
			,EstadoCredito =
			 Case CRE.cEstCreCon
			 when 'G' then 'CANCELADO' 
			 ELSE D.cDesConCre
			 END														 	
			--,CRE.cEstCreCon
			--,EC.cDescriEst AS 'EstadoCredito'			
													
			*/								
	FROM [KPYMCRECONVEN] CRE (NOLOCK)		
			INNER JOIN [GENMCRECLI] G 
				ON G.cCodCtaCre = CRE.cCodCtaCre
			INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
				ON C.cCodCliente = G.cCodCliente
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
			inner join GENTClaPersona T
				on T.cCodClaPer = C.cCodClaPer	
	
	WHERE CRE.cEstCreCon in ('F','H','I','G')	
			and CRE.cCodTipCre in ('02','09','11','12','13')
	Group By C.cCodCliente, CRE.cCodTipCre, CRE.cCodSubPro, CRE.cCodOficin, O.cDesOficin, T.CdesCorta					
	Order By C.cCodCliente				
	
	*/
	
	/*	
	
	Select * from GENTClaPersona

	*/
	
	-- Drop table #tab01

SELECT  			
					C.cCodCliente AS 'CodigoCliente'		
					,C.cNomCliente AS 'NombreCliente'	
					,TipoPersona = T.CdesCorta						
					,TipoDocumento = TD.cCodTipDocId
					,DescripTipDoc =  TD.cDesCorta					
					,NroDoc = isnull(C.cNroDocIde,C.cNroDocTri)	
					,C.CCODSBS			
					,NumEntRCC = ISNULL(B.NCANENT,'0'), CalificacionRCC = isnull(B.CCLAFIN,'0')
					,Porcen0 = isnull(B.NPORCAL0,'0.00') ,Porcen1 = isnull(B.NPORCAL1,'0.00')
					,Porcen2 = isnull(B.NPORCAL2,'0.00') ,Porcen3 = isnull(B.NPORCAL3,'0.00')
					,Porcen4 = isnull(B.NPORCAL4,'0.00')

					,CodGenero = isnull(P.cCodSexo,'0'), DescGenero = GS.cDesSexo
					,AniosExistencia = 				
					 Case C.cCodClaPer					
					  When '1' then datediff(year, P.dFecNacCli, getdate())  --'P. NATURAL'
					  When '2' then datediff(year,J.dFecConsti,getdate()) --'PJ. SIN LUCRO'
					  When '3' then datediff(year,J.dFecConsti,getdate()) 
					  When '4' then datediff(year,J.dFecConsti,getdate()) 
					  When '5' then datediff(year,J.dFecConsti,getdate()) 
					  When '6' then datediff(year,J.dFecConsti,getdate()) 
					  When '7' then datediff(year,J.dFecConsti,getdate()) 
					  else 0
					  End	
					,CodProfesion = isnull(P.cCodProfes,'0999')	
					,DesProfesion = GP.cDesProfes				
					,CodEstCivil = isnull(P.cCodEstCiv,'0')
					,DescripEstCivil = GEC.cDesEstCiv
					,CargaFamiliar =  isnull(P.cNroPerCar,'0')

					,CodDepartDomi = isnull(DC.cCodDepart,'0'), DepartDomi = isnull(DEP1.cNomDepart,'NO INDICADO')
					,CodProvinDomi = isnull(DC.cCodProvin,'0'), ProvinDomi = isnull(PRO1.cNomProvin,'NO INDICADO')
					,CodDistriDomi = isnull(DC.cCodDistri,'0'), DistriDomi = isnull(DIS1.cNomDistri,'NO INDICADO')
					,CodZona = Z.cCodZona, ZonaNDomi = Z.cNomZona
					,CIUU = isnull(C.cCodCiiu,'9999')
					,DescActividad = isnull(CI.cdesactivi,'OTRAS ACTIVIDADES NO ESPECIFICADAS')
					,CodSecEcomomico = isnull(C.cCodSecEco,'O')											
					,DescSecEcomomico = isnull(SE.cDesSecEco,'OTRAS ACTIVIDADES DE SERVICIOS COMUNITARIOS,SOCIALES Y PERSONALES')								
					--Datos del credito			
					--,CANT_CRED = count(CRE.cCodCtaCre) 						
					,CodigoCredito = CRE.cCodCtaCre 				
					,CRE.cCodSolCre
					,Moneda = 
						Case CRE.cCodTipMon
						when '1' then 'SOLES'
						when '2' then 'DOLARES'
						end				
					,CRE.cCodTipCre
					,STC.cDesTipCre AS 'TipoCredito'
					,STC.cDesSubTip AS 'SubTipoCredito'			 
					,STC.cDesProCre AS 'ProductoCrediticio' 			 
					,STC.cDesSubcRE AS 'SubProductoCrediticio'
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
					,PlazoInicial = CRE.nNumDiaApr
					,CuotasAprobadas = CRE.nNumCuoApr
					,DiasGracia = CRE.nNumDiaGra
					,FormaPago= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
					,CodigoRecurso = CRE.cCodRecurs	
					,CodigoPlazo = CRE.cCodPlazo	
					,CreditoNormalRefinanciado = CRE.cCreNorRef	
					,CódigoRefinanciamiento = CRE.cCodRefina	
					,CodigoReprogramacion = CRE.cCodReprog	
					,EC.cDescriEst AS 'EstadoCredito'								
					,CRE.cEstCreCon											
					,EstadoContable =
					 Case CRE.cEstCreCon
					 when 'G' then 'CANCELADO' 
					 ELSE D.cDesConCre
					 END
					,DestinoCred = CRE.cCodDesCre	
					,DestinoCredito = D2.cDescriDes							
					,CodOficina = CRE.cCodOficin
					,Oficina = O.cDesOficin										 				
								
INTO #curEquifaxEmpresarial01
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GENMCRECLI] G 
		ON G.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = G.cCodCliente
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'	
					--condicion credito 
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTConCredit] D
		ON D.cCondicCon = G.cCondicCon		
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTClaPersona T
		ON T.cCodClaPer = C.cCodClaPer	
	INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae B			
		ON B.cCodSbs = C.CCODSBS
	INNER join [HYO00409\HISTORICO].CMACHYOCLI.dbo.CLIMPERNAT P				
		ON P.cCodCliente = C.CCODCLIENTE 
	LEFT JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.CLIMPERJur J
		ON J.cCodCliente = C.CCODCLIENTE 
	inner join [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMDirecc] DC							
		ON DC.cCodCliente = G.CCODCLIENTE and DC.bDirPredet = '1'					
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GenTDepartame] DEP1
		ON DEP1.cCodDepart = DC.cCodDepart
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GentProvincia] PRO1
		ON pro1.cCodProvin = DC.cCodProvin and pro1.cCodDepart = DC.cCodDepart
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GentDistrito] DIS1
		ON dis1.cCodDistri = DC.cCodDistri	 and dis1.cCodProvin = DC.cCodProvin 
		AND dis1.cCodDepart = DC.cCodDepart			
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTZona Z
		ON Z.cCodZona = DC.cCodZona 
		AND Z.cCodDepart = DC.cCodDepart
		AND Z.cCodProvin = DC.cCodProvin
		AND Z.cCodDistri = DC.cCodDistri	
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTCodCiiu CI
		ON CI.cCodCiiu = C.cCodCiiu			
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre					
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KpyMSolicitud S
		ON S.cCodSolCre = CRE.cCodSolCre
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTProfesiones GP
		ON GP.cCodProfes = P.cCodProfes
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTEstCivil GEC
		ON GEC.cCodEstCiv = P.cCodEstCiv and GEC.lConEstado = 1
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTSexo GS
		ON GS.cCodSexo = P.cCodSexo and GS.lConEstado = 1
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTTipDocIde TD
		ON TD.cCodTipDocId = C.cCodTipDocId
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTSecEcon SE
		ON SE.cCodSecEco = C.cCodSecEco
 
WHERE CRE.cEstCreCon in ('F','H')	
	AND CRE.cCodTipCre in ('02','09','11','12','13')	
			--Order By C.cCodCliente	
	
		
			/*
			
			Select * From #tab01
			-- (107,270 row(s) affected)
			
			*/

CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial01_CodigoCliente_IXN ON #curEquifaxEmpresarial01(CodigoCliente)
CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial01_CodigoCredito_IXN ON #curEquifaxEmpresarial01(CodigoCredito)	
CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial01_cCodSolCre_IXN ON #curEquifaxEmpresarial01(cCodSolCre)

		
	/*	
	------------------------------------------------------------------

	Select C.cCodSecEco from  [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
	Group By C.cCodSecEco

	Select * from  GENTSecEcon
	Select * from  GENTSecEconom

	Select * from KpyDBalCta0Sol
		-- Select * from KpyTPlantiBalCta
		
	Select * from KpyDBalCta1Sol
		-- Select * from KpyTSubCta1Bal			
		
	Select top 20 * from KpyDBalCta2Sol
	Where nNumEvaMes is not null
	Order By nNumEvaMes
		-- Select * from KpyTSubCta2Bal

	Select top 30 * from KpyDBalCta3Sol
	Where nNumEvaMes is not null
	Order By nNumEvaMes desc

	
	Select * from KpyDBalCta4Sol
	Where nNumEvaMes is not null
	Order By nNumEvaMes desc

	Select * from KpyDEvaSolici		

	----------------------------------------------------------------
	
	Select top 5 * From  KpyMSolicitud A
	Select Top 5 cCodSolCre,nNumEvaMes From KpyDEvaSolici					   
	Select top 5 * from KpydEpgEvaSol1 C						
		
		Select nNumEvaMes, count(nNumEvaMes)
		From KpydEpgEvaSol1 C	
		Group By nNumEvaMes
		Having count(nNumEvaMes) > 1
					
	------------------------------------------------------------------
		Select top 5 * From KpyMSolicitud A
		Select Top 5 * From KpyDEvaSolici						   
		Select Top 5 nMonVentas,* From KpydEpgEvaSol1 C
					

		Select top 5 * FROM KpyMSolicitud A 
		SELECT TOP 5 * FROM KpyDEvaSolici											
		Select top 5 * from KpyMEvaClient EVC 					
		Select top 5 * from KpyMEvaSolMes B
		Select top 5 * from KPYTTipBiepag TIPBIE						
		
		SELECT cCodCliente,
			cCodDepart = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 11,2),
			cCodDistri = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 13,2),
			cCodProvin = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 15,2),
			cCodzona = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 17,3),
			cDirEmp = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 21,256),
			cNomEmp = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cNomEmp), 21,256),
			cCodConLab = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cCodConLab), 21,20)
		Select top 5 *
		FROM CMACHYOCLI_201507..CliDFueIngreso A
		WHERE -- A.cCodCliente = @x_cCodClient and 
			cCodTipFin = 'I'
			GROUP BY A.cCodCliente
								
		Select * from KpyMConvenios H
		Select * from KPYTMotSolici I
		Select * from CMACHYOCLI_201507..CliMPernat J					
		Select * from CMACHYOCLI_201507..ClimClientes K					
		
		Select * from GENTConLaboral L
					
		Select * from KpyMScorinCre M
					
		Select * from KpytNivRieSco N
			ON M.nTotaScore Between N.nScoIniNiv And N.nScoFinNiv
				AND M.cModeScore = N.cCodTipMod
				AND N.lEstNivRie = 1
				AND A.cCodTipcre Like N.cCodTipcre
				AND A.cCodProduc Like RTRIM(N.cCodProduc)
		Select * from KpyTSubTipCre T
		Select * from KPYTTipActSco V
			ON A.ccodtipact =  V.cTipActScO
				AND V.CCODOFICIN = @x_cCodOficin
			

	Select *
	FROM KpyMSolicitud A 

	Select cAspExpAct,* from KpyMEvaSolMes

	SELECT TOP 250 *
	FROM KpyMEvaSolMes
 
 
	SP DE CONSULTA.
	Kpy_LisEvaSolMes_SP

	Select * from GENTClaPersona
	
	Select * from GENDCodCiiu
	Select * from GENTCodCiiu
	Select * from KPYTGirNegocio

	
	Select * from KPYTDesCreCon
	Select * from KPYTTipCreEco
	Select * from KPYTTipDesCre


	Select Profesion = isnull(cCodProfes,'0999'),* from GENTProfesiones
	-- Select Profesion = isnull(cCodProfes,'0999'),* from SIPTProfesion
	Select Profesion = isnull(cCodProfes,'0999'),* from  [HYO00402].CMACHYOCLI_MANIANA.dbo.CLIMPERNAT P

	Select * from GENTEstCivil

	*/
			

	-- Select top 1 nNumEvaMes,cCodSolCre from KpyDEvaSolici			

Select * into #DEvaSolici from (
	Select top 1 nNumEvaMes,cCodSolCre from [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KpyDEvaSolici			
) as tmp
		-- Drop table #DEvaSolici
		-- Select * from #DEvaSolici
Delete from #DEvaSolici

		
		----------------------------CURSOR EVALUACION-----------------------

Declare @codsolcre char(10) 				
Declare cE CURSOR FOR
			
	Select cCodSolCre from #curEquifaxEmpresarial01 (NOLOCK)									

OPEN cE
FETCH cE into @codsolcre
WHILE (@@FETCH_STATUS=0)
BEGIN			
					  
	Insert Into #DEvaSolici 					
	Select top 1 nNumEvaMes,cCodSolCre 	
	FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KpyDEvaSolici
	where cCodSolCre = @codsolcre						
			
FETCH cE INTO @codsolcre
END
CLOSE cE
DEALLOCATE cE
-------------------------------------------------------------------
	
		/*
				
		Select * From #tab01
			-- (107,270 row(s) affected)

		Select * from #DEvaSolici
		Order By nNumEvaMes asc
			-- (107,854 row(s) affected)

		Select * from #DEvaSolici
		Where nNumEvaMes = '1034104'
		1034104
		1080187

		nNumEvaMes	cCodSolCre
		1034104		0080051224
		1034104		0080050499
		1034104		0080047784
		1034104		0080048340

		Select  *
		FROM KpyDEvaSolici
		Where cCodSolCre = '0080051224'

		Select  *
		FROM KpyDEvaSolici
		Where cCodSolCre = '0080050499'

		Select  *
		FROM KpyDEvaSolici
		Where cCodSolCre = '0080047784'

		Select  *
		FROM KpyDEvaSolici
		Where cCodSolCre = '0080048340'

						Select * From #tab01
						where cCodSolCre in ('0080048340','0080047784','0080050499','0080051224')
						-- (108,898 row(s) affected)	



		-- cCodSolCre		
		Select cCodSolCre, count(cCodSolCre)	
		from #DEvaSolici
		Group By cCodSolCre
		Having count(cCodSolCre) > 1
		
		-- EXTRAYENDO LOS RATIOS
			Select * from KpyMEvaSolMes
			Where nNumEvaMes = '933090' --'1042185'

			Select top 1 * from KpyMEvaSolMes
			Where nNumEvaMes = '933090' --'1042185'

			Select len(nNumEvaMes) from KpyMEvaSolMes
			Order by len(nNumEvaMes) desc

			Select nNumEvaMes, count(nNumEvaMes) from KpyMEvaSolMes
			Group By nNumEvaMes
			Having count(nNumEvaMes) > 1
			Order By count(nNumEvaMes) desc

		  */
		
		/*
		
	
		Select * from #DEvaSolici
		Order By nNumEvaMes asc
			-- (107,854 row(s) affected)
				Select nNumEvaMes, count(nNumEvaMes) from #DEvaSolici
				Group By nNumEvaMes
				Having count(nNumEvaMes) > 1
				Order By count(nNumEvaMes) desc

		*/  

		-- Drop table #tab02

Select A.* , B.nNumEvaMes 			
INTO #curEquifaxEmpresarial02
From #curEquifaxEmpresarial01 A
	inner join #DEvaSolici B
on A.cCodSolCre = B.cCodSolCre


				-- Select * from #tab02
				-- (106,307 row(s) affected)

CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial02_CodigoCliente_IXN ON #curEquifaxEmpresarial02(CodigoCliente)
CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial02_CodigoCredito_IXN ON #curEquifaxEmpresarial02(CodigoCredito)	
CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial02_cCodSolCre_IXN ON #curEquifaxEmpresarial02(cCodSolCre)
CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial02_nNumEvaMes_IXN ON #curEquifaxEmpresarial02(nNumEvaMes)		

		--	Select cAspExpAct,* from KpyMEvaSolMes
		
		/*
		Select * from #tab02			
		-- (106,298 row(s) affected)

			Select * from #tab02
			Where nNumEvaMes = ''

		*/

		-- Drop table #EvaSol
		Select * into #EvaSol from (
				Select top 1
					nMonVentas,nCosVenPro,nUtilidBru,nGasOpeNeg,nGasPerson,nGasServic,nUtilidOpe,nObligaNeg
					,nOblNetNeg,nOtrIngUef,cDesIngUef,nIngFueNeg,cDesOtrUef,nImpOtrUef,nTotOblFam,nGasFamili
					,nMonEventu,nPorcenEve,nNumPerDep,nResultUef,nCapacPago,nTotPorEpg,nNumEvaMes
				From KpydEpgEvaSol1 
				) as tmp

		-- Select * from #EvaSol
		Delete from #EvaSol
				

		/*

		Select -- top 1			
					nMonVentas,nCosVenPro,nUtilidBru,nGasOpeNeg,nGasPerson,nGasServic,nUtilidOpe,nObligaNeg
					,nOblNetNeg,nOtrIngUef,cDesIngUef,nIngFueNeg,cDesOtrUef,nImpOtrUef,nTotOblFam,nGasFamili
					,nMonEventu,nPorcenEve,nNumPerDep,nResultUef,nCapacPago,nTotPorEpg,nNumEvaMes
		From KpydEpgEvaSol1 
		Where nNumEvaMes = '1080187'

		nNumEvaMes
		1034104
		1080187
		


		Select * into #EvaSolMes from (
				Select top 1 			
					--A.*
					B.nNumEvaMes
					,B.nLiqActPas, B.nSolPat, B.nRotCapTra, B.nRenAct, B.nRotInv, B.nAplFin
				From #DEvaSolici A
					INNER join KpyMEvaSolMes B
						on B.nNumEvaMes = A.nNumEvaMes
						) as tmp
		Delete from #EvaSolMes
		-- Select * from #EvaSolMes
		*/
		

		---------------------------- CURSOR EVALUACION -----------------------
			Declare @numeva char(7) 				
				Declare cEv CURSOR FOR					
				
				Select distinct nNumEvaMes from #curEquifaxEmpresarial02 (NOLOCK)					

				OPEN cEv
				FETCH cEv into @numeva
				WHILE (@@FETCH_STATUS=0)
				BEGIN			
					  
				Insert Into #EvaSol 					
					Select top 1					
					nMonVentas,nCosVenPro,nUtilidBru,nGasOpeNeg,nGasPerson,nGasServic,nUtilidOpe,nObligaNeg
					,nOblNetNeg,nOtrIngUef,cDesIngUef,nIngFueNeg,cDesOtrUef,nImpOtrUef,nTotOblFam,nGasFamili
					,nMonEventu,nPorcenEve,nNumPerDep,nResultUef,nCapacPago,nTotPorEpg,nNumEvaMes
					From KpydEpgEvaSol1 
					Where nNumEvaMes = @numeva
			
				FETCH cEv INTO @numeva
				END
				CLOSE cEv
				DEALLOCATE cEv

		-------------------------------------------------------------------

		/*
				
		Select * from #EvaSol
		Where nNumEvaMes = '1034104'
		order By nNumEvaMes
			-- (103,848 row(s) affected)
				Select nNumEvaMes, count(nNumEvaMes) from #EvaSol
				Group By nNumEvaMes
				Having count(nNumEvaMes) > 1
				Order By count(nNumEvaMes) desc

		*/
			-- DROP TABLE #tab03
			Select * into #curEquifaxEmpresarial03 from (
				Select A.* 				
					, Ventas = isnull(B.nMonVentas,0), OtrIngresos = isnull(B.nOtrIngUef,0)
					, ObligNegocio = isnull(B.nObligaNeg,0) , GastosFamiliares = isnull(B.nGasFamili,0)
					, UtilOpe = isnull(B.nUtilidOpe,0)
				From #curEquifaxEmpresarial02 A
					inner join #EvaSol B
						on B.nNumEvaMes = A.nNumEvaMes
						) as tmp
										
				--Order By CodigoCliente
				-- (102,305 row(s) affected)

		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial03_CodigoCliente_IXN ON #curEquifaxEmpresarial03(CodigoCliente)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial03_CodigoCredito_IXN ON #curEquifaxEmpresarial03(CodigoCredito)	
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial03_cCodSolCre_IXN ON #curEquifaxEmpresarial03(cCodSolCre)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial03_nNumEvaMes_IXN ON #curEquifaxEmpresarial03(nNumEvaMes)	

		/*
			Select nNumEvaMes,cCodSolCre from KpyDEvaSolici Where cCodSolCre = '0030048319'
			Select * from KpyDBalCta0Sol
		*/

			-- Drop table #EvaSolMes01
			Select * into #EvaSolMes01 from (
				Select top 1 								
					B.nNumEvaMes, B.cAspExpAct
					,B.nLiqActPas, B.nSolPat, B.nRotCapTra, B.nRenAct, B.nRotInv, B.nAplFin
				From KpyMEvaSolMes B					     
						) as tmp
				
				Delete from #EvaSolMes01

			-- Select * from #EvaSolMes01

			-- Select * from #DEvaSolici A

		----------------------------CURSOR EVALUACION-----------------------

			Declare @numeva02 char(7) 				
				Declare cEv02 CURSOR FOR
					
				Select distinct nNumEvaMes from #curEquifaxEmpresarial03 (NOLOCK)					

				OPEN cEv02
				FETCH cEv02 into @numeva02
				WHILE (@@FETCH_STATUS=0)
				BEGIN			
					  
				Insert Into #EvaSolMes01 					
					Select top 1
					B.nNumEvaMes, cAspExpAct = isnull(B.cAspExpAct,'VARIABLE')
					,nLiqActPas = isnull(B.nLiqActPas,0), nSolPat = isnull(B.nSolPat,0)
					,nRotCapTra = isnull(B.nRotCapTra,0), nRenAct = isnull(B.nRenAct,0)
					,nRotInv = isnull(B.nRotInv,0), nAplFin = isnull(B.nAplFin,0)
					From KpyMEvaSolMes B
					Where B.nNumEvaMes = @numeva02
			
				FETCH cEv02 INTO @numeva02
				END
				CLOSE cEv02
				DEALLOCATE cEv02

		-------------------------------------------------------------------

		/*
			Select * from #EvaSolMes01

			Select * from #EvaSolMes01
			WHERE cAspExpAct = ' '

			Select * from #EvaSolMes01
			WHERE cAspExpAct IS NULL
		*/

		UPDATE #EvaSolMes01
		SET cAspExpAct = 'VARIABLE'
		WHERE cAspExpAct = ''

		/*
			
			Select nNumEvaMes,count(nNumEvaMes) from #EvaSolMes01
			Group By nNumEvaMes
			Having count(nNumEvaMes) > 1	

			Select * from #tab03 (nolock) A
			-- (102,311 row(s) affected)
					
		*/

		-- Drop table #tab04
		Select * into #curEquifaxEmpresarial04 from (
			Select A.*
				,AntigActi = C.cAspExpAct
				,Liquidez = ISNULL(C.nLiqActPas,0), Solvencia = isnull(C.nSolPat,0)
				,RotacionCapital =  isnull(C.nRotCapTra,0), RentActivo = isnull(C.nRenAct,0)
				,RotInv = isnull(C.nRotInv,0), ApalFinan = isnull(C.nAplFin,0) 
			From #curEquifaxEmpresarial03 (nolock) A				
				inner join #EvaSolMes01 C
					on C.nNumEvaMes = A.nNumEvaMes
				) as tmp
			
	
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial04_CodigoCliente_IXN ON #curEquifaxEmpresarial04(CodigoCliente)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial04_CodigoCredito_IXN ON #curEquifaxEmpresarial04(CodigoCredito)	
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial04_cCodSolCre_IXN ON #curEquifaxEmpresarial04(cCodSolCre)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial04_nNumEvaMes_IXN ON #curEquifaxEmpresarial04(nNumEvaMes)

		/*
				Select *  from #tab04
				Order By CodigoCliente
				-- (102,311 row(s) affected)
		*/

		--------------------------------------------------------------------------------
		
		/*
			Select cCodCtaBal, cDesCtaBal, nMonCtaBal, nNumEvaMes
				From KpyDBalCta0Sol 
				Where nNumEvaMes = '771361'
					and cCodCtaBal in ('A1','A3')
		*/

		-- Drop table #Ratios
		Select * into #Ratios from (
				Select top 1 cCodCtaBal, cDesCtaBal, nMonCtaBal, nNumEvaMes
				From KpyDBalCta0Sol 
				) as tmp

		-- Select * from #Ratios
		Delete from #Ratios

		----------------------------CURSOR EVALUACION-----------------------

			Declare @numeva03 char(7) 				
				Declare cEv03 CURSOR FOR
					
				Select distinct nNumEvaMes from #curEquifaxEmpresarial04 (NOLOCK)					

				OPEN cEv03
				FETCH cEv03 into @numeva03
				WHILE (@@FETCH_STATUS=0)
				BEGIN			
					  
				Insert Into #Ratios 					
					Select cCodCtaBal, cDesCtaBal, nMonCtaBal, nNumEvaMes
					From KpyDBalCta0Sol 
					Where nNumEvaMes = @numeva03
						and cCodCtaBal in ('A1','A3')					
			
				FETCH cEv03 INTO @numeva03
				END
				CLOSE cEv03
				DEALLOCATE cEv03

		-------------------------------------------------------------------

		/*
		SELECT TOP 5 * FROM KpyDBalCta0Sol
		SELECT TOP 5 * FROM KpyDBalCta1Sol
		SELECT TOP 5 * FROM KpyDBalCta2Sol
		SELECT TOP 5 * FROM KpyDBalCta3Sol
		SELECT TOP 5 * FROM KpyDBalCta4Sol		
		
		Select * from #Ratios 
		Order By nNumEvaMes
		*/

		CREATE NONCLUSTERED INDEX #Ratios_nNumEvaMes_IXN ON #Ratios(nNumEvaMes)
		
		/*
		Select *  from #tab04
		Order By CodigoCliente
		-- (102,305 row(s) affected)


			Select A.* From #tab04 A


				Select * from #Ratios 
				Order By nNumEvaMes
		*/

			-- drop table #Ratios01
			Select * into #Ratios01 from (
				Select top 1 * from #Ratios 
				) as tmp 

			Delete from #Ratios01
			-- Select * from #Ratios01

			-- drop table #Ratios03
			Select * into #Ratios03 from (
				Select top 1 * from #Ratios 				
				) as tmp 
			
			Delete from #Ratios03
			-- Select * from #Ratios03


			/*
			Alter Table #tab04
			Add cCodCtaBalA1 char(2), cCodCtaBalA3 char(2),	cDesCtaBalA1 char(14), cDesCtaBalA3 char(14)
				,nMonCtaBalA1 numeric (10,5), nMonCtaBalA3 numeric (10,5)
			/*
			 Drop column cCodCtaBalA1 , cCodCtaBalA3 ,	cDesCtaBalA1 , cDesCtaBalA3 
				,nMonCtaBalA1 , nMonCtaBalA3
			*/
			*/
					
			----------------------------CURSOR EVALUACION-----------------------

			Declare @numeva04 char(7)
				/*
				,@cCodCtaBalA1 char(2), @cCodCtaBalA3 char(2),	@cDesCtaBalA1 char(14), @cDesCtaBalA3 char(14)
				,@nMonCtaBalA1 numeric (10,5), @nMonCtaBalA3 numeric (10,5)
				*/

				Declare cEv04 CURSOR FOR
					
				Select distinct nNumEvaMes from #Ratios (NOLOCK)					
				
				OPEN cEv04
				FETCH cEv04 into @numeva04
				WHILE (@@FETCH_STATUS=0)
				BEGIN			
					  
					/*
					Set @cCodCtaBalA1 = 
						(Select cCodCtaBal from #Ratios where nNumEvaMes = @numeva04 and cCodCtaBal = 'A1' )
					Set @cCodCtaBalA3 = 
						(Select cCodCtaBal from #Ratios where nNumEvaMes = @numeva04 and cCodCtaBal = 'A3' )
					Set @cDesCtaBalA1 = 
						(Select cDesCtaBal from #Ratios where nNumEvaMes = @numeva04 and cCodCtaBal = 'A1' )
					Set @cDesCtaBalA3 = 
						(Select cDesCtaBal from #Ratios where nNumEvaMes = @numeva04 and cCodCtaBal = 'A3')
					Set @nMonCtaBalA1 = 
						(Select nMonCtaBal from #Ratios where nNumEvaMes = @numeva04 and cCodCtaBal = 'A1')
					Set @nMonCtaBalA3 = 
						(Select nMonCtaBal from #Ratios where nNumEvaMes = @numeva04 and cCodCtaBal = 'A3')					
				
					SELECT @cCodCtaBalA1, @cCodCtaBalA3, @cDesCtaBalA1, @cDesCtaBalA3, @nMonCtaBalA1
						,@nMonCtaBalA3
					*/

					Insert into #Ratios01
						Select * 
						From #Ratios
						Where nNumEvaMes = @numeva04
							and cCodCtaBal = 'A1'

					Insert into #Ratios03
						Select * 
						From #Ratios
						Where nNumEvaMes = @numeva04
							and cCodCtaBal = 'A3'
								
			--/*			
				FETCH cEv04 INTO @numeva04
				END
				CLOSE cEv04
				DEALLOCATE cEv04
			--*/
		-------------------------------------------------------------------

		/*
		Select * from #Ratios01 Order By nNumEvaMes
		Select * from #Ratios03 Order By nNumEvaMes
		
		Select *  from #tab04
		Order By CodigoCliente
		-- (102,311 row(s) affected)
		*/

		/*
		Select * from #Ratios
		where nNumEvaMes = '771361'
		*/

		-- DROP TABLE #tab05
		Select * into #curEquifaxEmpresarial05 from (
				Select A.* 
					,ROA = round(((A.UtilOpe / B.nMonCtaBal) * 100),2)
					,ROE = round(((A.UtilOpe / C.nMonCtaBal) * 100),2)
					,cCodCtaBal1 = B.cCodCtaBal, cDesCtaBal1 = B.cDesCtaBal, nMonCtaBal1 = B.nMonCtaBal
					,nNumEvaMes1 = B.nNumEvaMes
					,cCodCtaBal3 = C.cCodCtaBal, cDesCtaBal3 = C.cDesCtaBal, nMonCtaBal3 = C.nMonCtaBal
					,nNumEvaMes3 = C.nNumEvaMes
				From #curEquifaxEmpresarial04 A
					inner join #Ratios01 B
						on B.nNumEvaMes = A.nNumEvaMes
					inner join #Ratios03 C
						on C.nNumEvaMes = A.nNumEvaMes
				Where B.nMonCtaBal > 0 and C.nMonCtaBal > 0
				--Order By A.CodigoCliente
				) as tmp
				
							
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial05_CodigoCliente_IXN ON #curEquifaxEmpresarial05(CodigoCliente)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial05_CodigoCredito_IXN ON #curEquifaxEmpresarial05(CodigoCredito)	
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial05_cCodSolCre_IXN ON #curEquifaxEmpresarial05(cCodSolCre)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial05_nNumEvaMes_IXN ON #curEquifaxEmpresarial05(nNumEvaMes)

		/*
		
			Select A.* from #tab05 A
			Order By A.CodigoCliente
		-- (102,114 row(s) affected)
		
		*/

		/*
		Select A.* from #tab05 A
		Order By A.CodigoCliente
		*/

		Select * into #curEquifaxEmpresarial06 from (
				Select top 1 A.CodigoCredito from #curEquifaxEmpresarial05 A
				) as tmp

		Delete from #curEquifaxEmpresarial06
		-- Select * from #tab06
		-- DROP TABLE #tab06

		----------------------------CURSOR EVALUACION-----------------------

			Declare @cCodCred char(18)			

				Declare cCred01 CURSOR FOR
					
				Select A.CodigoCredito from #curEquifaxEmpresarial05 A (NOLOCK)									
				
				OPEN cCred01
				FETCH cCred01 into @cCodCred
				WHILE (@@FETCH_STATUS=0)
				BEGIN								  
				
					Insert into #curEquifaxEmpresarial06
						Select A.CodigoCredito from #curEquifaxEmpresarial05 A (NOLOCK)													
						Where CodigoCredito = @cCodCred							
												
				FETCH cCred01 INTO @cCodCred
				END
				CLOSE cCred01
				DEALLOCATE cCred01
			
		-------------------------------------------------------------------

		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial06_CodigoCredito_IXN ON #curEquifaxEmpresarial06(CodigoCredito)	

		--03 CRUCE CON el PLAN PAGOS
			-- Drop table #tab03
		Select * into #tab061 from (	
			SELECT A.CodigoCredito 
				  ,PcCodCtaCre=B.cCodCtaCre,B.cCodPlaPag,B.cNumCuoPla,B.dFecVenPag
				  ,B.dFecPagCuo,B.NDIAVENCUO, B.cCodEstCuo 				  									 						 							
			FROM #curEquifaxEmpresarial06 A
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

			/*
				Select * from #tab061																	
				Where CodigoCredito = '107004101005845063'
			*/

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
			Select A.* from #tab05 A
			Order By A.CodigoCliente
			-- (102,114 row(s) affected)

			Select * from #tab062 order by CodigoCredito
			*/

			Select * into #curEquifaxEmpresarial07 from (
				Select A.*, B.MoraPromedio, B.MoraMax 
				from #curEquifaxEmpresarial05 A				
					Inner join #tab062 B
					 on A.CodigoCredito = B.CodigoCredito
					 ) as tmp

		-- Select * from #tab07

		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial07_CodigoCliente_IXN ON #curEquifaxEmpresarial07(CodigoCliente)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial07_CodigoCredito_IXN ON #curEquifaxEmpresarial07(CodigoCredito)	
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial07_cCodSolCre_IXN ON #curEquifaxEmpresarial07(cCodSolCre)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial07_nNumEvaMes_IXN ON #curEquifaxEmpresarial07(nNumEvaMes)	
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial07_CCODSBS_IXN ON #curEquifaxEmpresarial07(CCODSBS)	

		----------------------------------------------------------------------------------------
		--09 AGREGANDO GARANTIAS
		
			-- Drop table #tab077
			Select * into #tab077 from (
				Select A.CodigoCredito, GARLIN.cCodLinCre, CodigoGarantia = GARLIN.CCODGARCLI 
				,CodCliente = GARLIN.CCODCLIENTE 
				,TipoGarantia = GARLIN.CCODTIPGAR
				--,GARLIN.CCODTIPMON 
				,DescripcionTipoGarantia = TIPGAR.CDESTIPGAR
				, Moneda = GARLIN.CCODTIPMON -- M.CDESCORTA
				,MontoGravamen=  sum(isnull(GARLIN.nMonGraGarSol,0)) -- sum(GARLIN.nMonTasGar)
				--,MontoGravamen=  sum(GARLIN.nMonGraGarSol) -- sum(GARLIN.nMonTasGar)
				,MontoGravamenSoles =  
					Case GARLIN.CCODTIPMON
					when '1'  then  sum(isnull(GARLIN.nMonGraGarSol,0)) -- sum(GARLIN.nMonTasGar)
					--when '1'  then  sum(GARLIN.nMonGraGarSol) -- sum(GARLIN.nMonTasGar)
					when '2' then  sum(isnull(GARLIN.nMonGraGarSol,0)) * GARLIN.nTipCamGar
					--when '2' then  sum(GARLIN.nMonGraGarSol) * GARLIN.nTipCamGar
					end													
				,DeparGarantia = isnull(DE.cCodDepart,'0')				
				,ProvGarantia = isnull(PR.cCodProvin,'0')				
				,DisttGarantia = isnull(DI.cCodDistri,'0') 
				--FROM KPYMCRECARFIA FIA (NOLOCK)
				From #curEquifaxEmpresarial07 A					
					inner JOIN GENMCRECLI GEN (NOLOCK) 
						ON (GEN.CCODCTACRE = A.CodigoCredito)						
					inner join KPYDGARLINCRE GARLIN (NOLOCK) 
						on GARLIN.cCodLinCre = GEN.cCodLinCre
					inner JOIN GENDGARANTIA TIPGAR (NOLOCK)
						ON TIPGAR.CCODgarant = GARLIN.CCODTIPGAR and TIPGAR.lconestado = 1
					/*
					inner JOIN GENTMONEDA M (NOLOCK) 
						ON M.CCODTIPMON = GARLIN.CCODTIPMON										
					Inner join KPYDGarLinCre DG	
						on DG.cCodLinCre = A.cCodLinCre								
					*/
					INNER join CMACHYOCLI.dbo.CLIMGarCliente CG
						on CG.cCodCliente = GARLIN.cCodCliente 
							and CG.cCodTipGar = GARLIN.cCodTipGar
							and CG.cCodGarCli = GARLIN.cCodGarCli
					INNER join CMACHYOCLI.dbo.CLIDDirGarant CD
						on CD.cCodCliente = GARLIN.cCodCliente 
							and CD.cCodGarCli = GARLIN.cCodGarCli 	
					/*
					INNER JOIN CMACHYOCLI_201507.dbo.[CLIMCLIENTES] C1 
						ON C1.cCodCliente = GARLIN.cCodCliente
					*/
					inner join GENTDepartame DE
						on DE.cCodDepart = CD.cCodDepart
					inner join GENTProvincia PR
						on PR.cCodProvin = CD.cCodProvin and PR.cCodDepart = CD.cCodDepart
					inner join GENTDistrito DI 
						on DI.cCodDistri = CD.cCodDistri and DI.cCodDepart = CD.cCodDepart
							and DI.cCodProvin = CD.cCodProvin
				--WHERE FIA.CESTCARFIA in ('K') ---and FIA.CCODCTACRE = '107002101007704156'
				Where GARLIN.cCodEstGar = 'A'
					-- and left(cast(FIA.dFecSolFia as date),10) >= '2013-01-01'
				Group By A.CodigoCredito, GARLIN.cCodLinCre , GARLIN.CCODGARCLI
				,GARLIN.CCODCLIENTE , GARLIN.CCODTIPGAR, GARLIN.CCODTIPMON
				,GARLIN.nTipCamGar, DE.cCodDepart, PR.cCodProvin, DI.cCodDistri 
				--, GARLIN.CCODTIPMON  
				,TIPGAR.CDESTIPGAR --,M.CDESCORTA
				--Order by FIA.CCODCTACRE
				) as tmp
			
		----------------------------------------------------------------------------------------
			
			/*
			SELECT * FROM #tab077
			Order By CodigoCredito 
			*/
			--04 AGRUPANDO LAS GARANTIAS
				
					-- drop table #tab03
					-- drop table #tab078
					Select * into #tab078 from 
							(select top 1 cCodLinCre,DescripcionTipoGarantia
								,MontoGravamenSoles,DeparGarantia,ProvGarantia
								,DisttGarantia 
							from #tab077 ) as tmp
					-- Select * from #tab078
					Delete from #tab078

					  --UNA SOLA GARANTIA
					  Insert Into #tab078
							Select cCodLinCre,DescripcionTipoGarantia
								,MontoGravamenSoles,DeparGarantia,ProvGarantia
								,DisttGarantia 
							from #tab077 
							where cCodLinCre in (
									Select cCodLinCre --, count(CodigoGarantia) 
									from #tab077 
									Group By cCodLinCre
									Having count(CodigoGarantia) = 1
					  					  )
					 -- MAS DE 2 GARANTIAS
					 -- drop table #tab033
					 -- drop table #tab079
					 Select * into #tab079 from 
						( select top 1 
							cCodLinCre,DescripcionTipoGarantia
							,MontoGravamenSoles,DeparGarantia,ProvGarantia
								,DisttGarantia 
							from #tab077 ) as tmp
					 -- Select * from #tab079
					 Delete from #tab079
					 -- drop table #tab033
					 -- drop table #tab079
					  Insert Into #tab079							
					  Select cCodLinCre,DescripcionTipoGarantia
							,MontoGravamenSoles,DeparGarantia,ProvGarantia
							,DisttGarantia 
					  from #tab077 
					  where cCodLinCre in (
									Select cCodLinCre --, count(CodigoGarantia) 
									from #tab077 
									Group By cCodLinCre
									Having count(CodigoGarantia) > 1
					  					  )			
										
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
							,MontoGravamenSoles=sum(MontoGravamenSoles)
							,DeparGarantia,ProvGarantia
							,DisttGarantia 
							from #tab079
							Where cCodLinCre = @codLinCre
							Group By cCodLinCre,DeparGarantia,ProvGarantia,DisttGarantia 							

					FETCH cG01 INTO @codLinCre
					END
					CLOSE cG01
					DEALLOCATE cG01

	-------------------------------------------------------------------														

			--05 CRUCE
			-- Select * from #tab078
			-- Drop table #tab08
			
			Select * into #curEquifaxEmpresarial08 from (
				Select A.*
					--,B.CodigoGarantia,B.TipoGarantia, B.Moneda
					,B.DescripcionTipoGarantia,B.MontoGravamenSoles
					,B.DeparGarantia, B.ProvGarantia, B.DisttGarantia
				From #curEquifaxEmpresarial07 A		
					inner JOIN GENMCRECLI GEN (NOLOCK) 
						ON GEN.CCODCTACRE = A.CodigoCredito
					inner join #tab078 B
						on B.cCodLinCre = GEN.cCodLinCre						
					) as tmp

	
		/*
				Select * from #tab08
				Order By CodigoCliente
					-- (102,070 row(s) affected)
					-- (108,146 row(s) affected)  -- dic 2015
		*/

		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial08_CodigoCliente_IXN ON #curEquifaxEmpresarial08(CodigoCliente)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial08_CCODSBS_IXN ON #curEquifaxEmpresarial08(CCODSBS)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial08_CodigoCredito_IXN ON #curEquifaxEmpresarial08(CodigoCredito)		
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial08_cCodSolCre_IXN ON #curEquifaxEmpresarial08(cCodSolCre)
		CREATE NONCLUSTERED INDEX #curEquifaxEmpresarial08_nNumEvaMes_IXN ON #curEquifaxEmpresarial08(nNumEvaMes)	

		/*
		Select * from GENMCRECLI GEN (NOLOCK) 
		Where cCodCliente = '107010000130' 
		 -- CodigoCredito 107019101002408215
		
		Select * from  KPYMCRECONVEN 
		Where cCodCtaCre = '107019101002408215'


		Select * from GENMCRECLI GEN (NOLOCK) 
		Where cCodCliente = '107010000130' 
		 -- CodigoCredito 107019101002408215
		
		Select A.cCodCtaCre, DFECDESCRE = LEFT(CAST(A.DFECDESCRE AS DATE),10)
				,GEN.*		
		from  KPYMCRECONVEN A (NOLOCK)
			inner join GENMCRECLI GEN (NOLOCK)
				on GEN.cCodCtaCre = A.cCodCtaCre
		Where GEN.cCodCliente = '107010000130' 
		--cCodCtaCre = '107019101002408215'
		*/

		----------------------------------------------------------------------------------------
		
		/*

		Select top 1
			A.cCodCtaCre, DFECDESCRE = LEFT(CAST(A.DFECDESCRE AS DATE),10)				
		From  KPYMCRECONVEN A (NOLOCK)
			inner join GENMCRECLI GEN (NOLOCK)
				on GEN.cCodCtaCre = A.cCodCtaCre
		Where GEN.cCodCliente = '107010000130' 
				and DFECDESCRE 
						in (Select min(LEFT(CAST(A.DFECDESCRE AS DATE),10))
							From  KPYMCRECONVEN A (NOLOCK)
								inner join GENMCRECLI GEN (NOLOCK)
									on GEN.cCodCtaCre = A.cCodCtaCre
							Where GEN.cCodCliente = '107010000130')
		*/
									
		-- DROP TABLE #tab081
		Select * into #tab081 from (
				Select top 1 					
					A.cCodCtaCre,GEN.cCodCliente,DFECDESCRE = LEFT(CAST(A.DFECDESCRE AS DATE),10)				
				From  KPYMCRECONVEN A (NOLOCK)
					inner join GENMCRECLI GEN (NOLOCK)
						on GEN.cCodCtaCre = A.cCodCtaCre
				Where GEN.cCodCliente = '107010000130'
				) as tmp

		/*
			Select * from #tab081
			oRDER bY cCodCliente

			DROP TABLE #tab081
		*/


		Delete from #tab081

		/*
			Select * from #tab08
			Order By CodigoCliente
		*/

		----------------------------cursor -----------------------
		Declare @codcliente char(12) 
				
		Declare cF01 CURSOR FOR
			
			Select DISTINCT CodigoCliente from #curEquifaxEmpresarial08 (NOLOCK)

		OPEN cF01
		FETCH cF01 into @codcliente
		WHILE (@@FETCH_STATUS=0)
		BEGIN				
				
			INSERT INTO #tab081
			Select top 1
				A.cCodCtaCre, GEN.cCodCliente,DFECDESCRE = LEFT(CAST(A.DFECDESCRE AS DATE),10)				
			From  KPYMCRECONVEN A (NOLOCK)
				INNER JOIN GENMCRECLI GEN (NOLOCK)
					on GEN.cCodCtaCre = A.cCodCtaCre
				
			Where GEN.cCodCliente = @codcliente -- '107010000670' 
					AND A.cEstCreCon IN ('G','F','I','H')
					and A.DFECDESCRE 
							in (Select TOP 1 min(A.DFECDESCRE)
								From  KPYMCRECONVEN A (NOLOCK)
									INNER JOIN GENMCRECLI GEN (NOLOCK)
										on GEN.cCodCtaCre = A.cCodCtaCre
								Where A.cEstCreCon IN ('G','F','I','H')
									AND GEN.cCodCliente = @codcliente)	 -- 	'107010000670'					
				
		FETCH cF01 INTO @codcliente
		END
		CLOSE cF01
		DEALLOCATE cF01

	----------------------------------------------------------------------------------------			
		
		CREATE NONCLUSTERED INDEX #tab081_cCodCtaCre_IXN ON #tab081(cCodCtaCre)
		CREATE NONCLUSTERED INDEX #tab081_cCodCliente_IXN ON #tab081(cCodCliente)
		
		/*			
			Select * from #tab081
			oRDER bY cCodCliente
					Select cCodCliente, count(cCodCliente) From #tab081
					Group bY cCodCliente
					Having count(cCodCliente) > 1

			Select * from #tab08
			Order By CodigoCliente
			-- (102,070 row(s) affected)
		*/
		
		Select * into #tab09 from (
				Select A.* , B.*, AniosTrabCaja = datediff(year,DFECDESCRE,GETDATE())
				From #curEquifaxEmpresarial08 A
					inner join #tab081 B
						on A.CodigoCliente = B.cCodCliente
				--Order By A.CodigoCliente
				) as tmp
		
		
		CREATE NONCLUSTERED INDEX #tab09_CodigoCliente_IXN ON #tab09(CodigoCliente)
		CREATE NONCLUSTERED INDEX #tab09_CCODSBS_IXN ON #tab09(CCODSBS)
		CREATE NONCLUSTERED INDEX #tab09_CodigoCredito_IXN ON #tab09(CodigoCredito)		
		CREATE NONCLUSTERED INDEX #tab09_cCodSolCre_IXN ON #tab09(cCodSolCre)
		CREATE NONCLUSTERED INDEX #tab09_nNumEvaMes_IXN ON #tab09(nNumEvaMes)	

		/*
			Select * from #tab09
				-- (102,070 row(s) affected)
				-- (121,578 row(s) affected) -- julio 2016
		*/

		-- drop table #tab10
		Select * into #tab10 from (
				Select 
					CCODSBS,CCODEMP,CTIPCRE,CCTACON,NCONDIA,NSALDOS,CCALEMP
				From [HYO00402].CRICMACHYO_DIARIO.dbo.URIRCCSAL B
				Where  left(CCTACON,4) = '7215'
					and CCALEMP = '8'
						and CCODSBS in (Select CCODSBS from #tab09)
				--Order By CCODSBS   
				) as tmp

		
		CREATE NONCLUSTERED INDEX #tab10_CCODSBS_IXN ON #tab10(CCODSBS)	
		
		/*
			Select * from #tab10
			where CCODSBS = '0016495654'
			--NroDoc		CCODSBS
			--20026775  	0016495654
		*/

		-- drop table #tab101
		Select * into #tab101 from (
				Select CCODSBS,NroTarje = count(distinct ccodemp) from #tab10
				Group By CCODSBS
				) as tmp

		CREATE NONCLUSTERED INDEX #tab101_CCODSBS_IXN ON #tab101(CCODSBS)	

		/*
			Select * from #tab101
			Order By NroTarje desc
		*/

				
SELECT	CodigoCliente,NombreCliente,TipoPersona,TipoDocumento,DescripTipDoc,NroDoc,NumEntRCC,CalificacionRCC,
		Porcen0,Porcen1,Porcen2,Porcen3,Porcen4,CodGenero,DescGenero,AniosExistencia,CodProfesion,DesProfesion,
		CodEstCivil,DescripEstCivil,CargaFamiliar,CodDepartDomi,DepartDomi,CodProvinDomi,ProvinDomi,CodDistriDomi,
		DistriDomi,CodZona,ZonaNDomi,CIUU,DescActividad,CodSecEcomomico,DescSecEcomomico,CodigoCredito,Moneda,
		cCodTipCre,TipoCredito,SubTipoCredito,ProductoCrediticio,SubProductoCrediticio,TipoTasa,DetalleTipoTasa,
		PlazoInicial,CuotasAprobadas,DiasGracia,FormaPago,CodigoRecurso,CodigoPlazo,CreditoNormalRefinanciado,
		CódigoRefinanciamiento,CodigoReprogramacion,EstadoCredito,cEstCreCon,EstadoContable,DestinoCred,
		DestinoCredito,	Oficina,nNumEvaMes,	Ventas,	OtrIngresos,ObligNegocio,GastosFamiliares,UtilOpe,AntigActi,
		Liquidez,Solvencia,RotacionCapital,RentActivo,RotInv,ApalFinan,ROA,ROE,MoraPromedio,MoraMax,
		DescripcionTipoGarantia,AniosTrabCaja,NroTarje = isnull(B.NroTarje,0)
INTO #tab11
FROM #tab09 A
	LEFT JOIN #tab101 B
		ON B.cCodSBS = A.cCodSBS
ORDER BY CodigoCliente


SELECT 
		NombreCliente,	TipoPersona,	TipoDocumento,	DescripTipDoc,	NroDoc,	NumEntRCC,	DescGenero,	AniosExistencia,	DesProfesion,
		DescripEstCivil,	CargaFamiliar,	DepartDomi,	ProvinDomi,	DistriDomi,	ZonaNDomi,	CIUU,	DescActividad,	DescSecEcomomico,
		CodigoCredito,	Moneda,	TipoCredito,	SubTipoCredito,	ProductoCrediticio,	SubProductoCrediticio,	PlazoInicial,	
		CodigoRecurso,	CodigoPlazo,	CreditoNormalRefinanciado,	EstadoCredito,	cEstCreCon,	EstadoContable,	DestinoCredito,
		Oficina,	MoraMax,	DescripcionTipoGarantia, AniosTrabCaja,	NroTarje
FROM #tab11

	-- (102,070 row(s) affected)
	-- (108,146 row(s) affected)  -- DIC 2015

	----------------------------------------------------------------------------------------

		/*

		DROP TABLE #tab01
		DROP TABLE #tab02
		DROP TABLE #tab03
		DROP TABLE #tab04
		DROP TABLE #tab05
		DROP TABLE #tab06
		DROP TABLE #tab061
		Drop table #tab062
		DROP TABLE #tab07
		DROP TABLE #tab077
		drop table #tab078
		drop table #tab079
		DROP TABLE #tab08
		DROP TABLE #tab081
		DROP TABLE #tab09
		drop table #tab10
		drop table #tab101
		dROP TABLE #Ratios
		dROP TABLE #Ratios01
		dROP TABLE #Ratios03
		DROP TABLE #EvaSolMes01
		DROP TABLE #EvaSol
		dROP TABLE #DEvaSolici

		*/

		
					
	/*
		SELECT * --@X_SALVIG_5 = SUM(NSALDOS)
		FROM [HYO00402].CRICMACHYO_DIARIO.dbo.URIRCCMAE A 
				--CRICMACHYO.DBO.URIRCCMAE_5 A
            INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.URIRCCSAL B
			--CRICMACHYO.DBO.URIRCCSAL_5 B
                  ON A.CCODSBS = B.CCODSBS
		WHERE A.CNUDOCI = '43111949' -- @X_NUMDOCIDE
          AND  LEFT(B.CCTACON,2)+'0'+SUBSTRING(B.CCTACON,4,1)
               IN('1401', '1403', '1404', '1405', '1406', '7101', '7102', '1703', '1704')                                             
		  AND SUBSTRING(B.CCTACON,5,2)!='04'    	
		  AND A.CTIDOCI = '1'         
	*/
	-----------------------------------------------------------------------------
	
	/*

	Select * 
		From [HYO00402].CRICMACHYO_DIARIO.dbo.URIRCCSAL B
		Where  -- CCODSBS = '0076639469' and
				left(CCTACON,4) = '7215'
				and CCALEMP = '8'
		Order By CCODSBS   
		             	       
	*/