
/*
		 SP_HELPTEXT KPY_ObtCodCliPer_SP
		 SP_HELPTEXT CLI_RetFueIngDep_sp 
*/
 
 SELECT	nNumEmpDep = ISNULL(SUC.nNumEmp,0),
			nNumSucEmpDep = ISNULL(SUC.nNumSucEmp,0),
			cNomEmpDep = ISNULL(EMP.cDesRasSoc,DFIN.cNomEmp),
			cCodClaPerDep = ISNULL(EMP.cCodClaPer,'3'),
			cNomSucEmp = ISNULL(SUC.cNomSucEmp,''),
			cCodEmpDep = DFIN.cCodEmpleador,
			cCodCliente = DFIN.cCodCliente,
			cTipDocEmpDep =	CASE
								WHEN EMP.nNumEmp IS NULL THEN DFIN.cCodTipDocEmp
								ELSE	CASE
											WHEN  EMP.cCodClaPer = '1' THEN EMP.cCodTipDocId
											ELSE EMP.cCodTipDocTr
										END
							END,
			cNroDocEmpDep = CASE
								WHEN EMP.nNumEmp IS NULL THEN DFIN.cNroDocEmp
								ELSE	CASE
											WHEN  EMP.cCodClaPer = '1' THEN EMP.cNroDocIde
											ELSE EMP.cNroDocTri
										END
							END,
			cCodSecEcoEmpDep = DFIN.cCodSecEco,
			cCodRelLabEmpDep = DFIN.cCodRelLab,    
			cCodConLabEmpDep = DFIN.cCodConLab,    
			dFecVenConEmpDep = DFIN.dFecVenCont,
			cCodActEmpDep = DFIN.cCodActivi,
			dFecRegFinEmpDep = DFIN.dFecRegFin,
			cNroEmpEmpDep = DFIN.cNroEmplea,
			cNroEmpMasF = DFIN.cNroEmpMasF,
			cNroEmpMasNF = DFIN.cNroEmpMasNF,    
			cNroEmpFemF = DFIN.cNroEmpFemF,    
			cNroEmpFemNF = DFIN.cNroEmpFemNF,     
			cCodConDom = '',    
			cAnoUbiDomEmpDep = DFIN.cAnoIniFin,    
			cCodPaisEmpDep = ISNULL(EMP.cCodPais,DFIN.cCodPais), 
			cCodDepartEmpDep = ISNULL(ISNULL(SUC.cCodDepart,EMP.cCodDepart), DFIN.cCodDepart),  
			cCodProvinEmpDep = ISNULL(ISNULL(SUC.cCodProvin,EMP.cCodProvin),DFIN.cCodProvin),    
			cCodDistriEmpDep = ISNULL(ISNULL(SUC.cCodDistri,EMP.cCodDistri),DFIN.cCodDistri),    
			cCodZonGeoEmpDep = ISNULL(ISNULL(SUC.cCodZona,EMP.cCodZona),DFIN.cCodZona),    
			cDirEmpEmpDep = ISNULL(ISNULL(SUC.cDirDomSuc,EMP.cDirEmpres),DFIN.cDirEmp),    
			cCodTipViaEmpDep = ISNULL(ISNULL(SUC.cCodTipVia,EMP.cCodTipVia),DFIN.cCodTipVia),
			cCodViaAccEmpDep =  ISNULL(ISNULL(SUC.cCodViaAcc,EMP.cCodViaAcc),DFIN.cCodViaAcc),
			cDirCliNumEmpDep = ISNULL(ISNULL(SUC.cDirCliNum,EMP.cDirCliNum),DFIN.cDirCliNum),    
			cDirCliIntEmpDep = ISNULL(ISNULL(SUC.cDirCliInt,EMP.cDirCliInt),DFIN.cDirCliInt),    
			cDirCliMzEmpDep = ISNULL(ISNULL(SUC.cDirCliMz,EMP.cDirCliMz),DFIN.cDirCliMz),    
			cDirCliLtEmpDep = ISNULL(ISNULL(SUC.cDirCliLt,EMP.cDirCliLt),DFIN.cDirCliLt),    
			cDirCliSctEmpDep = ISNULL(ISNULL(SUC.cDirCliSct,EMP.cDirCliSct),DFIN.cDirCliSct),    
			cDirCliDptEmpDep = ISNULL(ISNULL(SUC.cDirCliDpt,EMP.cDirCliDpt),DFIN.cDirCliDpt),    
			cDirCliBlkEmpDep = ISNULL(ISNULL(SUC.cDirCliBlk,EMP.cDirCliBlk),DFIN.cDirCliBlk),    
			cDirCliRefEmpDep = ISNULL(ISNULL(SUC.cDirCliRef,EMP.cDirCliRef),DFIN.cDirCliRef),    
			cNroTelDomEmpDep = ISNULL(ISNULL(SUC.cNumTelSuc,EMP.cNroTelEmp),DFIN.cNroTelEmp), 
			cAnxTelDomEmpDep = ISNULL(ISNULL(SUC.cNroAnxTelSuc,EMP.cNroAnxTel),DFIN.cNroAnxTel), 
			cCodFueIng = DFIN.cCodFueIng,
			nMonIngNetEmpDep = DFIN.nMonIngNet,    
			lCheckEmpDep = 1,
			cDirCliUcvEmpDep = ISNULL(ISNULL(SUC.cDirCliUcv,EMP.cDirCliUcv),DFIN.cDirCliUcv),  
			cDirCliZonEmpDep = ISNULL(ISNULL(SUC.cDirCliZon,EMP.cDirCliZon),DFIN.cDirCliZon)
INTO #curTab01
FROM CMACHYOCLI_MANIANA.DBO.CLIDFueIngreso DFIN
	LEFT JOIN CMACHYOCLI_MANIANA.DBO.CLIMEmpEmplea EMP
		ON DFIN.nNumEmp = EMP.nNumEmp
	LEFT JOIN CMACHYOCLI_MANIANA.DBO.CLIDSucEmpEmp SUC 
		ON DFIN.nNumEmp = SUC.nNumEmp
			AND	DFIN.nNumSucEmp = SUC.nNumSucEmp
			AND EMP.lconEstado = 1
			AND SUC.lEstReg = 1
WHERE   --DFIN.cCodCliente = '107012504683' -- @cCodCliente
		(EMP.cDesRasSoc LIKE '%Mi%banco%' OR EMP.cDesRasSoc LIKE '%CAJA%arequipa%' OR EMP.cDesRasSoc LIKE '%confianza%'
			OR EMP.cDesRasSoc LIKE '%CAJA%PIURA%')
		AND DFIN.cCodTipFin = 'D'


/*

SELECT * FROM CMACHYOCLI_MANIANA.DBO.CLIMEmpEmplea
WHERE cDesRasSoc LIKE '%CAJA%arequipa%'

*/


SELECT A.cNroDocEmpDep, A.cNomEmpDep, A.cNomSucEmp, A.cCodCliente, A.nMonIngNetEmpDep,
		NroDocumento =  ISNULL(C.cNroDocIde,C.cNroDocTri), NombreCliente = C.cNomCliente		
FROM #curTab01 A
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = A.cCodCliente
--WHERE C.cNomCliente LIKE '%EILYN%'
ORDER BY cCodCliente

-- DROP TABLE #curTab01
