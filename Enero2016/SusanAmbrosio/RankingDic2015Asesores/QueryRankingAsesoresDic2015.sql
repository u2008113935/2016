SELECT * FROM RankingDic2015Asesores 


SELECT * FROM RankingDic2015Asesores 

SELECT  
		A.ccodperiodo, A.ccodperson, A.cnomperson, TipoAsesor = ISNULL(D.cDesClaSub,'NO INDICA'),
		UIltimoCargo = 	B.cDesCarPer, A.ccodoficin,	Oficina = O.cDesOficin,	Zona = ZON.cDesZona,	
		ccodcomite = ISNULL(A.ccodcomite,''), A.nrescrenue, A.nressalcar, 
		nrestotmor = ISNULL(A.nrestotmor,''), A.nnotconoci,
		npuncrenue = ISNULL(A.npuncrenue,0), npunsalcar = ISNULL(A.npunsalcar,0), 
		npuntotmor = ISNULL(A.npuntotmor,0), npunconoci = ISNULL(A.npunconoci,0), 
		nnotparcia = ISNULL(A.nnotparcia,0), npremiocas = ISNULL(A.npremiocas,0),
		nnotafinal = ISNULL(A.nnotafinal,0), A.nposrnkgen, A.nposrnkofi, A.nsalcasmen, 
		A.dfecregist, A.ccodusureg, A.ccodestado, A.nsalvenjud, A.ccodnivana, 
		npunvenjud = ISNULL(A.npunvenjud,0), npunven830 = ISNULL(A.npunven830,0), 
		npunnumcli = ISNULL(A.npunnumcli,0), A.ccodtippon, A.nmorporana, 
		cfactorcn = ISNULL(A.cfactorcn,0), cfactorco = ISNULL(A.cfactorco,''), 
		cfactorsc = ISNULL(A.cfactorsc,0), cfactorvj = ISNULL(A.cfactorvj,0), 
		cfactorva = ISNULL(A.cfactorva,0)		
-- INTO #curListAsesor
FROM RankingDic2015Asesores A
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.[sipmpersonal] P		
		ON P.cCodPerson COLLATE SQL_Latin1_General_CP1_CI_AS = A.ccodperson
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.[SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	 AND C.cCodPeriodo = '2015/11'
			AND C.cCodSituac = 'A'										
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.[SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel AND D.cCodSubNiv = C.cCodSubNiv 
			AND D.cCodClaSub = C.cCodClaSub AND D.lConEstado = 1 
			AND D.nCodPAPApr	=	8									
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.GENTOficinas O
		ON O.cCodOficin COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodOficin
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.Gentofizonas GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201512.DBO.GentZonas ZON
		ON ZON.nCodZona = GOZ.nCodZona	
ORDER BY A.ccodperson

