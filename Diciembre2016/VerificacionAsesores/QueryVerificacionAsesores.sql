
/*
	
	Cynthia Victoria Marcos Orellana  
	Fiorella Castagnetto Lemos 

*/

/*

SELECT  *
FROM [sipmpersonal] 
WHERE cNomPerson LIKE '%Marcos%Orellana%Cynthia%'	-- CMARCO

SELECT  *
FROM [sipmpersonal] 
WHERE  cNomPerson LIKE '%Castagnetto%Fiorella%'		-- ICASTA

*/

----------------------------------------------------------------------------------------	
		
SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
			SELECT nTipCamFij
			FROM GENTTipCambio
			WHERE left(cast(dFecTipCam as date),10) ='2016-12-01'				
				  )

SELECT 	Anio= year(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE) , NombreMes =DATENAME(month, CRE.DFECDESCRE) ,											
		CRE.cCodCtaCre ,CLI.cCodCliente AS 'CodigoCliente' ,CRE.cCodSolCre	,CRE.cCodTipCre , CRE.cCodProduc , 
		CRE.cCodSubPro,
		Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				 END, 		 
		MontoDesembolsoenSoles = 
				CASE cre.cCodTipMon
					WHEN '1' THEN CRE.nMonCapDes
					WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
				END,						
		nSaldoCapi = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
									THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
										* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END),
		nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END),
		nSaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)	,
		TEM = CRE.nTasintCom , PlazoCuotaEnDias = CRE.nNumDiaApr , CuotasAprobadas = CRE.nNumCuoApr ,
		DiasGracia = CRE.nNumDiaGra , PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra) ,					
		CRE.cEstCreCon , DiasdeMora = CRE.nDiaAtrCre , FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10) , 										
		CodigoAsesor = CRE.cCodUsuAna , CRE.cCodDesCre , CRE.cCodOficin
			
--INTO #curTab01		-- DROP TABLE #curTab01						

FROM [KPYMCRECONVEN] CRE (NOLOCK)
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre											
WHERE	CRE.cEstCreCon IN ('F','H') 
		AND CRE.cCodUsuAna IN ('CMARCO', 'ICASTA')
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)

--	CMARCO	- MARCOS/ORELLANA,CYNTHIA VICTORIA
--  ICASTA	- CASTAGNETTO/LEMOS,FIORELLA