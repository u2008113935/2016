
/*
	Zona: 
	Monto de Crédito Desembolsado, Modalidad de crédito, Sub producto, Fecha de Desembolso, TEA, 
	Tasa de tarifario o especial?, Nro de cuotas pagadas, Nro de excepciones, Sector Económico, Nivel de aprobación del crédito,
	Destino del Crédito, Garantía: Tipo de garantía, Cuenta con conyuge, Cuenta con fiador: cuantos?, Moneda, Saldo convertido a soles,
	Fuente de Ingreso: Dependiente o Independiente, tiene honorarios, boletas de pago, entre otros
	Giro de negocio en caso de ser empresarial

*/


SET LANGUAGE spanish;
		

DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-07-01')	


SELECT  W.* 
		,ActEcon = ISNULL(SE.cDesSecEco,'No Registra')
		,Credito = T.cDesTipCre, ProductoCredito = T.cDesProCre, SubProductoCredito = T.cDesSubCre
		,ModalidadCredito = ISNULL(M.cDesModCre,'NO REGISTRA'), OperacionSolicitada = ISNULL(N.cDesMotSol,'NO REGISTRA')
		,MontoDesembolso = A.nMonCapDes
		,TipoMoneda = CASE A.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END 
		,TipoCambio = @nTipCambio
		,MontoDesembolsoSoles =	CASE A.cCodTipMon
									WHEN '1' THEN A.nMonCapDes
									WHEN '2' THEN @nTipCambio * A.nMonCapDes
									END		
		,FechaDesemb =	LEFT(CAST(A.dFecDesCre AS DATE),10)  
		,SaldoCapital = (CASE WHEN A.cEstCreCon IN ('F', 'H')
						THEN (A.nMonCapDes - A.nMonCapPag) 
							* CASE WHEN A.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)	
		,TipoTasa =
		CASE A.cTipTasCom
			WHEN 'TM' THEN 'ESPECIAL MAYOR'
			WHEN 'TT' THEN 'DE TABLA'
			WHEN 'TM' THEN 'DE ADMINISTRAC'
			WHEN 'TJ' THEN 'DE JEFATURA'
			WHEN 'TG' THEN 'DE GERENCIA'
			WHEN 'ES' THEN 'GER OPE/FINAN'
			ELSE A.cTipTasCom 
		END
		,TEM = A.nTasintCom, CuotasAprobadas	= A.nNumCuoApr
		,DiasdeMora = A.nDiaAtrCre, PlazoInicial = A.nNumDiaApr, DiasGracia = A.nNumDiaGra 
		,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')
		,EstadoCredito =
		 CASE A.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
			ELSE D.cDesConCre
		 END	
		,FuenteIngreso = ISNULL(FI.cNomEmp,'')
		,TipoFuenteIng = 
					CASE FI.cCodTipFIn
						WHEN 'D' THEN 'DEPENDIENTE'
						WHEN 'I' THEN 'INDEPENDIENTE'
					   ELSE 'NO REGISTRA' 
					END					
		,CIUU = ISNULL(C.cCodCiiu,'9999')
		,DetalleCIUU = ISNULL(L.cdesactivi,'OTRAS ACTIVIDADES NO ESPECIFICADAS')		

		,CodigoGarantia = AA.CCODGARCLI, CodigoGarante = AA.CCODCLIENTE, NombreGarante = DC.cNomCliente
		,TipoGarantia = AA.CCODTIPGAR, DescripcionTipoGarantia = CC.cdestipgar, A.cCodOficin	
		,A.cCodSolCre

INTO #Tab01		-- DROP TABLE #Tab01
FROM CastigosJunio2016 W
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.[KPYMCRECONVEN] A
		ON A.cCodCtaCre COLLATE SQL_Latin1_General_CP1_CI_AS = W.CuentaCredito
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.[GENMCRECLI] B 
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.[KPYTSUBTIPCRE] T
		ON T.cCodTipCre = A.cCodTipCre AND T.cCodProduc = A.cCodProduc 
			AND T.cCodSubPro = A.cCodSubPro AND T.lEstado = '1'	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.KPYMSOLICITUD So
		ON So.cCodSolCre = A.cCodSolCre

	

	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.KPYTModCredit M
		ON M.cCodModCre = So.cCodModCre AND M.lConEstado = 1
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.KPYTMotSolici N
		ON N.cCodMotSol = So.cCodMotSol AND N.lConEstado = 1
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.[KPYTConCredit] D
		ON D.cCondicCon = B.cCondicCon			 														
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.KPYTDesCreCon D2 
		ON D2.cCodDesCre = A.cCodDesCre		

	LEFT JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.CLIDFUEINGRESO FI
		ON FI.cCodCliente = C.cCodCliente AND FI.cCodFueIng = A.cCodFueIng

	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.gentsececon SE
		ON SE.cCodSecEco = C.cCodSecEco	
	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.GENTCodCiiu L
		ON L.ccodciiu	=	C.ccodciiu		
	

	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.KPYDGARLINCRE AA
		ON AA.cCodLinCre = B.cCodLinCre
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.GENDGARANTIA CC
		ON CC.CCODgarant = AA.CCODTIPGAR
	INNER JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] DC
		ON DC.cCodCliente = AA.CCODCLIENTE

ORDER BY W.Nro


CREATE NONCLUSTERED INDEX #tab01_CuentaCredito_IXN ON #tab01(CuentaCredito)


SELECT * FROM #Tab01 A		-- (3,377 row(s) affected)


SELECT  A.* , Agencia = O.cDesOficin	, Zona = ZON.cAbrZona
		,CodTipAct = ISNULL(TA.cCodTipAct,'SNN'), Nivel = ISNULL(TA.cDesTipAct,'SIN NIVEL')
FROM #Tab01 A
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.dbo.[GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	

	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.KPYDComAprCre BB
		ON BB.cCodSolCre = A.cCodSolCre
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.KPYTTipActa TA
		ON TA.cCodTipAct = BB.cCodTipAct AND TA.cCodOficin = A.cCodOficin AND TA.lConEstado = 1
ORDER BY A.Nro


-- (3,342 row(s) affected)

SELECT TOP 10 NCPA,*
FROM HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.DETSBS


/*
	,CodTipAct = ISNULL(TA.cCodTipAct,'SNN'), Nivel = ISNULL(TA.cDesTipAct,'SIN NIVEL')
	


	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.KPYDComAprCre BB
		ON BB.cCodSolCre = So.cCodSolCre
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.KPYTTipActa TA
		ON TA.cCodTipAct = BB.cCodTipAct AND TA.cCodOficin = O.cCodOficin AND TA.lConEstado = 1

*/

--SELECT *
--FROM HYO00402.SOFCMACHYO_DIARIO_MEDIODIA.DBO.KPYTTipActa
--WHERE lConEstado = 1