
--01

SELECT	kpy.ccodctacre, ref.cCodSolCre, Fecha = LEFT(CAST(dFecModCta AS DATE),10), cMotCamPla,
		ref.cCodTipRep,cDesMotCam=cDesMotCam + ' ' +isnull(cDesTipRep,''), 	kpy.cEstCreCon
into #detacam
FROM KPYMCRECONVEN kpy 
       inner join KPYDCreRefina ref      
             on kpy.cCodCtaCre = ref.cCtaCreRef
       left join KPYTMotCamPla b  ---  SELECT * FROM KPYTMotCamPla
             on CASE WHEN ref.cMotCamPla  = 2 AND REF.CIndPrePag = 'S' THEN 6 ELSE ref.cMotCamPla END = b.cCodMotCamPla
       left join GentTipRep c --- select * from GentTipRep
             on  CASE WHEN ref.cMotCamPla  = 2 AND REF.CIndPrePag = 'S' THEN 6 ELSE ref.cMotCamPla END = c.cCodMotCamPla
                    and   CASE WHEN ref.cMotCamPla  = 2 AND REF.CIndPrePag = 'S' THEN 1 ELSE ref.cCodTipRep END 
                                 
                     = c.cCodTipRep
where kpy.cEstCreCon IN ('F','H')
       and cCodEstRef = 'R'
       AND dFecModCta >= '2015-01-01'
order by 6 desc ,1,3,2

-- SELECT * FROM #detacam

--02

SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
				nTipCambio = nTipCamFij
			FROM GENTTipCambio
			WHERE left(cast(dFecTipCam as date),10) ='2016-07-01'				
				)

SELECT 	Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE)
				,NombreMes =DATENAME(month, CRE.DFECDESCRE)											
				--Datos del credito					
				,CLI.cCodCliente AS 'CodigoCliente'						
				,CRE.cCodTipCre , CRE.cCodProduc , CRE.cCodSubPro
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
				,nSaldoCapi = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
									THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
										* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)
				,nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END)
				,nSaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)					
				,TEM = CRE.nTasintCom					
				,PlazoCuotaEnDias = CRE.nNumDiaApr
				,CuotasAprobadas = CRE.nNumCuoApr
				,DiasGracia = CRE.nNumDiaGra
				,PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra)									
				,DiasdeMora = CRE.nDiaAtrCre 														 
				,LEFT(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso'										
				,CRE.cCodUsuAna AS 'CodAsesorActual'
				,CRE.cCodDesCre , CRE.cCodOficin
				,Z.ccodctacre, Z.Fecha, Z.cMotCamPla, Z.cCodTipRep, Z.cDesMotCam, Z.cEstCreCon

INTO #curTab01		-- DROP TABLE #curTab01						
FROM [KPYMCRECONVEN] CRE (NOLOCK)
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre	
	INNER JOIN #detacam Z
		ON Z.cCodCtaCre = CRE.cCodCtaCre													

ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)

--03

SELECT 	CRE.Anio , CRE.Mes 
				,CRE.NombreMes
				,CLIM.cCodSbs
				,CRE.CodigoCliente
				,CLIM.cNomCliente AS 'NombreCliente'				
				--Datos del credito	
				,CRE.ccodctacre, CRE.Fecha, CRE.cMotCamPla, CRE.cCodTipRep, CRE.cDesMotCam, CRE.cEstCreCon
				
				,STC.cDesTipCre AS 'TipoCredito'
				,STC.cDesSubTip AS 'SubTipoCredito'			 
				,STC.cDesProCre AS 'ProductoCrediticio' 			 
				,STC.cDesSubcRE AS 'SubProductoCrediticio' 										
				,CRE.Moneda
				,CRE.TipoCambio 
				,CRE.MontoDesembolsoenSoles 						
				,CRE.nSaldoCapi 
				,CRE.nSaldoVen 
				,CRE.nSaldoJud 
				,CRE.TEM 
				,CRE.PlazoCuotaEnDias 
				,CRE.CuotasAprobadas
				,CRE.DiasGracia 
				,CRE.PlazoTotalEnDias 
				,EstadoCredito =
				 Case CRE.cEstCreCon
				 when 'G' then 'CANCELADO' 
				 ELSE D.cDesConCre
				 END
				,CRE.DiasdeMora 
				,CRE.FechaDesembolso				
				,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')				
				,CRE.CodAsesorActual
				,SP.cNomPerson AS 'NombreAsesorActual'			
				,Oficina = O.cDesOficin										
				,Zona = ZON.cDesZona
INTO #curTab02		-- DROP TABLE #curTab02
FROM #curTab01 CRE (NOLOCK)					
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre		
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	LEFT JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.CodAsesorActual	
	--condicion credito 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 		
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = CRE.cCodDesCre											

ORDER BY CRE.Anio , CRE.Mes 

-- 04


-- SELECT * FROM #curTab02



SELECT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		
FROM HYO00402.CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curTab02 B
		ON B.cCodSbs = A.CCODSBS
ORDER BY A.CCODSBS 


CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)


SELECT DISTINCT A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		
FROM #curSBS00 A


CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)


SELECT  CCODSBS, CMESPRO, NCANENT, CCLAFIN ,	
		Calificacion = CASE CCLAFIN 
							WHEN 0 THEN 'NORMAL'					
							WHEN 1 THEN 'CPP'
							WHEN 2 THEN 'DEFICIENTE'
							WHEN 3 THEN 'DUDOSO'
							WHEN 4 THEN 'PERDIDA'
							WHEN 8 THEN 'NORMAL'
							ELSE 'NO REGISTRA' END 											 				
INTO #curSBS02
FROM #curSBS01


CREATE NONCLUSTERED INDEX #curSBS02_CCODSBS_IXN ON #curSBS02 (CCODSBS)


-- 05 

SELECT  A.* , 
		B.NCANENT , B.CCLAFIN , B.Calificacion
FROM #curTab02 A
	LEFT JOIN #curSBS02 B
		ON B.CCODSBS = A.cCodSbs
ORDER BY A.Anio , A.Mes


/*
	DROP TABLE #curTab01
	DROP TABLE #curTab02
	DROP TABLE #curSBS01
	DROP TABLE #curSBS02
	DROP TABLE #curSBS00

*/