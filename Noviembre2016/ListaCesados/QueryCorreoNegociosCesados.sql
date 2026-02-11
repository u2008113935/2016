

SELECT  
		O.cCodOficin , ZON.nCodZona ,
		Zona = ZON.cAbrZona, -- P.cCodOficin, 
		Oficina = O.cDesOficin, cCodUsuWin = 'CMACHYO\' + AA.cCodUsuWin,
		P.cCodPerson, P.cNomPerson, NroDocumento = P.cNumDocIde,  -- P.cCodAreaCmac, 
		Email = CO.cCorreoEle, 
		R.cDesAreaCmac,  --P.cCodGruPer,
		-- B.cCodGruPer, 
		UltimoCargo		= B.cDesCarPer , --Nivel = ISNULL(D.cDesClaSub,'NO INDICA'),
		--FecIng	= LEFT(CAST(P.dFecIngIns AS DATE),10), 		
		EstadoLaboral	= CASE P.cCodEstPer
							WHEN 'C' THEN 'CESADO'
							WHEN 'A' THEN 'VIGENTE'
							ELSE 'NO INDICA'
						  END		
		,R.cCodAreaCmac, B.cCodGruPer, P.cDesCese, FecCes = ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),'')
		--MesesLaborados  = DATEDIFF(MONTH,P.dFecIngIns,GETDATE())
FROM [sipmpersonal] P			
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = P.cCodAreaCmac AND R.lConEstado = 1
	INNER JOIN SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN [SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	AND C.cCodPeriodo = '2016/09'
			AND C.cCodSituac = 'A'										
	LEFT JOIN [SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	9
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin and O.lConEstado = '1'			
	LEFT JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	LEFT JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	--INNER JOIN SOFCMACHYO_DIARIO_NOCHE.DBO.GENTCorreoUsu CO
	INNER JOIN GENTCorreoUsu CO
		ON CO.cCodUsuari = P.cCodPerson	
	LEFT JOIN ADMMUSUARIO AA
		ON AA.cCodUsuAdm = P.cCodPerson
WHERE P.dFecCesIns IS NOT NULL	
		--AND R.cCodAreaCmac IN ('ADM')
		--AND B.cCodGruPer IN ('ADM')		
		--AND
		--P.cNomPerson LIKE '%PANTOJA%LUIS%'
		--AND B.cDesCarPer LIKE '%tasador%'
		--AND P.cCodOficin = '117'
		--AND ZON.nCodZona = 2
		AND P.cDesCese LIKE '%despido%'
ORDER BY  ZON.cDesZona, P.cCodOficin --, R.cCodAreaCmac

-- (1,250 row(s) affected)

/*

SELECT  *
FROM [sipmpersonal] P
WHERE P.cNomPerson LIKE '%Sernaque%'                                                                          

*/

/*
	SELECT * FROM [GENTOficinas] O  
	WHERE O.lConEstado = '1'	
		AND O.cDesOficin LIKE '%piura%' 
		
 
	
	SELECT * 
	FROM SIPTAreaCmac
	WHERE lConEstado = 1
		AND cCodAreaCmac IN ('ACR','ADM','DNN','SGN')


	SELECT cCodAreaCmac, cDesAreaCmac
	FROM SIPTAreaCmac
	WHERE lConEstado = 1
	GROUP BY cCodAreaCmac, cDesAreaCmac
	ORDER BY cDesAreaCmac


	SELECT * FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTCARGOPER B
	WHERE B.cCodGruPer NOT IN ('PRA','OOO','034','032','028')
	

	SELECT 
	FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P
	WHERE 

	SELECT TOP 1 * FROM SIPMPersonal
	SELECT * FROM SIPTAreaCmac WHERE lConEstado = 1
	SELECT * FROM SIPTCapCarOrg
	SELECT * FROM SOFCMACHYO_DIARIO_NOCHE.DBO.GENTCorreoUsu 								

*/