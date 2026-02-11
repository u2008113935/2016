
--01			
	
	--  Drop table #tab01
	 Select * into #tab01 from (
		SELECT -- top 9000
		B.CCODCLIENTE
		,DFECDESCRE=LEFT(CAST(A.DFECDESCRE AS DATE),10)
		,A.CCODCTACRE		
		--/*
		,A.CCODTIPCRE, A.CCODPRODUC, A.CCODSUBPRO 
		,BB.cDesTipCre ,BB.cDesProCre, BB.cDesSubCre
		,A.cCodOficin, CC.cDescriEst, A.cEstCreCon
		,cDesConCre = Case A.cEstCreCon
						when 'G' then 'CANCELADO' 
						ELSE D.cDesConCre
						END 		
		,A.nNumCuoApr,A.nDiaAtrCre
		--*/						
		FROM KPYMCRECONVEN A	
			INNER JOIN GENMCRECLI B
				ON A.CCODCTACRE = B.CCODCTACRE
			--INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.CLIMPERNAT C 
			INNER JOIN CMACHYOCLI_201509.dbo.CLIMPERNAT C 
				ON B.CCODCLIENTE = C.CCODCLIENTE 
			INNER JOIN [KPYTSUBTIPCRE] BB
				ON A.cCodTipCre = BB.cCodTipCre AND A.cCodProduc = BB.cCodProduc 
					AND A.cCodSubPro = BB.cCodSubPro and BB.lEstado = '1'	
			INNER JOIN [KPYTEstCreCon] CC 
				ON CC.cEstCreCon = A.cEstCreCon
			INNER JOIN [KPYTConCredit] D
				ON D.cCondicCon = B.cCondicCon

		 WHERE ( (A.CCODTIPCRE = '02' AND BB.cDesSubCre = 'EMPRESARIAL' AND BB.lEstado = '1')
				OR (A.CCODTIPCRE = '03' AND BB.cDesSubCre in ('PERSONALES','CONVENIOS NO ELEGIBLES') 
						AND BB.lEstado = '1')       		
				OR (A.CCODTIPCRE = '13' AND BB.cDesSubCre = 'EMPRESARIAL' AND BB.lEstado = '1'))   			 
			  AND A.CESTCRECON IN ('F','G','H','I')
			  --AND A.cCodJudici = 'N'
			  --AND A.cCodCastig = 'N'
			  --AND A.NNUMDIAAPR BETWEEN 28 AND 32 -- ASEGURANDO QUE LAS CUOTAS NO SEAN MENORES A 30
		--GROUP BY B.CCODCLIENTE 
			--AND A.DFECDESCRE >= '2010-07-01'  
			AND LEFT(CAST(A.DFECDESCRE AS DATE),10) <= '2014-11-30'--'2015-05-31'
			AND  A.nNumCuoApr >= 6		
		) as tmp

		
		--	SELECT * FROM #tab01
			-- (688,240 row(s) affected)
			
			-- Select * from #tab01 where DFECDESCRE= '2014-11-30' order by CCODCLIENTE
	
	--*****************************INDEXANDO****************************************************
	CREATE NONCLUSTERED INDEX #tab01_CCODCLIENTE_IXN ON #tab01(CCODCLIENTE)
	CREATE NONCLUSTERED INDEX #tab01_CCODCTACRE_IXN ON #tab01(CCODCTACRE)
	CREATE NONCLUSTERED INDEX #tab01_DFECDESCRE_IXN ON #tab01(DFECDESCRE)		
	--------------------*************************************************************************

	--02
	--2da tabla, clientes que tienen mas de un credito

		Select * into #tab02 from (		
				 Select CCODCLIENTE
				 from #tab01
				 group by CCODCLIENTE
				 having COUNT(CCODCTACRE) > 1
				 --order by CCODCLIENTE
				 ) as tmp
	
		--Se tiene clientes con varios creditos.
	--Delete from #tab02
		--Select * from #tab02 order by cCodCliente 
						-- (163,956 row(s) affected)
	-- Drop table #tab02
		
	--*****************************INDEXANDO***********************************
	CREATE NONCLUSTERED INDEX #tab02_CCODCLIENTE_IXN ON #tab02(CCODCLIENTE)
	--CREATE NONCLUSTERED INDEX #tab02_CCODCTACRE_IXN ON #tab02(CCODCTACRE)
	--CREATE NONCLUSTERED INDEX #tab02_DFECDESCRE_IXN ON #tab02(DFECDESCRE)		
	--------------------*******************************************************
		
		--SELECCIONANDO LOS QUE TIENEN solo UN CREDITO
			/*
			Select CCODCLIENTE, CantCred=COUNT(CCODCTACRE) 
			from #tab01
			group by CCODCLIENTE
			having COUNT(CCODCTACRE) = 1
			order by CCODCLIENTE
			*/	
				--clientes con un solo credito: (161,017 row(s) affected)
		
		--SELECCIONANDO LOS QUE TIENEN mas de UN CREDITO
			/*
			Select CCODCLIENTE, CantCred=COUNT(CCODCTACRE) 
			from #tab01
			group by CCODCLIENTE
			having COUNT(CCODCTACRE) >= 18
			order by CCODCLIENTE
			*/
				--clientes con mas de un credito: (163,956 row(s) affected)

		--cantidad de clientes que tienen >= 2 creditos
			--Select CantClientes=count (distinct CCODCLIENTE) from #tab02
				--Total Clientes: 163,956

				/*
				Declare @codcli char(12)
				Set @codcli = '107010000050'
					Select * 										
					from #tab02
					where CCODCLIENTE = @codcli
							and DFECDESCRE in 
							(Select min(DFECDESCRE) from #tab02 
							 where CCODCLIENTE = @codcli )	
				*/			
			
	--03 DETERMINAR Y FILTRAR A CLIENTES CON >= 2 CREDITOS, 
	--ANTES DE LA FUC: 2014-11-30

	--SELECT * from #tab02	
		
		--CLIENTES CON CREDITOS MAYORES AL FUC 
		Select * into #tab03 from (		
			SELECT B.CCODCLIENTE,DFECDESCRE=LEFT(CAST(A.DFECDESCRE AS DATE),10),A.CCODCTACRE		 
			FROM KPYMCRECONVEN A (NOLOCK)
			INNER JOIN GENMCRECLI B
					ON A.CCODCTACRE = B.CCODCTACRE
			WHERE B.cCodCliente IN (SELECT CCODCLIENTE from #tab02)
				AND LEFT(CAST(A.DFECDESCRE AS DATE),10) >= '2014-11-30'
			--ORDER BY B.CCODCLIENTE
			) as tmp

		--Select * From #tab03 order by CCODCLIENTE,DFECDESCRE
		-- (53,187 row(s) affected)

		--SE FILTRA CLIENTES EXCLUIDOS DEL #tab03
		--Select DISTINCT CCODCLIENTE From #tab03 ORDER BY CCODCLIENTE
		
		Select * into #tab04 from (	
		SELECT CCODCLIENTE
		From #tab02
		WHERE CCODCLIENTE NOT IN 
					(Select DISTINCT CCODCLIENTE From #tab03)
		--ORDER BY CCODCLIENTE
		) AS tmp
			-- (115,624 row(s) affected)
			

			--ESTOS SERIAN LOS CLIENTES CON DOS O MAS CREDITOS ANTES DEL FUC
			--Select CCODCLIENTE from #tab04 order by CCODCLIENTE 
					-- (119,767 row(s) affected)
				
				/*
				Select CCODCLIENTE,count(CCODCLIENTE)
				from #tab04
				group by CCODCLIENTE
				having count(CCODCLIENTE) > 1	
				*/

	--04 DETERMINANDO ULTIMO MOVIMIENTO

		--se obtiene el ultimo credito segun la fecha		
		
			/*
			Select * From #tab01
			Select CCODCLIENTE from #tab04 order by CCODCLIENTE 

			Select * From #tab01 where CCODCLIENTE = '107010027798'
			order by DFECDESCRE desc
			Select CCODCLIENTE,CCODCTACRE,DFECDESCRE
			From #tab01 
			where CCODCLIENTE = '107010027798'
				and DFECDESCRE = 
						(select max(DFECDESCRE)
						 from #tab01
						 where CCODCLIENTE='107010027798')
			Order by cCodCliente
			*/
			
			Select * into #tab05 from
			(Select top 1 CCODCLIENTE,DFECDESCRE,CCODCTACRE From #tab01) as tmp
			
			--Select * from #tab05
			Delete from #tab05
			-- Drop table #tab05							

		------------------------DETERMINAR EL ULTIMO MOV-----------------------------
			Declare @codcli char(12), @ccodcred char(18), @fecdes date			
			Declare cUltMov CURSOR FOR	
				select CCODCLIENTE from #tab04 (NOLOCK) 						

			OPEN cUltMov
				FETCH cUltMov into @codcli
				WHILE (@@FETCH_STATUS=0)
				BEGIN					

					Insert Into #tab05 					
					Select top 1 CCODCLIENTE,DFECDESCRE,CCODCTACRE
					From #tab01 
					where CCODCLIENTE = @codcli --'107010027798'
						and DFECDESCRE = 
								(select max(DFECDESCRE)
								 from #tab01
								 where CCODCLIENTE = @codcli) --'107010027798')									 
					
				FETCH cUltMov INTO @codcli
				END
				CLOSE cUltMov
				DEALLOCATE cUltMov
		-------------------------------------------------------------
		--Select * from #tab05
		-- (119,767 row(s) affected)		

			/*
			Select CCODCLIENTE, count(CCODCLIENTE) from #tab05 
			group by CCODCLIENTE
			having count(CCODCLIENTE) > 1
			*/			

			/*
			Select * from #tab05
			where CCODCLIENTE = '107010027798'

			Select * from #tab01
			where CCODCLIENTE = '107010027798'
			order by DFECDESCRE desc
			*/
	
	--05 creditos cuyo ultimo movimiento no supere mas de un año 360 dias

		--FUC: 2014-11-30
		--Select * from #tab05
		
		Declare @fuc as date
		Set @fuc = '2014-11-30'
			Select * into #tab06 from (
				Select *, DifFucFecDesem=datediff(day,DFECDESCRE,@fuc) 
				from #tab05
				where datediff(day,DFECDESCRE,@fuc) <= 360
				--order by DFECDESCRE asc
				) as tmp
					-- 360: (48,103 row(s) affected)

			--Select * from #tab06 order by DFECDESCRE asc
		
	--06 POBLACION OBJETIVO
		SELECT * INTO #tab07 from (
			Select 
				A.CCODCLIENTE, A.DFECDESCRE, B.DifFucFecDesem, A.CCODCTACRE, A.CCODTIPCRE, A.CCODPRODUC, A.CCODSUBPRO
				,A.cDesTipCre ,A.cDesProCre, A.cDesSubCre, A.cCodOficin, A.cDescriEst, A.cEstCreCon, A.cDesConCre
				,A.nNumCuoApr ,A.nDiaAtrCre --, B.CCODCLIENTE, B.DFECDESCRE, B.CCODCTACRE	
			from #tab01 A
				inner join #tab06 B
					on A.CCODCTACRE = B.CCODCTACRE
								) as tmp
					-- (44,968 row(s) affected)
					-- SELECT * FROM #tab07
	
	CREATE NONCLUSTERED INDEX #tab07_CCODCTACRE_IXN ON #tab07 (CCODCTACRE)

	--07 MORA MAXIMA HISTORICA A PARTIR DEL FUC
		
		----------------CRUCE CON el PLANPAGOS--------------------------------------------------------
		-- Drop table #tab08
		Select * into #tab08 from (	
			SELECT A.* 
				  ,PcCodCtaCre=B.cCodCtaCre,B.cCodPlaPag,B.cNumCuoPla,B.dFecVenPag,B.dFecPagCuo,B.NDIAVENCUO
				  ,B.cCodEstCuo 
			FROM [#tab07] A
				INNER JOIN [KPYDPLANPAGCRE] B
					ON A.cCodCtaCre = B.cCodCtaCre
			GROUP BY B.cCodCtaCre,B.cCodPlaPag,B.cNumCuoPla,B.dFecVenPag,B.dFecPagCuo,B.NDIAVENCUO,B.cCodEstCuo 
				,A.CCODCLIENTE, A.DFECDESCRE, A.DifFucFecDesem, A.CCODCTACRE, A.CCODTIPCRE, A.CCODPRODUC, A.CCODSUBPRO
				,A.cDesTipCre ,A.cDesProCre, A.cDesSubCre, A.cCodOficin, A.cDescriEst, A.cEstCreCon, A.cDesConCre
				,A.nNumCuoApr ,A.nDiaAtrCre
			--HAVING B.cCodPlaPag  = MAX (B.cCodPlaPag)
			--ORDER BY CCODCLIENTE 	
			) AS tmp		
				
				-- ( row(s) affected)

				/*
					Select * from #tab08
					where CCODCTACRE = '107019101002408215'

				select * from [KPYDPLANPAGCRE]
				where CCODCTACRE = '107019101002408215'

				select nDiaAtrCre,* from [KPYMCRECONVEN]
				where CCODCTACRE = '107019101002408215'
				*/

	CREATE NONCLUSTERED INDEX #tab08_CCODCLIENTE_IXN ON #tab08(CCODCLIENTE)
	CREATE NONCLUSTERED INDEX #tab08_CCODCTACRE_IXN ON #tab08(CCODCTACRE)
	CREATE NONCLUSTERED INDEX #tab08_NDIAVENCUO_IXN ON #tab08(NDIAVENCUO)	
	CREATE NONCLUSTERED INDEX #tab08_PcCodCtaCre_IXN ON #tab08(PcCodCtaCre)		

			--------------ALTERANDO TABLA #tab08---------------------------------------
				--SELECT * FROM #tab08 ORDER BY CCODCTACRE			
				ALTER TABLE #tab08
				ADD MoraPromedio decimal (10,5), MoraMax decimal (10,5)
					

				/*
					ALTER TABLE #tab08
					ALTER COLUMN NDIAVENCUO decimal (10,5)					
				*/

				--AGREGANDO CUOTAS PENDIENTES

				-- 02 Cuotas Pendientes
					ALTER TABLE #tab08
					Add CuotaPag decimal (10,5) , CuotaPend decimal (10,5)
						,PorcPag decimal (10,5)
					-- Drop column CuotaPag, CuotaPend
					-- Select * from #tab08																				
					
				
			------------ACTUALIZANDO LOS NEGATIVOS A 0-----
				UPDATE #tab08
				SET NDIAVENCUO = 0
				WHERE NDIAVENCUO < 0

			-- ACTUALIZANDO A 0 nDiaAtrCre NEGATIVOS----
				UPDATE  #tab08
				SET nDiaAtrCre = 0
				WHERE nDiaAtrCre < 0
			---------------------------------------------------------
				/*
				Select * from #tab08 order by CCODCTACRE 

						Select cDescriEst,cEstCreCon,cDesConCre from #tab08 
						group by cDescriEst,cEstCreCon,cDesConCre
						
						cDescriEst	cEstCreCon	cDesConCre
						CANCELADO		G		CANCELADO
						CASTIGADO		I		CASTIGADOS
						JUDICIAL		H		JUD.REFINANCIADO
						JUDICIAL		H		JUDICIAL
						VIGENTE			F		REFINANCIADO
						VIGENTE			F		VENCIDO
						VIGENTE			F		VENCIDO REFINANCIADO
						VIGENTE			F		VIGENTE
						*/
						
						/*
						Select * from #tab08 
						where --cEstCreCon = 'I' --and cDesConCre='CASTIGADOS' 
							 CCODCTACRE = '107019101002408215'
						order by cCodPlaPag,cNumCuoPla
						
						Select cCodCtaCre,cCodPlaPag,cNumCuoPla,dFecVenPag,dFecPagCuo,nDiaVenCuo
						From [KPYDPLANPAGCRE]
						Where CCODCTACRE = '107019101002408215'
						Order by cCodPlaPag,cNumCuoPla	
						*/			
						
			------------------------CURSOR MORA PROMEDIO Y MORA MAXIMA -----------------------------------
				Declare @ccodcliente1 char(12), @codcred char(18)	,@MoraPromedio1 decimal (10, 5)
				,@MoraMax1 decimal (10, 5), @estado char(1)			
				
					Declare cCredCanc CURSOR FOR	
						Select distinct CCODCTACRE from #tab08 (NOLOCK) 										

					OPEN cCredCanc
						FETCH cCredCanc into @codcred
						WHILE (@@FETCH_STATUS=0)
						BEGIN				

						Set @estado = (Select distinct cEstCreCon from #tab08 (NOLOCK) 
										where cCodCtaCre = @codcred)

						If @estado = 'F' or @estado ='G'
						Begin 
							set @MoraPromedio1 =
								(Select 
								 ceiling(avg (P.NDIAVENCUO))
								from [#tab08] P
								where P.cCodCtaCre = @codcred									
									AND P.cCodPlaPag in  
										(select max(cCodPlaPag) from [#tab08] (NOLOCK)
											where cCodCtaCre = @codcred))									
			
							set @MoraMax1 =
								(Select 				 
								 max (
								 (CASE WHEN P.NDIAVENCUO > 0 				 				 
								 THEN P.NDIAVENCUO
								 ELSE 0 END)) 
								from [#tab08] P
								where P.cCodCtaCre = @codcred									
									AND cCodPlaPag in  
										(select max(cCodPlaPag) from [#tab08] (NOLOCK)
											where cCodCtaCre = @codcred))	
							
							end
							
							else  
							Begin
								set @MoraPromedio1 =
								(Select 
								 ceiling(avg (P.NDIAVENCUO))
								from [#tab08] P
								where P.cCodCtaCre = @codcred									
									AND P.cCodPlaPag in  
										(select max(cCodPlaPag)-1 from [#tab08] (NOLOCK)
											where cCodCtaCre = @codcred))									
			
								set @MoraMax1 =
									(Select 				 
									 max (
									 (CASE WHEN P.NDIAVENCUO > 0 				 				 
									 THEN P.NDIAVENCUO
									 ELSE 0 END)) 
									from [#tab08] P
									where P.cCodCtaCre = @codcred										
										AND cCodPlaPag in  
											(select max(cCodPlaPag)-1 from [#tab08] (NOLOCK)
												where cCodCtaCre = @codcred))	

							End	
																																														
							UPDATE #tab08
							SET MoraPromedio = @MoraPromedio1
							WHERE CCODCTACRE = @codcred 										

							UPDATE #tab08
							SET MoraMax = @MoraMax1
							WHERE CCODCTACRE = @codcred 																							

						FETCH cCredCanc INTO @codcred
						END
						CLOSE cCredCanc
						DEALLOCATE cCredCanc

			----------------VERIFICANDO---------------------------
	
				/*
				Select distinct CCODCTACRE, nNumCuoApr,nDiaAtrCre, MoraPromedio,MoraMax
				from #tab08 (NOLOCK) 					
				order by CCODCTACRE

				Select distinct CCODCTACRE, nNumCuoApr,nDiaAtrCre, MoraPromedio,MoraMax,cEstCreCon
				from #tab08 (NOLOCK) 					
				where --MoraPromedio is null
					MoraMax is null
				order by CCODCTACRE
				*/

	-- 08 ENTREGABLE FINAL
		-- Select * from #tab08
		-- Drop table #tab09
		Select * into #tab09 FROM (Select top 1 * from #tab08 (NOLOCK)) as tmp
		DELETE FROM #tab09
		-- Select * from #tab09

			------------------------CURSOR SOLO UN CREDITO -----------------------------------
				Declare @codclie01 char(12), @codcred01 char(18)			  		
			
					Declare cFiltrando CURSOR FOR	
						Select distinct CCODCTACRE from #tab08 (NOLOCK) 					

					OPEN cFiltrando
						FETCH cFiltrando into @codcred01
						WHILE (@@FETCH_STATUS=0)
						BEGIN	

						Insert Into #tab09
						Select top 1
							CCODCLIENTE,DFECDESCRE,DifFucFecDesem,CCODCTACRE,CCODTIPCRE,CCODPRODUC,CCODSUBPRO
							,cDesTipCre,cDesProCre,cDesSubCre,cCodOficin,cDescriEst,cEstCreCon,cDesConCre
							,nNumCuoApr,nDiaAtrCre,PcCodCtaCre,cCodPlaPag,cNumCuoPla,dFecVenPag,dFecPagCuo
							,NDIAVENCUO,cCodEstCuo,MoraPromedio,MoraMax
							,CuotaPag,CuotaPend,PorcPag
							from #tab08
							where CCODCTACRE = @codcred01																		

						FETCH cFiltrando INTO @codcred01
						END
						CLOSE cFiltrando
						DEALLOCATE cFiltrando
				------------------------------------------------------------------------------
				/*
						SELECT * FROM #tab09
						ORDER BY nDiaAtrCre DESC
				*/				
				-------------------------------------------

			CREATE NONCLUSTERED INDEX #tab09_CCODCLIENTE_IXN ON #tab09(CCODCLIENTE)
			CREATE NONCLUSTERED INDEX #tab09_CCODCTACRE_IXN ON #tab09(CCODCTACRE)							
	
	------------------------CURSOR CUOTAS PEND-----------------------------------
		Declare @codcred10 varchar(18), @CuotaPag10 decimal (10,5)
			,@CuotaPend10 decimal (10,5), @CuotasAprob10 int
			,@PorcPag10 decimal (10,5)
			
			Declare cCuotaPend01 CURSOR FOR
				
				Select distinct CCODCTACRE from #tab09 (NOLOCK) 									

			OPEN cCuotaPend01
				FETCH cCuotaPend01 into @codcred10
				WHILE (@@FETCH_STATUS=0)
				BEGIN	
				
				Set @CuotasAprob10 = ( Select nNumCuoApr from #tab09 
										Where CCODCTACRE = @codcred10)
				
				Set @CuotaPag10 = 
						(Select count(distinct cNumCuoPla) 
						 From #tab09 (NOLOCK) -- [KPYDPLANPAGCRE] 
						 Where cCodCtaCre = @codcred10 and cCodEstCuo = 'P'
								and cCodPlaPag in 
								(Select max(cCodPlaPag) from #tab09 (NOLOCK)
										--[KPYDPLANPAGCRE] (NOLOCK)
								 WHERE cCodCtaCre = @codcred10 and cCodEstCuo = 'P'))

				Set @CuotaPend10 = ( @CuotasAprob10 - @CuotaPag10 )	
				Set @PorcPag10 = (( @CuotaPag10 / @CuotasAprob10 ) * 100)							
				
				UPDATE #tab09
				SET CuotaPag = @CuotaPag10
				WHERE CCODCTACRE = @codcred10	
				
				UPDATE #tab09
				SET CuotaPend = @CuotaPend10
				WHERE CCODCTACRE = @codcred10																				

				UPDATE #tab09
				SET PorcPag = @PorcPag10
				WHERE CCODCTACRE = @codcred10	
				
				FETCH cCuotaPend01 INTO @codcred10
				END
				CLOSE cCuotaPend01
				DEALLOCATE cCuotaPend01
		-------------------------------------------------------------------	
			/*
				Select * from #tab09		
					-- (41,951 row(s) affected)
					-- (39,376 row(s) affected)
			*/			
		------------------------------------------------------------------------------------------------
		
		-- drop table #tab10
		SET LANGUAGE spanish;
		Select * into #tab10 from (
				SELECT 
					CodigoCliente = A.CCODCLIENTE, CodigoCredito = A.CCODCTACRE, CodTipoCredito = A.CCODTIPCRE
					,CodProducto = A.CCODPRODUC, CodSubProducto = A.CCODSUBPRO, TipoCredito = A.cDesTipCre
					,Producto = A.cDesProCre, SubProducto = A.cDesSubCre, FechaDesem = A.DFECDESCRE
					,Anio = year(A.DFECDESCRE), Mes = MONTH (A.DFECDESCRE), NombreMes = DATENAME(month, A.DFECDESCRE)				
					,DifFucFecDesem, CodOficin = A.cCodOficin, Oficina = O.cDesOficin, NumCuotasAprob = A.nNumCuoApr
					,SituacionCredito = A.cDesConCre, MoraPromedio,	MoraMax, CuotaPag, CuotaPend, PorcPag					
					,MontoDesemb = CRE.nMonCapDes, Moneda = CRE.cCodTipMon
					,CIUU = isnull(C.cCodCiiu,'9999') , Modalidad = CRE.cCodModCre
					,Plazo = CRE.cCodPlazo , IndicadorRefinan = CRE.cCodRefina
					,IndicadorReprog = CRE.cCodReprog ,TipoCuota = CRE.cCodTipCuo					 
					,LibreAmort = CRE.cLibAmoCre ,TipoPeriodo = CRE.cTipPeriodo 
					,TipoTasaCompen = CRE.cTipTasCom ,TasaInteres = CRE.nTasIntCom
					,TipoTasaMora = CRE.cTipTasMor 	,TasaMoratoria = CRE.nTasIntMor			
					,RDS = isnull(F.cIndRDS,'No Registra')
					,DestinoCred = CRE.cCodDesCre		
					,AsesorOrigen = S.cCodUsuAna			
					,AsesorActual = CRE.cCodUsuAna			
					,FechaCulmina = left(cast(CRE.dFecCulCre as date),10)					
					,DiasPlazo = CRE.nNumDiaApr			
					,DiasGracia = CRE.nNumDiaGra
					,DiasEfectivos = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)	
					,C.CCODSBS, G.cCodLinCre, CRE.cCodSolCre					
					
				FROM [#tab09]  A				
					INNER JOIN [GENTOficinas] O 
						ON O.cCodOficin = A.cCodOficin	
					inner join [KPYMCRECONVEN] CRE (NOLOCK)
						On CRE.cCodCtaCre = A.CCODCTACRE
					INNER JOIN [GENMCRECLI] G 
						ON G.cCodCtaCre = CRE.cCodCtaCre
					left join KPYDRieSobEnd F
						on F.cCodCtaCre = A.CCODCTACRE 			
					--left JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 				
					left join CMACHYOCLI.dbo.[CLIMCLIENTES] C 				
						ON C.cCodCliente = A.CCODCLIENTE	
					inner join kpymsolicitud S
						on S.cCodSolCre = CRE.cCodSolCre				
				-- ORDER BY A.CCODCLIENTE
				) as tmp
				
		-- (44,968 row(s) affected)		
				
		--*****************************INDEXANDO*****************************************
		CREATE NONCLUSTERED INDEX #tab10_CodigoCliente_IXN ON #tab10(CodigoCliente)
		CREATE NONCLUSTERED INDEX #tab10_CodigoCredito_IXN ON #tab10(CodigoCredito)
		CREATE NONCLUSTERED INDEX #tab10_CCODSBS_IXN ON #tab10(CCODSBS)						
		CREATE NONCLUSTERED INDEX #tab10_cCodLinCre_IXN ON #tab10(cCodLinCre)	
		CREATE NONCLUSTERED INDEX #tab10_cCodSolCre_IXN ON #tab10(cCodSolCre)		
		--------------------**************************************************************	

		/*
				Select * from #tab10
					-- (41,951 row(s) affected)	
		*/
			
		Select * into #tab11 from (
				Select A.* 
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
				From #tab10 A	
					inner join [HYO00402].CRICMACHYO_DIARIO.dbo.urirccmae B			
						on B.cCodSbs = A.CCODSBS
					) as tmp

		/*
			Select * from #tab11
				-- (38,273 row(s) affected)
				
		*/

		CREATE NONCLUSTERED INDEX #tab11_CodigoCliente_IXN ON #tab11(CodigoCliente)
		CREATE NONCLUSTERED INDEX #tab11_CodigoCredito_IXN ON #tab11(CodigoCredito)
		CREATE NONCLUSTERED INDEX #tab11_CCODSBS_IXN ON #tab11(CCODSBS)						
		CREATE NONCLUSTERED INDEX #tab11_cCodLinCre_IXN ON #tab11(cCodLinCre)	
		CREATE NONCLUSTERED INDEX #tab11_cCodSolCre_IXN ON #tab11(cCodSolCre)	

		/*
				Select * From #tab11
				Where FechaCulmina = ''
						FechaCulmina is NULL
					-- (25,918 row(s) affected)
		*/

		Update #tab11
		Set FechaCulmina = ''
		Where FechaCulmina is NULL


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
				From #tab11 A
					/*
					inner JOIN GENMCRECLI GEN (NOLOCK) 
						ON (GEN.CCODCTACRE = A.CCODCTACRE)	
					*/
					inner join KPYDGARLINCRE GARLIN (NOLOCK) 
						on GARLIN.cCodLinCre = A.cCodLinCre
					inner JOIN GENDGARANTIA TIPGAR (NOLOCK)
						ON TIPGAR.CCODgarant = GARLIN.CCODTIPGAR and TIPGAR.lconestado = 1
					/*
					inner JOIN GENTMONEDA M (NOLOCK) 
						ON M.CCODTIPMON = GARLIN.CCODTIPMON										
					Inner join KPYDGarLinCre DG	
						on DG.cCodLinCre = A.cCodLinCre								
					*/
					--INNER join HYO00402.CMACHYOCLI_MANIANA.dbo.CLIMGarCliente CG
					inner join CMACHYOCLI_201509.dbo.CLIMGarCliente CG 				
						on CG.cCodCliente = GARLIN.cCodCliente 
							and CG.cCodTipGar = GARLIN.cCodTipGar
							and CG.cCodGarCli = GARLIN.cCodGarCli
					--INNER join HYO00402.CMACHYOCLI_MANIANA.dbo.CLIDDirGarant CD
					inner join CMACHYOCLI_201509.dbo.CLIDDirGarant CD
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
					Select * from #tab077

				Select COUNT(DISTINCT cCodLinCre) from #tab077
					-- 313,189
				Select * from #tab07 -- (313,265 row(s) affected)
				*/

				/*
				Select TipoGarantia,DescripcionTipoGarantia
				from #tab077
				Group By TipoGarantia,DescripcionTipoGarantia
				Order By TipoGarantia
				
				Select * from GENDGARANTIA where lconestado = '1'
				Order By ccodgarant

				Select count(distinct cCodLinCre) from #tab077

				Select * from #tab077 where CCODCTACRE in
					('107012101002688579',
					'107012101002689061',
					'107012101002690152',
					'107010101004665124',
					'107010101004666771')
				 /*
				 
				 Select * from KPYDGARLINCRE
				 Select * from GENDGARANTIA

				 */		 						

				Select len(cCodLinCre) from #tab02
				*/
			--04 AGRUPANDO LAS GARANTIAS
					/*
					Select cCodLinCre, count(CodigoGarantia) from #tab077 
					Group By cCodLinCre
					Having count(CodigoGarantia) > 1

					Select cCodLinCre, count(CodigoGarantia) from #tab077 
					Group By cCodLinCre
					Having count(CodigoGarantia) = 1
					*/
					-- drop table #tab03
					-- drop table #tab078
					Select * into #tab078 from 
							(select top 1 cCodLinCre,TipoGarantia,DescripcionTipoGarantia
								,MontoGravamenSoles,DeparGarantia,ProvGarantia
								,DisttGarantia 
							from #tab077 ) as tmp
					-- Select * from #tab078
					Delete from #tab078

					  --UNA SOLA GARANTIA
					  Insert Into #tab078
							Select cCodLinCre,TipoGarantia,DescripcionTipoGarantia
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
							cCodLinCre,TipoGarantia,DescripcionTipoGarantia
							,MontoGravamenSoles,DeparGarantia,ProvGarantia
								,DisttGarantia 
							from #tab077 ) as tmp
					 -- Select * from #tab079
					 Delete from #tab079
					 -- drop table #tab033
					 -- drop table #tab079
					
					  Insert Into #tab079							
					  Select cCodLinCre,TipoGarantia,DescripcionTipoGarantia
							,MontoGravamenSoles,DeparGarantia,ProvGarantia
							,DisttGarantia 
					  from #tab077 
					  where cCodLinCre in (
									Select cCodLinCre --, count(CodigoGarantia) 
									from #tab077 
									Group By cCodLinCre
									Having count(CodigoGarantia) > 1
					  					  )
					
					/*
						SELECT * FROM #tab079					
						SELECT * FROM #tab078

					SELECT cCodLinCre, count(cCodLinCre)
					FROM #tab078
					Group By cCodLinCre
					Having count(cCodLinCre) > 1
					
					SELECT cCodLinCre, count(cCodLinCre)
					FROM #tab079
					Group By cCodLinCre
					Having count(cCodLinCre) > 1
					*/
					--insert into #tab03
					-- drop table #tab078
					
	----------------------------cursor -----------------------
				Declare @codLinCre char(18) 
				
					Declare cG001 CURSOR FOR
						select distinct cCodLinCre from #tab079 (NOLOCK)
					OPEN cG001
					FETCH cG001 into @codLinCre
					WHILE (@@FETCH_STATUS=0)
					BEGIN				
						Insert into #tab078
							Select top 1					
							cCodLinCre,TipoGarantia = 'GAMIX',DescripcionTipoGarantia='GarantiasMixtas'
							,MontoGravamenSoles=sum(MontoGravamenSoles)
							,DeparGarantia,ProvGarantia
							,DisttGarantia 
							from #tab079
							Where cCodLinCre = @codLinCre
							Group By cCodLinCre,TipoGarantia,DeparGarantia,ProvGarantia,DisttGarantia 							

					FETCH cG001 INTO @codLinCre
					END
					CLOSE cG001
					DEALLOCATE cG001

	-------------------------------------------------------------------		
					
					-- Select * from #tab078

					--having  cCodLinCre = '0020094770' --CCODCTACRE = '107002101009179435'
					--Order By CCODCTACRE										

					/*
						Select * from #tab12
							-- (38,677 row(s) affected)
					*/

			--05 CRUCE
			-- Drop table #tab12
			Select * into #tab12 from (
				Select A.*
					--,B.CodigoGarantia,B.TipoGarantia, B.Moneda
					,B.TipoGarantia,B.DescripcionTipoGarantia,B.MontoGravamenSoles
					,B.DeparGarantia, B.ProvGarantia, B.DisttGarantia
				from #tab11 A		
					--inner join #tab03 B
					INNER join #tab078 B
						on A.cCodLinCre = B.cCodLinCre
					) as tmp

					-- (35,661 row(s) affected)

				-- Select * from #tab12
		
		CREATE NONCLUSTERED INDEX #tab12_CodigoCliente_IXN ON #tab12(CodigoCliente)
		CREATE NONCLUSTERED INDEX #tab12_CodigoCredito_IXN ON #tab12(CodigoCredito)
		CREATE NONCLUSTERED INDEX #tab12_CCODSBS_IXN ON #tab12(CCODSBS)						
		CREATE NONCLUSTERED INDEX #tab12_cCodLinCre_IXN ON #tab12(cCodLinCre)	
		CREATE NONCLUSTERED INDEX #tab12_cCodSolCre_IXN ON #tab12(cCodSolCre)	


	--10 AVAL

	-- Select * from #tab04 C
	-- drop table #tabaval
	Select * into #tabaval from (
	  Select  
			A.cCodLinCre,B.cCodRelCta,B.cDesRelCta												
			--,C.*
		From KPYTCREMULCLI A							
			inner join GENTTipRelCta B
				on A.cCodRelCta = B.cCodRelCta
			inner join #tab12 C
				on C.cCodLinCre = A.cCodLinCre
		Where B.cCodSistema = 'KPY'						
			and B.cCodRelCta in ('E','G','B','N')
			) as tmp

		/*

		Select * from #tabaval 
				-- (18,577 row(s) affected)
		Select len(cCodLinCre) from #tabaval 

		*/
		
		CREATE NONCLUSTERED INDEX #tabaval_cCodLinCre_IXN ON #tabaval(cCodLinCre)	

		Select * into #tabaval01 from (select top 1 * from #tabaval) as tmp
		Delete from #tabaval01
		
		-- Select * from #tabaval01
		-- drop table #tabaval01
		-----------------------------------------------------------------------
		Declare @codlincre char(10)			  		
			
		Declare cAval CURSOR FOR	

			Select distinct cCodLinCre from #tabaval  (NOLOCK) 								

			OPEN cAval
			FETCH cAval into @codlincre
			WHILE (@@FETCH_STATUS=0)
			BEGIN	

			Insert Into #tabaval01								
				Select top 1
					cCodLinCre,cCodRelCta,cDesRelCta
				from #tabaval
				where cCodLinCre = @codlincre							
				
			FETCH cAval INTO @codlincre
			END
			CLOSE cAval
			DEALLOCATE cAval	
	--------------------------------------------------------------------------------------
	
		/*
		Select cCodLinCre, count(cCodLinCre) 
		from #tabaval
		Group by cCodLinCre
		having count(cCodLinCre) > 1
		
		Select * from #tabaval01
		Select * from #tabaval

		Select cCodLinCre, count(cCodLinCre) 
		from #tabaval01
		Group by cCodLinCre
		having count(cCodLinCre) > 1
		*/

	--------------------------------------------------------------------------------------
		
	-- NIVEL DE APROBACION
		-- Drop table #tab11
		Select * into #tab100 from (
				Select A.cCodSolCre --, A.CCODCLIENTE, A.CCODCTACRE, A.cCodLinCre
					--, B.*
					, NivelAprob = B.cCodTipAct
				From #tab12 A
					inner join kpydComaprCre B
						on A.cCodSolCre = B.cCodSolCre
				Where B.lEstOpiFav = 1
				--Order By A.cCodSolCre
				) as tmp	
	
		CREATE NONCLUSTERED INDEX #tab100_cCodSolCre_IXN ON #tab100(cCodSolCre)

		/*
			Select * from #tab100
			Select len(cCodSolCre) from #tab100
		*/
		-- drop table #tab1000
		Select * into #tab1000 from (Select top 1 * from #tab100) as tmp
		Delete from #tab1000
		-- Select * from #tab1000

		---------------------------- CURSOR ---------------------------

			Declare @codsolcre000 char(10) 				
				Declare cNivelA CURSOR FOR
					
				Select distinct cCodSolCre from #tab100 (NOLOCK)					

				OPEN cNivelA
				FETCH cNivelA into @codsolcre000
				WHILE (@@FETCH_STATUS=0)
				BEGIN			
					  
				Insert Into #tab1000 					
					Select top 1
						cCodSolCre,NivelAprob
					From #tab100 
					Where cCodSolCre = @codsolcre000
			
				FETCH cNivelA INTO @codsolcre000
				END
				CLOSE cNivelA
				DEALLOCATE cNivelA

	-------------------------------------------------------------------------------------
			/*
				Select A.*
				From #tab12 A			
		
				Select *
				From [HYO00402].CMACHYOCLI_MANIANA.dbo.CLIDFUEINGRESO A(NOLOCK)	
				Where cCodCliente = '107013157145'
			*/

		Select * into #CantFI from (
				Select 
					B.CodigoCliente, cCodFueIng = count(A.cCodFueIng) --, cCodTipFin = count(A.cCodTipFin)
				From [HYO00402].CMACHYOCLI_MANIANA.dbo.CLIDFUEINGRESO A (NOLOCK)	
					inner join #tab12 B
						on B.CodigoCliente = A.cCodCliente
				Group By B.CodigoCliente
				--Order By count(A.cCodFueIng) desc
				) as tmp
		
			-- Select * from #CantFI Order By cCodFueIng desc
		
		CREATE NONCLUSTERED INDEX #CantFI_CodigoCliente_IXN ON #CantFI(CodigoCliente)	

			-- (35,661 row(s) affected)

	-------------------------------------------------------------------------------------
		/*
				Select AsesorOrigen, AsesorActual
				From #tab12 A

				Select AsesorOrigen, AsesorActual
				From #tab12 A
				Group By AsesorOrigen, AsesorActual
				Order By AsesorOrigen, AsesorActual
		*/

		-- Drop table #Asesor

			--Separando
		/*
			Select len(AsesorOrigen), AsesorActual
			From #tab12 A

			Select AsesorOrigen, count(AsesorOrigen)
			From #tab12 A
			Group By AsesorOrigen
			Having count(AsesorOrigen) > 1
			Order By count(AsesorOrigen) desc
		*/
			--tablas separadas por cada tipo asesor
					/*
						drop table #tao
						drop table #taa
					*/
				Select * into #tao from (Select top 1 AsesorOrigen From #tab12 A) as tmp
				Select * into #taa from (Select top 1 AsesorActual from #tab12 A) as tmp
					Delete from #tao
					Delete from #taa

		---------------------------- CURSOR ---------------------------
			Declare @codAO char(6) 				
				Declare cAseOri CURSOR FOR
					
				Select distinct AsesorOrigen from #tab12 (NOLOCK)					

				OPEN cAseOri
				FETCH cAseOri into @codAO
				WHILE (@@FETCH_STATUS=0)
				BEGIN			
					  
				Insert Into #tao 					
					Select top 1
						AsesorOrigen
					From #tab12 A					
					Where AsesorOrigen = @codAO
			
				FETCH cAseOri INTO @codAO
				END
				CLOSE cAseOri
				DEALLOCATE cAseOri

	-------------------------------------------------------------------------------------

		--	Select * from #tao

	---------------------------- CURSOR ---------------------------
			Declare @codAA char(6) 				
				Declare cAseAct CURSOR FOR
					
				Select distinct AsesorActual from #tab12 (NOLOCK)					

				OPEN cAseAct
				FETCH cAseAct into @codAA
				WHILE (@@FETCH_STATUS=0)
				BEGIN			
					  
				Insert Into #taa 					
					Select top 1
						AsesorActual
					From #tab12 A					
					Where AsesorActual = @codAA
			
				FETCH cAseAct INTO @codAA
				END
				CLOSE cAseAct
				DEALLOCATE cAseAct

	-------------------------------------------------------------------------------------

		--	Select * from #taa
		
	-------------------------------------------------------------------------------------


	Select * into #tao1 from (
			Select A.AsesorOrigen, CategAseOrigen = isnull(N1.cDesClaSub,'No Registra')
				,FecIngAseOri = left(cast(P1.dFecIngIns as date),10)
				,AntigAsesorOrigen = datediff(year,P1.dFecIngIns,getdate())
				,FecCesAseOri = left(cast(P1.dFecCesIns as date),10)
				,EstLabAseOri = Case when P1.dFecCesIns is null then 'VIGENTE'
									else 'CESADO' END	
			From #tao A
				left join sipmpersonal P1 
						on P1.cCodPerson = A.AsesorOrigen
					left join SIPTCLASUBNIV N1					   
						on N1.nCodPAPApr = P1.nCodPAPApr
							and N1.cCodClaSub = P1.cCodClaSub
							and N1.cCodNivel = P1.cCodNivel
							and N1.cCodSubNiv = P1.cCodSubNiv
				) as tmp



	Select * into #taa1 from (	
		Select
			A.AsesorActual, CategAseActual = isnull(N2.cDesClaSub,'No Registra')
			,FecIngAseAct = left(cast(P2.dFecIngIns as date),10)
			,AntigAsesorActual = datediff(year,P2.dFecIngIns,getdate())
			,FecCesAseAct = left(cast(P2.dFecCesIns as date),10)
			,EstLablAseAct = Case when P2.dFecCesIns is null then 'VIGENTE'
							 ELSE 'CESADO' END	
		From #taa A		
			left join sipmpersonal P2 
				on P2.cCodPerson = A.AsesorActual
			left join SIPTCLASUBNIV N2					   
				on N2.nCodPAPApr = P2.nCodPAPApr
					and N2.cCodClaSub = P2.cCodClaSub
					and N2.cCodNivel = P2.cCodNivel
					and N2.cCodSubNiv = P2.cCodSubNiv
			) as tmp		

			/*
			left join SIPTCARGOPER C
				on C.cCodGruPer = P.cCodGruPer 
			*/
		
	/*
		select * from SIPTCLASUBNIV
		SELECT * FROM sipmpersonal 


		SELECT 
			P1.cCodPerson, P1.cNomPerson,CategAseOrigen = isnull(N1.cDesClaSub,'No Registra')
			, P1.dFecRegPer, P1.dFecIngIns, P1.dFecCesIns
		FROM sipmpersonal P1
			/*
			left join sipmpersonal P1 
				on P1.cCodPerson = A.cCodPerson
			*/
			left join SIPTCLASUBNIV N1					   
				on N1.nCodPAPApr = P1.nCodPAPApr
					and N1.cCodClaSub = P1.cCodClaSub
					and N1.cCodNivel = P1.cCodNivel
					and N1.cCodSubNiv = P1.cCodSubNiv
		Where -- A.cCodPerson = 'GPENAG' -- 'EAGUIR' 
			 P1.dFecRegPeR != P1.dFecIngIns
		
		SELECT * FROM SIPTCLASUBNIV
		
		sELECT * FROM sipmpersonal
		WHERE dFecRegPeR != dFecIngIns

		--WHERE cNomPerson LIKE '%aguirre%colo%'

		Select * from #tab12 A

	*/
	--------------------------------------------------------------------------------------
		--Numero Avales
		-- Select * from #tabaval 

		Select * into #NumAvalInt from (
				Select cCodLinCre,NumAvalInt = count(cDesRelCta) from #tabaval 
				Group By cCodLinCre
				--Order By count(cDesRelCta) desc
				) as tmp
			

	--------------------------------------------------------------------------------------			
	
	---------------------------------------------------------------
	
	-- INSERTANDO EEFF

	Select * from #tab12
		-- cCodSolCre				
		
		
		Select * into #DEvaSolici from (
			Select top 1 nNumEvaMes,cCodSolCre from KpyDEvaSolici			
			) as tmp
		-- Drop table #DEvaSolici
		-- Select * from #DEvaSolici
		Delete from #DEvaSolici

		-- Select len(cCodSolCre) from #tab09 (NOLOCK)

		----------------------------CURSOR EVALUACION-----------------------
			Declare @codsolcre char(10) 				
				Declare cE CURSOR FOR
					
				Select cCodSolCre from #tab12 (NOLOCK)					

				OPEN cE
				FETCH cE into @codsolcre
				WHILE (@@FETCH_STATUS=0)
				BEGIN			
					  
				Insert Into #DEvaSolici 					
					Select top 1
						nNumEvaMes,cCodSolCre 	
					FROM KpyDEvaSolici
					where cCodSolCre = @codsolcre						
			
				FETCH cE INTO @codsolcre
				END
				CLOSE cE
				DEALLOCATE cE
		-------------------------------------------------------------------	

			-- drop table #EvaSolMes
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

	-- Select * from #DEvaSolici A

		----------------------------CURSOR EVALUACION-----------------------
			Declare @numeva char(7) 				
				Declare cEv CURSOR FOR
					
				Select nNumEvaMes from #DEvaSolici (NOLOCK)					

				OPEN cEv
				FETCH cEv into @numeva
				WHILE (@@FETCH_STATUS=0)
				BEGIN			
					  
				Insert Into #EvaSolMes 					
					Select top 1
					B.nNumEvaMes
					,B.nLiqActPas, B.nSolPat, B.nRotCapTra, B.nRenAct, B.nRotInv, B.nAplFin	
					From KpyMEvaSolMes B
					Where B.nNumEvaMes = @numeva
			
				FETCH cEv INTO @numeva
				END
				CLOSE cEv
				DEALLOCATE cEv
		-------------------------------------------------------------------
		

		-- Drop table #tab13
	Select * into #tab13 from (
		Select A.*
			,Liquidez = ISNULL(C.nLiqActPas,0), Solvencia = isnull(C.nSolPat,0)
			,RotacionCapital =  isnull(C.nRotCapTra,0), RentActivo = isnull(C.nRenAct,0)
			,RotInv = isnull(C.nRotInv,0), ApalFinan = isnull(C.nAplFin,0) 
		From #tab12 (nolock) A
			LEFT join #DEvaSolici B
				on A.cCodSolCre = B.cCodSolCre
			LEFT join #EvaSolMes C
				on C.nNumEvaMes = B.nNumEvaMes
			) as tmp
			
		-- Select * from #tab13

		CREATE NONCLUSTERED INDEX #tab13_CodigoCliente_IXN ON #tab13(CodigoCliente)
		CREATE NONCLUSTERED INDEX #tab13_CodigoCredito_IXN ON #tab13(CodigoCredito)
		CREATE NONCLUSTERED INDEX #tab13_cCodLinCre_IXN ON #tab13(cCodLinCre)		
		CREATE NONCLUSTERED INDEX #tab13_cCodSbs_IXN ON #tab13(cCodSbs)			
		CREATE NONCLUSTERED INDEX #tab13_cCodSolCre_IXN ON #tab13(cCodSolCre)
	
	
	--------------------------------------------------------------------------------------		
	-- FINAL

	Select * into #final from (
				Select 
					A.CodigoCliente, A.CodigoCredito, A.CodTipoCredito, A.CodProducto, A.CodSubProducto
					,A.TipoCredito, A.Producto, A.SubProducto, A.FechaDesem, A.Anio, A.Mes, A.NombreMes
					,A.DifFucFecDesem, A.CodOficin, A.Oficina, TipoOficina = T.cDesTipo
					--,CodOfi = O.cTipOficin
					,A.NumCuotasAprob, A.SituacionCredito
					,A.MoraPromedio, A.MoraMax, A.CuotaPag, A.CuotaPend, A.PorcPag
					,CuotPag_DiasPlazo = A.CuotaPag / DiasPlazo
					,A.MontoDesemb, A.Moneda, A.CIUU
					,A.Modalidad, A.Plazo, A.IndicadorRefinan, A.IndicadorReprog, A.TipoCuota, A.LibreAmort
					,A.TipoPeriodo, A.TipoTasaCompen, A.TasaInteres, A.TipoTasaMora, A.TasaMoratoria, A.RDS	
					,A.DestinoCred, A.FechaCulmina, A.DiasPlazo, A.DiasGracia
					,A.DiasEfectivos, A.NumEntRCC, A.CalifRCC, A.CalifRCCDet
					,A.Porcen0, A.Porcen1, A.Porcen2, A.Porcen3, A.Porcen4, A.TipoGarantia, A.DescripcionTipoGarantia
					,A.MontoGravamenSoles, A.DeparGarantia, A.ProvGarantia, A.DisttGarantia									
					,RiesgoCambiarioCred =	
						Case when CRE.cRieCreCam is null or CRE.cRieCreCam = '' then 'SIN REGISTRO'
						eLSE CRE.cRieCreCam end 
					,AC.NivelAprob
					,NumIngCli = FI.cCodFueIng							
					,Conyugue =  Case when P.cCodConyug is null then 'NO' else 'SI' end 
					,Aval = Case when AA.cCodLinCre is null then 'NO' else 'SI' end	
					,NumAvalInt = isnull(AvI.NumAvalInt,0)
					,A.AsesorOrigen, A.AsesorActual
					,A.Liquidez, A.Solvencia, A.RotacionCapital, A.RentActivo, A.RotInv, A.ApalFinan

				From #tab13 A
					--left join HYO00402.CMACHYOCLI_MANIANA.dbo.CLIMPERNAT P				
					left join CMACHYOCLI_201509.dbo.CLIMPERNAT P				
						on P.cCodCliente = A.CodigoCliente  
					left join #tabaval01 AA								  
						on AA.cCodLinCre = A.cCodLinCre
					inner join #tab1000 AC
						on AC.cCodSolCre = A.cCodSolCre
					inner join KPYMCRECONVEN CRE
						on CRE.cCodCtaCre = A.CodigoCredito
					inner join #CantFI FI
						on FI.CodigoCliente = A.CodigoCliente
					inner join GENTOficinas O
						on O.cCodOficin = A.CodOficin
					inner join GENTTipOficin T
						on T.cTipOficin = O.cTipOficin 
					left join #NumAvalInt AvI
						on AvI.cCodLinCre = A.cCodLinCre
					/*
					LEFT join #Asesor A1
						on A1.AsesorActual = A.AsesorActual
					LEFT join #Asesor A2
					 on A2.AsesorOrigen = A.AsesorOrigen
					*/
			) as tmp

		-- Select * from #final
			-- (35,661 row(s) affected)
			-- (37,930 row(s) affected) -- ultimo cambio 27-11-2015

		Select * into #final02 from (
			Select P.* , 
				--AO.AsesorOrigen, 
				AO.CategAseOrigen, AO.AntigAsesorOrigen, AO.EstLabAseOri,
				--AA.AsesorActual, 
				AA.CategAseActual, AA.AntigAsesorActual, AA.EstLablAseAct				
			from #final P
				left join #taa1 AA
					on AA.AsesorActual =  P.AsesorActual
				LEFT join #tao1 AO
					on AO.AsesorOrigen = P.AsesorOrigen
				) as tmp
					

	---- CONSUMO
		Select * from #final02
		Where CodTipoCredito = '03'

	---- MICRO EMPRESA Y PEQUEÑA EMPRESA
		Select * from #final02
		Where CodTipoCredito in ('02','13')

		/*
				Select * from GENTTipOficin

				Select A.cRieCreCam
				From KPYMCRECONVEN A
				Group By A.cRieCreCam

				-- (38,661 row(s) affected)
		*/

		/*
			Drop table #tab01
			Drop table #tab02
			Drop table #tab03
			Drop table #tab04
			Drop table #tab05
			Drop table #tab06
			Drop table #tab07
			Drop table #tab08
			Drop table #tab09
			Drop table #tab10
			Drop table #tab11
			Drop table #tab12
			Drop table #tab13
			Drop table #CantFI
			Drop table #tabaval01
			drop table #tabaval
			Drop table #tab100
			Drop table #tab1000
			Drop table #tab077
			Drop table #tab078
			Drop table #tab079
			Drop table #final
			Drop table #final02
			drop table #taa1
			drop table #taa
			drop table #tao1
			drop table #tao

		*/