

SELECT  
		O.cCodOficin , ZON.nCodZona ,
		Zona = ZON.cAbrZona, -- P.cCodOficin, 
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
FROM [sipmpersonal] P			
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = P.cCodAreaCmac AND R.lConEstado = 1
	INNER JOIN SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	AND C.cCodPeriodo = '2016/09'
			AND C.cCodSituac = 'A'										
	LEFT JOIN SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	8
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	--INNER JOIN SOFCMACHYO_DIARIO_NOCHE.DBO.GENTCorreoUsu CO
	INNER JOIN GENTCorreoUsu CO
		ON CO.cCodUsuari = P.cCodPerson	
WHERE P.dFecCesIns IS NULL	
		--AND R.cCodAreaCmac IN ('ADM')
		--AND B.cCodGruPer IN ('ADM')		
		--AND P.cNomPerson LIKE '%quispe%arroyo%lucy%'
		--AND B.cDesCarPer LIKE '%tasador%'
		--AND O.cCodOficin = '009'
		--AND ZON.nCodZona = 2
		AND P.cCodPerson IN (
'CFERNA',
'DAMARO',
'DGRIJA',
'GVASQU',
'JHUAMO',
'LPRADO',
'LVICUN',
'NMEZAP',
'PMARTI',
'TTORRE',
'YESPIN'
		)

ORDER BY  ZON.cDesZona, P.cCodOficin --, R.cCodAreaCmac

-- (1,250 row(s) affected)

/*

PAUCAR/RIVAS,DAYSI ROSY                                                                                                 
PALACIOS/VILCHEZ,REY ULISES                                                                                             
MAYTA/HUAMÁN,NILDA VICTORIA                                                                                             
ZAMBRANO/HOSPINA,GISELA SAYDA                                                                                           

*/

/*
	SELECT * FROM [GENTOficinas] O  
	WHERE O.lConEstado = '1'	
		AND O.cDesOficin LIKE '%JAUJA%' 
		--AND O.cDesOficin LIKE '%CHILCA%' 
 
	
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