

SELECT 								
		C.cCodCtaCre, 
		C.cCodUsuAna AS 'CodAsesorActual', NombreAsesor = P.cNomPerson ,  
		A.cCodUsuReg , NombreAprobador = SP.cNomPerson ,
		DesCorta = ISNULL(N.cDesCorta, 'SIN NIVEL') , DetalleTipoActa = ISNULL(N.cDesTipAct,'SIN NIVEL') 		 
--INTO #curTab01		-- DROP TABLE #curTab01						
FROM [KPYMCRECONVEN] C 
	INNER JOIN [sipmpersonal] P
		ON P.cCodPerson = C.cCodUsuAna	 	
	INNER JOIN kpydComaprCre A
		ON C.cCodSolCre =  A.cCodSolCre
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuReg	
	LEFT JOIN KPYTTipActa N
		ON N.cCodTipAct = A.cCodTipAct  AND N.cCodOficin = C.cCodOficin AND N.lConEstado = 1		 		
												
WHERE 
	--SP.cNomPerson LIKE '%POMA%JUAN%'
	C.cCodCtaCre IN (

'107025101003242722',
'107025101003482132',
'107037101002026784',
'107037101001937637',
'107045101000761371',
'107023101002003584'

) 		

