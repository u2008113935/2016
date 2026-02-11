
SELECT  Zona = ZON.cDesZona, -- P.cCodOficin, 
		Oficina = O.cDesOficin, P.cCodPerson, P.cNomPerson, NroDocumento = P.cNumDocIde,  -- P.cCodAreaCmac, 
		Email = CO.cCorreoEle, 
		R.cDesAreaCmac,  --P.cCodGruPer,
		-- B.cCodGruPer, 
		UltimoCargo		= B.cDesCarPer , --Nivel = ISNULL(D.cDesClaSub,'NO INDICA'),
		--FecIng	= LEFT(CAST(P.dFecIngIns AS DATE),10), 
		--FecCes			= ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),''),		
		EstadoLaboral	= CASE P.cCodEstPer
							WHEN 'C' THEN 'CESADO'
							WHEN 'A' THEN 'VIGENTE'
							ELSE 'NO INDICA'
						  END		
		,R.cCodAreaCmac, B.cCodGruPer
		--MesesLaborados  = DATEDIFF(MONTH,P.dFecIngIns,GETDATE())
FROM [HYO00402].SOFCMACHYO_DIARIO_TARDE.DBO.[sipmpersonal] P			
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_TARDE.DBO.SIPTAreaCmac R
		ON R.cCodAreaCmac = P.cCodAreaCmac
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_TARDE.DBO.SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_TARDE.DBO.[SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	AND C.cCodPeriodo = '2016/04'
			AND C.cCodSituac = 'A'										
	LEFT JOIN [HYO00402].SOFCMACHYO_DIARIO_TARDE.DBO.[SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	8
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_TARDE.DBO.[GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_TARDE.DBO.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_TARDE.DBO.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_NOCHE.DBO.GENTCorreoUsu CO
		ON CO.cCodUsuari = P.cCodPerson	
WHERE P.dFecCesIns IS NULL	AND R.cCodAreaCmac IN ('ACR','ADM','DNN','SGN')
		AND B.cCodGruPer NOT IN ('PRA','OOO','034','032','028')		
		--AND P.cNomPerson LIKE '%MARTINEZ%IBARRA%'	
		AND R.cCodAreaCmac = 'ADM'	
		AND B.cCodGruPer = 'ADM'	
		--AND O.cDesOficin LIKE '%MIRAFLORE%'		
ORDER BY  ZON.cDesZona, P.cCodOficin --, R.cCodAreaCmac

-- (1,142 row(s) affected)

/*
	SELECT TOP 1 * FROM SIPMPersonal
	SELECT * FROM SIPTAreaCmac WHERE lConEstado = 1
	SELECT * FROM SIPTCapCarOrg
	SELECT * FROM SOFCMACHYO_DIARIO_NOCHE.DBO.GENTCorreoUsu 								
*/