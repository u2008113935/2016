
SELECT P.cCodPerson, P.cNomPerson, DescripcionCargo = ISNULL(B.cDesCarPer,'SIN CARGO'), P.cCodOficin, Oficina = O.cDesOficin 
FROM [sipmpersonal] P 
	LEFT JOIN  SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer	
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin and O.lConEstado = '1'	
WHERE B.cCodGruPer = 'OOO'
	AND dFecCesIns IS NOT NULL

/*
WHERE P.cCodPerson IN 
(
'ACCASO',
'ALEIVA',
'APOMAR',
'AYUPAN',
'EQUISF',
'HHUALL',
'JROMER',
'KCAROE',
'KPECHO',
'MAQUIN',
'MMANDA',
'SVILLA',
'TCLARO'
)
*/

SELECT TOP 5 * FROM SIPTCARGOPER B
WHERE cDesCarPer LIKE '%ASISTEN%OPERACIONES%'
