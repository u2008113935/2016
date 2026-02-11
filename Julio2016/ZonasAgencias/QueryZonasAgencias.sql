

SELECT  SP.cCodOficin, 	Oficina = O.cDesOficin	, ZON.nCodZona , Zona = ZON.cAbrZona, 
		CodigoAsesor = SP.cCodPerson, NombreAsesor =	SP.cNomPerson ,	R.cDesAreaCmac,  Cargo = B.cDesCarPer , 
		Categoria = ISNULL(DD.cDesClaSub,'') , R.cCodAreaCmac, B.cCodGruPer
-- SELECT TOP 5 *
FROM [sipmpersonal] SP 		
	INNER JOIN SIPTAreaCmac R 
		ON R.cCodAreaCmac = SP.cCodAreaCmac AND R.lConEstado = 1
	INNER JOIN SIPTCARGOPER B 
		ON B.cCodGruPer = SP.cCodGruPer AND B.lConEstado = 1
	LEFT JOIN [SIPDIncAsiPon] C  
		ON C.cCodPerson = SP.cCodPerson	AND C.cCodPeriodo = '2016/07'
			AND C.cCodSituac = 'A'	
	LEFT JOIN [SIPTClaSubNiv] DD 							
		ON	DD.cCodNivel = C.cCodNivel AND DD.cCodSubNiv = C.cCodSubNiv 
			AND DD.cCodClaSub = C.cCodClaSub AND DD.lConEstado = 1 
			AND DD.nCodPAPApr	=	8
	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = SP.cCodOficin AND O.lConEstado = '1'				

	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	

WHERE SP.dFecCesIns IS NULL
	AND B.cCodGruPer = 'ADM'
	-- AND SP.cNomPerson  LIKE '%AGUIRRE%ELIZABE%'
ORDER BY ZON.nCodZona, O.cCodOficin



/*

SELECT TOP 5 *
FROM [sipmpersonal] 
WHERE cNomPerson LIKE '%TEOBALDO%'


SELECT *
FROM [Gentofizonas] GOZ
WHERE GOZ.lEstZonOfi = 1


SELECT *
FROM [GentZonas] ZON

INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	

*/