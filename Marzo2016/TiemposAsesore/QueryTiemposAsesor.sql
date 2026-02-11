SELECT TOP 10  
	A.cCodCtaCre, A.cCodSolCre, B.cCodCliente, A.cCodUsuAna, 
	FechaDesembolso= LEFT(CAST(A.dFecDesCre AS DATE),10),
	FechaSolicitud = LEFT(CAST(C.dFecSolCre AS DATE),10)  
FROM KPYMCREconven A
	INNER JOIN [GENMCRECLI] B
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN KPYMSolicitud C
		ON C.cCodSolCre		=	A.cCodSolCre
WHERE A.CESTCRECON IN ('F','H','I','G')	
	/*
	AND LEFT(CAST(A.dFecDesCre AS DATE),10) >= '2016-01-01'
	AND LEFT(CAST(A.dFecDesCre AS DATE),10) <= '2016-02-29'		
	*/ 
