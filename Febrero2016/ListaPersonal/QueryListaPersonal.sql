SELECT	P.cCodPerson, P.cNomPerson, NroDocumento = P.cNumDocIde, Profesion = P.cDesProfes,
		P.cCodGruPer, D.cCodNivel, D.cCodSubNiv, D.cCodClaSub,
		Categoria = ISNULL(D.cDesClaSub,'NO INDICA'),
		UltimoCargo		= B.cDesCarPer, 
		FechaIngreso	= LEFT(CAST(P.dFecIngIns AS DATE),10), 
		--FecCes			= ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),''),		
		EstadoLaboral	= CASE P.cCodEstPer
							WHEN 'C' THEN 'CESADO'
							WHEN 'A' THEN 'VIGENTE'
							ELSE 'NO INDICA'
						  END,		
		MesesLaborados  = DATEDIFF(MONTH,P.dFecIngIns,GETDATE()),
		P.cCodOficin, Oficina = P.cCodOficin + ' - ' + O.cDesOficin, ZON.cAbrZona,
		FechaNacim = LEFT(CAST(P.dFecNacPer AS DATE),10),
		Edad = DATEDIFF(YEAR,P.dFecNacPer,GETDATE()) , P.cCodEstCiv,
		EstadoCivil = X.cDesEstCiv
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P			
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	AND C.cCodPeriodo = '2015/12'
			AND C.cCodSituac = 'A'										
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	8	
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.GENTEstCivil X
		ON X.cCodEstCiv = P.cCodEstCiv
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin and O.lConEstado = '1'			
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
WHERE   --P.cCodPerson = 'MBERRO' AND
		P.cCodGruPer IN ('013','057', 'ADM')
		AND LEFT(CAST(P.dFecCesIns AS DATE),10) IS NULL
ORDER BY P.cCodPerson
-- 1,104

/*
	SELECT * FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P			
	WHERE cNomPerson LIKE '%VEGA%SUSA%'

*/