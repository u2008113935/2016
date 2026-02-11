
		
/*
	Select * from GENTTipDocIde

*/

-- DROP TABLE #tab01


SELECT 		
					CodigoCliente = C.cCodCliente 		
					,NombreCliente = C.cNomCliente 	
					,TipoPersona = T.CdesCorta	
					,TipoDocumento = Td.cCodTipDocId
					,DescripTipDoc =  TD.cDesCorta												
					,NroDoc = ISNULL(C.cNroDocIde,C.cNroDocTri)	
					,C.CCODSBS

					,Direccion = DC.cDirCliente , ReferenDirecc = ISNULL(DC.cDirCliRef,'')
					,CodZona = Z.cCodZona, ZonaNDomi = Z.cNomZona
					,CodDepartDomi = ISNULL(DC.cCodDepart,'0'), DepartDomi = ISNULL(DEP1.cNomDepart,'NO INDICADO')
					,CodProvinDomi = ISNULL(DC.cCodProvin,'0'), ProvinDomi = ISNULL(PRO1.cNomProvin,'NO INDICADO')
					,CodDistriDomi = ISNULL(DC.cCodDistri,'0'), DistriDomi = ISNULL(DIS1.cNomDistri,'NO INDICADO')
					
					 --,C.cDatAdicio
					,Email = ISNULL(C.cCorEleCli,'NO REGISTRA')
					,NumRPM = C.cNroRpmPer
					,TelefonoCliente = C.cNroTelPer
					,CodZonaCRedito = C.nCodZonCre			
					,DescripZonaCredito = TZ.cDesZonCre

					,CodigoFuenteIngreso = CRE.cCodFueIng
					,MontoNivelIngreso = C.nMonNivIng
					,FechaInicioEnCajaHyo = left(cast(C.dFecIniCmac as date),10)
					,ClasifCartera = CRE.cCodClaCar	
					,ClasifCarteraRiesgos = CRE.cCodClaUri
					,NumEntRCC = ISNULL(B.NCANENT,'0'), CalifRCC = isnull(B.CCLAFIN,'0')
					,CalifRCCDet =
						Case  B.CCLAFIN
						When '0' then 'NORMAL'
						When '1' then 'CPP'
						When '2' then 'DEFICIENTE'
						When '3' then 'DUDOSO'
						When '4' then 'PERDIDA'
						ELSE '0' END
					,Porcen0 = isnull(B.NPORCAL0,'0.00') ,Porcen1 = isnull(B.NPORCAL1,'0.00')
					,Porcen2 = isnull(B.NPORCAL2,'0.00') ,Porcen3 = isnull(B.NPORCAL3,'0.00')
					,Porcen4 = isnull(B.NPORCAL4,'0.00')
					
					,CodigoCredito = CRE.cCodCtaCre
					,LineaCredito = G.cCodLinCre
					,CRE.cCodTipCre
					,STC.cDesTipCre AS 'TipoCredito'			
					,STC.cDesSubTip AS 'SubTipoCredito'	
					,CRE.cCodProduc		 
					,STC.cDesProCre AS 'ProductoCrediticio' 			 
					,CRE.cCodSubPro
					,STC.cDesSubcRE AS 'SubProductoCrediticio' 	
					,CRE.cCodTipMon
					,Moneda = 
						Case CRE.cCodTipMon
						when '1' then 'SOLES'
						when '2' then 'DOLARES'
						end			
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
					,TasaInteresCredito = CRE.nTasIntCom
					,NroDiasAtrasoCuota = CRE.nDiaAtrCre
						/*
					,NroDiasAtrasoAnterior = CRE.nDiaAtrAnt
					,NroDiasAtrasoAcumulado = CRE.nDiaAtrAcu
					,NroDiasAtrasoMaximo = CRE.nDiaAtrMax
						*/
					,FechaUltimoPago = isnull(left(cast(CRE.dFecUltPag as date),10),'')

					,CodigoAsesor = CRE.cCodUsuAna
					,NombreAsesor = SP.cNomPerson	
					,CodigoConvenio = CRE.cCodConven
					,DescripConven = CO.cDesConven 		
					,isnull(GGC.cDesGruCon,'NoRegistra') AS 'SECTOR'					
					,CondicionConvenio = CRE.lConConven																										
					,CreditoConGarantias = CRE.cSolGarCre
					,MontoTasacionGarantia = CRE.nMonTasGar
					,CondicionCreditoNormal = CRE.cCondicNor
					,TasaCostoEfectivoAnual = CRE.nCosEfeAct			
					,PlazoInicial = CRE.nNumDiaApr
					,CuotasAprobadas = CRE.nNumCuoApr
					,DiasGracia = CRE.nNumDiaGra
					,FormaPago= ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
					,CodigoRecurso = CRE.cCodRecurs	
					,CodigoPlazo = CRE.cCodPlazo	
					,CreditoNormalRefinanciado = CRE.cCreNorRef	
					,CódigoRefinanciamiento = CRE.cCodRefina	
					,CodigoReprogramacion = CRE.cCodReprog	
					
					,CodOficina = CRE.cCodOficin
					,Oficina = O.cDesOficin										 				
INTO curEquifaxConsumo01
-- SELECT TOP 10 *								
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GENMCRECLI] G 
		ON G.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = G.cCodCliente
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTTipDocIde TD
		ON TD.cCodTipDocId = C.cCodTipDocId
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin AND O.lConEstado = '1'	
					--condicion credito 
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYTConCredit] D
		ON D.cCondicCon = G.cCondicCon		
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTClaPersona T
		ON T.cCodClaPer = C.cCodClaPer	
	INNER JOIN [HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae B				
		ON B.cCodSbs = C.CCODSBS
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.CLIMPERNAT P				
		ON P.cCodCliente = C.CCODCLIENTE 
	LEFT JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.CLIMPERJur J
		ON J.cCodCliente = C.CCODCLIENTE 
	INNER JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMDirecc] DC							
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
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna						
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYMConvenios CO 
		ON CO.cCodConven = CRE.cCodConven 		
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.gentgruconv GGC
		ON GGC.cCodGruCon =  CO.cSectorCon						
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KpyTZonCreCli TZ
		ON TZ.nCodZonCre = C.nCodZonCRE
		AND TZ.lconEstado = '1' 
					/*
					inner join [HYO00402].CMACHYOCLI_MANIANA.dbo.CLIDFueIngreso I
						on I.cCodCliente = C.cCodCliente
							and I.cCodFueIng = CRE.cCodFueIng
					*/
WHERE CRE.cEstCreCon IN ('F','H')	
	AND CRE.cCodTipCre = '03'
--ORDER BY C.cCodCliente	
		
/*

	SELECT * FROM curEquifaxConsumo01

*/

CREATE NONCLUSTERED INDEX curEquifaxConsumo01_CodigoCliente_IXN ON curEquifaxConsumo01(CodigoCliente)
CREATE NONCLUSTERED INDEX curEquifaxConsumo01_CodigoCredito_IXN ON curEquifaxConsumo01(CodigoCredito)	
CREATE NONCLUSTERED INDEX curEquifaxConsumo01_LineaCredito_IXN ON curEquifaxConsumo01(LineaCredito)
CREATE NONCLUSTERED INDEX curEquifaxConsumo01_CodigoFuenteIngreso_IXN ON curEquifaxConsumo01(CodigoFuenteIngreso)
				
						
			/*			
				Select * From #tab01	
					-- (115,217 row(s) affected)	 -- JULIO 2015
					-- (118,726 row(s) affected) -- DICIEMBRE 2015
									
				Select * from KpyTZonCreCli		
				Select * from KPYMConvenios
			*/

	-----------------------------------------------------------------------------------------------------
--09 FUENTES DE ingreso
-- drop table ficod

SELECT   
	A.cCodCliente, A.cCodFueIng, A.cCodTipFIn,					
	TipoFuenteIngreso = 
		CASE A.cCodTipFIn
			WHEN 'D' THEN 'DEPENDIENTE'
			WHEN 'I' THEN 'INDEPENDIENTE'
		ELSE 'NO REGISTRA' 
		END	,				
	NombreFuenteIngreso = A.cNomEmp
INTO ficod
FROM [HYO00409\HISTORICO].CMACHYOCLI.dbo.CLIDFUEINGRESO A(NOLOCK)	
	INNER JOIN curEquifaxConsumo01 B
		ON A.cCodCliente = B.CodigoCliente	
		AND B.CodigoFuenteIngreso = A.cCodFueIng
--where B.CodigoCliente = '107010001983'
		

/*
	Select * from #ficod
	Order By cCodCliente

	Select cCodCliente,count(cCodCliente) from #ficod
	Group By cCodCliente
	Having count(cCodCliente) > 1
*/

CREATE NONCLUSTERED INDEX ficod_cCodCliente_IXN ON ficod(cCodCliente)	

-- drop table #fi

SELECT TOP 1 cCodCliente,cCodFueIng,cCodTipFIn,TipoFuenteIngreso
INTO fi
FROM ficod

Delete from fi

-----------------------------------------------------------------------
Declare @codclient char(12)			  		
			
Declare cFI CURSOR FOR	

Select distinct cCodCliente from ficod (NOLOCK) 								

OPEN cFI
FETCH cFI into @codclient
WHILE (@@FETCH_STATUS=0)
BEGIN	

	Insert Into fi								
	Select top 1 cCodCliente,cCodFueIng,cCodTipFIn,TipoFuenteIngreso
	From ficod
	where cCodCliente = @codclient											
				
FETCH cFI INTO @codclient
END
CLOSE cFI
DEALLOCATE cFI	

--------------------------------------------------------------------------------------	
CREATE NONCLUSTERED INDEX fi_cCodCliente_IXN ON fi(cCodCliente)	
-------------------------------------------------------------------------------------

/*
				Select * from #fi

				Select cCodCliente,count(cCodCliente) from #fi
				Group By cCodCliente
				Having count(cCodCliente) > 1
*/

-- drop table curEquifaxConsumo02

Select A.* , B.*
INTO curEquifaxConsumo02
From curEquifaxConsumo01 A
	inner join fi B
		on A.CodigoCliente = B.cCodCliente
		

		--(114,617 row(s) affected)

CREATE NONCLUSTERED INDEX curEquifaxConsumo02_CodigoCliente_IXN ON curEquifaxConsumo02(CodigoCliente)
CREATE NONCLUSTERED INDEX curEquifaxConsumo02_CodigoCredito_IXN ON curEquifaxConsumo02(CodigoCredito)	
CREATE NONCLUSTERED INDEX curEquifaxConsumo02_LineaCredito_IXN ON curEquifaxConsumo02(LineaCredito)
			
/*
	
	Select * from curEquifaxConsumo02

	Select nMonTasGar,* from KPYDGARLINCRE
	Where cCodLinCre = '0020075279'

*/

	-----------------------------------------------------------------------------------------------------
		
	--09 AGREGANDO GARANTIAS
		
			-- Drop table #tab077
			Select * into tab077 from (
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
				
				From curEquifaxConsumo02 A										
					inner join [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYDGARLINCRE GARLIN (NOLOCK) 
						on GARLIN.cCodLinCre = A.LineaCredito
					inner JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENDGARANTIA TIPGAR (NOLOCK)
						ON TIPGAR.CCODgarant = GARLIN.CCODTIPGAR and TIPGAR.lconestado = 1				
					INNER join [HYO00409\HISTORICO].CMACHYOCLI.dbo.CLIMGarCliente CG
						on CG.cCodCliente = GARLIN.cCodCliente 
							and CG.cCodTipGar = GARLIN.cCodTipGar
							and CG.cCodGarCli = GARLIN.cCodGarCli
					INNER join [HYO00409\HISTORICO].CMACHYOCLI.dbo.CLIDDirGarant CD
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
					Select * into tab078 from 
							(select top 1 cCodLinCre,DescripcionTipoGarantia
								,MontoTasacionGarantiaSoles
							from tab077 ) as tmp
					-- Select * from #tab078
					Delete from tab078

					  --UNA SOLA GARANTIA
					  Insert Into tab078
							Select cCodLinCre,DescripcionTipoGarantia
								,MontoTasacionGarantiaSoles
							from tab077 
							where cCodLinCre in (
									Select cCodLinCre --, count(CodigoGarantia) 
									from tab077 
									Group By cCodLinCre
									Having count(CodigoGarantia) = 1 )
					  					  
					 -- MAS DE 2 GARANTIAS					 
					 -- drop table #tab079
					 Select * into tab079 from 
						( select top 1 
							cCodLinCre,DescripcionTipoGarantia
							,MontoTasacionGarantiaSoles
							from tab077 ) as tmp
					 -- Select * from #tab079
					 Delete from tab079
					
					 -- drop table #tab079
					  Insert Into tab079							
					  Select cCodLinCre,DescripcionTipoGarantia
							,MontoTasacionGarantiaSoles
					  from tab077 
					  where cCodLinCre in (
									Select cCodLinCre --, count(CodigoGarantia) 
									from tab077 
									Group By cCodLinCre
									Having count(CodigoGarantia) > 1 )
					  					  				
									
	----------------------------cursor -----------------------
					Declare @codLinCre char(18) 
				
					Declare cG01 CURSOR FOR
						select distinct cCodLinCre from tab079 (NOLOCK)
					OPEN cG01
					FETCH cG01 into @codLinCre
					WHILE (@@FETCH_STATUS=0)
					BEGIN				
						Insert into tab078
							Select top 1					
							cCodLinCre,DescripcionTipoGarantia='GarantiasMixtas'
							,MontoTasacionGarantiaSoles=sum(MontoTasacionGarantiaSoles)							
							from tab079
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
			Select * into curEquifaxConsumo03 from (
				Select A.*					
					,B.DescripcionTipoGarantia,B.MontoTasacionGarantiaSoles		
				from curEquifaxConsumo02 A				
					INNER join tab078 B
						on B.cCodLinCre = A.LineaCredito
						) as tmp	

		/*
				Select * from #tab03
					-- (114,590 row(s) affected)
		*/
		-------------------------------------------------------------------
		
		--03 CRUCE CON el PLAN PAGOS
			-- Drop table #tab03
		Select * into tab061 from (	
			SELECT A.CodigoCredito 
				  ,PcCodCtaCre=B.cCodCtaCre,B.cCodPlaPag,B.cNumCuoPla,B.dFecVenPag
				  ,B.dFecPagCuo,B.NDIAVENCUO, B.cCodEstCuo 				  									 						 							
			FROM curEquifaxConsumo03 A
				INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[KPYDPLANPAGCRE] B
					ON B.cCodCtaCre = A.CodigoCredito
			GROUP BY B.cCodCtaCre,B.cCodPlaPag,B.cNumCuoPla,B.dFecVenPag,B.dFecPagCuo
					,B.NDIAVENCUO, B.cCodEstCuo 
					,A.CodigoCredito 
				--HAVING B.cCodPlaPag  = MAX (B.cCodPlaPag)
				--ORDER BY CCODCLIENTE 	
			) AS tmp

			-- Select * from #tab061

			--*****************************INDEXANDO*******************************
			
			CREATE NONCLUSTERED INDEX tab061_CodigoCredito_IXN ON tab061(CodigoCredito)
			CREATE NONCLUSTERED INDEX tab061_PcCodCtaCre_IXN ON tab061(PcCodCtaCre)
			CREATE NONCLUSTERED INDEX tab061_cCodPlaPag_IXN ON tab061(cCodPlaPag)
			CREATE NONCLUSTERED INDEX tab061_cNumCuoPla_IXN ON tab061(cNumCuoPla)									
			CREATE NONCLUSTERED INDEX tab061_NDIAVENCUO_IXN ON tab061(NDIAVENCUO)	

			--------------------***************************************************								

			--04 AGREGANDO CAMPOS PARA MORA PROMEDIO Y MAXIMA
				ALTER TABLE tab061
				ADD MoraPromedio decimal (10, 5), MoraMax decimal (10,5)
					--,SumaDiasMora NUMERIC (10, 2)				
				
				/*

					SELECT * FROM #tab061	
					where CodigoCredito = '107004101005845063'

				*/
			------------ACTUALIZANDO LOS NEGATIVOS A 0-----
				UPDATE tab061
				SET NDIAVENCUO = 0
				WHERE NDIAVENCUO < 0			
						
			--Select * from #tab03

	--05 INSERTANDO MORA PROMEDIO Y MORA MAXIMO.

			------------------CURSOR MORA PROMEDIO Y MORA MAXIMA --------------------------------
				Declare @ccodcliente1 char(12), @codcred char(18)
					,@MoraPromedio1 decimal (10, 5), @MoraMax1 decimal (10, 5)		
				
					Declare cCredCanc CURSOR FOR	
						Select distinct CodigoCredito from tab061 (NOLOCK) 										

					OPEN cCredCanc
						FETCH cCredCanc into @codcred
						WHILE (@@FETCH_STATUS=0)
						BEGIN							
					
							set @MoraPromedio1 =
								(Select 
								 ceiling(avg (P.NDIAVENCUO))
								from [tab061] P
								where P.CodigoCredito = @codcred									
									AND P.cCodPlaPag in  
										(select max(cCodPlaPag) from [tab061] (NOLOCK)
											where CodigoCredito = @codcred))									
			
							set @MoraMax1 =
								(Select 				 
								 max (
								 (CASE WHEN P.NDIAVENCUO > 0 				 				 
								 THEN P.NDIAVENCUO
								 ELSE 0 END)) 
								from [tab061] P
								where P.CodigoCredito = @codcred									
									AND cCodPlaPag in  
										(select max(cCodPlaPag) from [tab061] (NOLOCK)
											where CodigoCredito = @codcred))								
																																																				
							UPDATE tab061
							SET MoraPromedio = @MoraPromedio1
							WHERE CodigoCredito = @codcred 										

							UPDATE tab061
							SET MoraMax = @MoraMax1
							WHERE CodigoCredito = @codcred 																							

						FETCH cCredCanc INTO @codcred
						END
						CLOSE cCredCanc
						DEALLOCATE cCredCanc

			-----------------------------------------------------------------------------

			--06 DISTINCT POR CADA CLIENTE
						
				-- Drop table tab062
				Select * into tab062 from 
					(SELECT top 1  		
						CodigoCredito, MoraPromedio, MoraMax
					 FROM tab061
					 ) as tmp
				
				Delete from tab062

				-- Select * from #tab061
				-- Select * from #tab062
				-- Drop table #tab062
				
	--07 INSERTANDO UN SOLO CREDITO
				------------------------CURSOR SOLO UN CREDITO -----------------------------------
	Declare @codcred01 char(18)			  		
			
		Declare cFI CURSOR FOR	
			
			Select distinct CodigoCredito from tab061 (NOLOCK) 					

			OPEN cFI
			FETCH cFI into @codcred01
			WHILE (@@FETCH_STATUS=0)
			BEGIN	

			Insert Into tab062
				
				Select top 1
					CodigoCredito, MoraPromedio, MoraMax
				from tab061
				where CodigoCredito = @codcred01																		
				
			FETCH cFI INTO @codcred01
			END
			CLOSE cFI
			DEALLOCATE cFI

		-----------------------------------------------------------------------------
		
				-- Select * from #tab062 order by CodigoCredito
				-- (102,105 row(s) affected)

		--*****************************INDEXANDO*************************************
		
		CREATE NONCLUSTERED INDEX tab062_CCODCLIENTE_IXN ON tab062(CodigoCredito)

		--------------------*********************************************************			
	
		/*
				Select * from #tab062		
		*/

		Select * into curEquifaxConsumo04 from (
				Select A.*, B.MoraPromedio, B.MoraMax 
				from curEquifaxConsumo03 A				
					Inner join tab062 B
					 on A.CodigoCredito = B.CodigoCredito
					 ) as tmp

		/*
			 Select * from #tab04
				-- (114,590 row(s) affected)
		*/

		CREATE NONCLUSTERED INDEX curEquifaxConsumo04_CodigoCliente_IXN ON curEquifaxConsumo04(CodigoCliente)
		CREATE NONCLUSTERED INDEX curEquifaxConsumo04_CodigoCredito_IXN ON curEquifaxConsumo04(CodigoCredito)	

		--/*
			Select  
				CodigoCliente, NombreCliente, TipoPersona, TipoDocumento, DescripTipDoc, NroDoc, Direccion
				--,ReferenDirecc
				,CodZona,ZonaNDomi,CodDepartDomi,DepartDomi,CodProvinDomi,ProvinDomi,CodDistriDomi
				,DistriDomi,Email,NumRPM,TelefonoCliente,CodZonaCRedito,DescripZonaCredito,MontoNivelIngreso
				,FechaInicioEnCajaHyo,ClasifCartera,ClasifCarteraRiesgos,NumEntRCC,CalifRCC,CalifRCCDet,Porcen0
				,Porcen1,Porcen2,Porcen3,Porcen4,CodigoCredito,LineaCredito,cCodTipCre,TipoCredito,SubTipoCredito
				,cCodProduc,ProductoCrediticio,cCodSubPro,SubProductoCrediticio,cCodTipMon,Moneda,TipoTasa
				,DetalleTipoTasa,TasaInteresCredito,NroDiasAtrasoCuota, MoraPromedio,MoraMax
				,FechaUltimoPago,CodigoAsesor,NombreAsesor,CodigoConvenio,DescripConven
				,SECTOR,CondicionConvenio,CodigoFuenteIngreso,cCodTipFIn, TipoFuenteIngreso
				,CreditoConGarantias, DescripcionTipoGarantia,	MontoTasacionGarantiaSoles				
				,CondicionCreditoNormal,TasaCostoEfectivoAnual,PlazoInicial,CuotasAprobadas,DiasGracia,FormaPago
				,CodigoRecurso,CodigoPlazo,CreditoNormalRefinanciado,CódigoRefinanciamiento,CodigoReprogramacion
				,CodOficina,Oficina
			from curEquifaxConsumo04
			Order By CodigoCliente				
				-- (114,590 row(s) affected)	
				-- (118,552 row(s) affected) --	DICIEMBRE 2015


SELECT  NombreCliente, TipoPersona, DescripTipDoc, NroDoc, Direccion, ZonaNDomi, CodDepartDomi, DepartDomi, CodProvinDomi, ProvinDomi,
		CodDistriDomi,	DistriDomi,	Email, NumRPM, TelefonoCliente,	MontoNivelIngreso, ClasifCartera, NumEntRCC, CalifRCC, 
		CalifRCCDet, cCodTipCre, TipoCredito, SubTipoCredito, ProductoCrediticio, SubProductoCrediticio, Moneda, TasaInteresCredito,
		NroDiasAtrasoCuota, MoraMax , CodigoFuenteIngreso, TipoFuenteIngreso, CondicionCreditoNormal ,Oficina
INTO curEquifaxConsumo05
FROM curEquifaxConsumo04
ORDER BY CodigoCliente	

/*
SELECT * FROM curEquifaxConsumo05

SELECT  NroDoc, Cantidad =  COUNT(NroDoc)
FROM curEquifaxConsumo05
GROUP BY NroDoc
HAVING COUNT(NroDoc) > 1
ORDER BY COUNT(NroDoc) DESC



SELECT *	
FROM curEquifaxConsumo05
WHERE NroDoc = '04014775' 	


NroDoc
04014775            
19810748            
40227293            


SELECT *
FROM curEquifaxConsumo04
WHERE NroDoc = '04014775' 

SELECT * FROM curEquifaxConsumo01
*/


		/*

			Drop Table curEquifaxConsumo01
			Drop Table curEquifaxConsumo02
			Drop Table curEquifaxConsumo03
			Drop Table curEquifaxConsumo04
			DROP TABLE curEquifaxConsumo05
			Drop Table tab062
			Drop Table tab061
			Drop Table tab078
			Drop Table tab077
			Drop Table tab079
			Drop Table fi								
			Drop Table ficod

		*/