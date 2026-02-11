SELECT  --A.cCodAsesor, 
		P.cCodPerson, --A.cNombreAsesor, 
		P.cNomPerson, --A.cCodOfi,
		--P.cCodOficin, 
		AgenciaFinal = P.cCodOficin + ' - ' + O.cDesOficin,
		Nivel = ISNULL(D.cDesClaSub,'NO INDICA'),
		UltimoCargo		= B.cDesCarPer, 
		FecIng			= LEFT(CAST(P.dFecIngIns AS DATE),10), 
		FecCes			= ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),''),		
		EstadoLaboral	= CASE P.cCodEstPer
							WHEN 'C' THEN 'CESADO'
							WHEN 'A' THEN 'VIGENTE'
							ELSE 'NO INDICA'
						  END,		
		--MesesLaborados  = DATEDIFF(MONTH,P.dFecIngIns,GETDATE()),
		FechaInicio = LEFT(CAST(R.dIniAscRot AS DATE),10), 
		FechaFin = ISNULL(LEFT(CAST(R.dFinAscRot AS DATE),10),''),
		--R.cCodOficin, --, R.cCodOfiOri
		AgenciaOrigen = R.cCodOficin + ' - ' + OO.cDesOficin
FROM ASESOR A
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P		
		ON P.cCodPerson COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodAsesor
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	AND C.cCodPeriodo = '2015/12'
			AND C.cCodSituac = 'A'										
	LEFT JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	8									
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.SIPDAscRotPer R
		ON R.cCodPerson COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodAsesor
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin and O.lConEstado = '1'				
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GENTOficinas] OO 
		ON OO.cCodOficin = P.cCodOficin and OO.lConEstado = '1'				
--WHERE	LEFT(CAST(R.dIniAscRot AS DATE),4) >= '2014'
		--AND LEFT(CAST(R.dFinAscRot AS DATE),4) <= '2015'
ORDER BY A.cCodAsesor, R.dIniAscRot

--263

/*
	
	23 de diciembre del 2014 y la agencia actual.

SELECT *
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.SIPDAscRotPer
WHERE cCodPerson = 'AOLIVE'

SELECT * 
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P		
WHERE cCodPerson = 'AOLIVE'

*/ 
