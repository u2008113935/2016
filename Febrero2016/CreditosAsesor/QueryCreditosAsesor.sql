SELECT  A.cCodCred, --C.cCodCtaCre, 
		CodAsesorActual = cCodUsuAna,  
		NombreAsesorActual = P.cNomPerson, 	Oficina = O.cDesOficin,										
		Zona = ZON.cDesZona
FROM CreditosAsesores A
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.KPYMCRECONVEN C 	
		ON C.cCodCtaCre COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodCred
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GENTOficinas] O 
		ON O.cCodOficin = C.cCodOficin and O.lConEstado = '1'			
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN HYO00402.SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P 
		ON P.cCodPerson = C.cCodUsuAna	
ORDER BY A.cCodCred


-- DROP TABLE CreditosAsesores