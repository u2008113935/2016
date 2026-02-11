
USE SGN --SOFCMACHYO_201512
GO
IF EXISTS (SELECT * FROM dbo.sysObjects WHERE id = object_id(N'[dbo].[KPY_ListSegClie_SP]')
      AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
      DROP PROCEDURE [dbo].[KPY_ListSegClie_SP]
GO
/* ************************************************************************************************
* Copyright © 2015 CMAC Huancayo -. All rights reserved 
*
* Objetivo				:	REPORTE DE SEGMENTACION DE CLIENTES PARA EQUIFAX.													
*
* Escrito por			:	PEÑA GARCIA Guillermo Eduardo - SGN     
* Email/Movil/Phone		:   gpenag@cajahuancayo.com.pe - 964733868     
*
* Fecha creación		:	2016/02/16
*
* Sistema / Modulo		:	APLICATIVOS WEB / REPORTING SERVICES
*
* Modificaciones:
*	Fecha			Responsable		Descripción del cambio
*
* Sintaxis de ejemplo:
*
*	EXEC KPY_ListSegClie_SP
*
**************************************************************************************************/	

CREATE PROCEDURE KPY_ListSegClie_SP	
AS
BEGIN
SET NOCOUNT ON	


SELECT 
	Cliente = B.CCODCLIENTE ,TipoPersona = CP.CdesCorta, 	
	TipoDocumento =
		CASE C.cCodClaPer					
			WHEN '1' THEN 'DNI'
			WHEN '2' THEN 'RUC'
			WHEN '3' THEN 'RUC'
			WHEN '4' THEN 'RUC'
			WHEN '5' THEN 'RUC'
			WHEN '6' THEN 'RUC'
			ELSE 'NO INDICADO'
		END, 					
	NroDoc = ISNULL(C.cNroDocIde,C.cNroDocTri),	
	DireccDomicilio = RTRIM(LTRIM(DC.cDirCliente)),						
	DIS1.cNomDistri AS 'Distrito',		 					 			
	PRO1.cNomProvin AS 'Provincia', 			
	DEP1.cNomDepart AS 'Departamento',	
	CodUbigeoINEI = '' , CantCredito = COUNT(A.CCODCTACRE) ,			
	CredMicroempresa = 
		CASE WHEN A.cCodTipCre = '02' THEN COUNT(A.CCODCTACRE) ELSE  0 END,
	CredConsumo = 
		CASE WHEN A.cCodTipCre = '03' THEN COUNT(A.CCODCTACRE) ELSE 0 END,
	CredHipotecarios = 
		CASE WHEN A.cCodTipCre = '04' THEN COUNT(A.CCODCTACRE) ELSE 0 END,
	CredEmpSistFinanciera =
		CASE WHEN A.cCodTipCre = '09' THEN COUNT(A.CCODCTACRE) ELSE 0 END,
	CredGrandesEmpresa =
		CASE WHEN A.cCodTipCre = '11' THEN COUNT(A.CCODCTACRE) ELSE 0 END,
	CredMedianasEmpresas =
		CASE WHEN A.cCodTipCre = '12' THEN COUNT(A.CCODCTACRE) ELSE 0 END,
	CredPequeniaEmpresas = 
		CASE WHEN A.cCodTipCre = '13' THEN COUNT(A.CCODCTACRE) ELSE 0 END
INTO curEquifax01			
FROM [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.KPYMCRECONVEN  A							
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GENMCRECLI] B 
		ON A.CCODCTACRE = B.CCODCTACRE
	LEFT JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMCLIENTES] C 				
		ON C.cCodCliente = B.CCODCLIENTE					
	LEFT JOIN [HYO00409\HISTORICO].CMACHYOCLI.dbo.[CLIMDirecc] DC				
		ON DC.cCodCliente = B.CCODCLIENTE AND DC.bDirPredet = '1'
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GenTDepartame] DEP1
		ON DEP1.cCodDepart = DC.cCodDepart
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GentProvincia] PRO1
		ON pro1.cCodProvin = DC.cCodProvin AND pro1.cCodDepart = DC.cCodDepart
	INNER JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.[GentDistrito] DIS1
		ON dis1.cCodDistri = DC.cCodDistri AND dis1.cCodProvin = DC.cCodProvin 
			AND dis1.cCodDepart = DC.cCodDepart	
	LEFT JOIN [HYO00409\HISTORICO].SOFCMACHYO_201607.dbo.GENTClaPersona CP
		ON CP.cCodClaPer = C.cCodClaPer
WHERE A.cEstCreCon IN ('F','H') 
GROUP BY B.CCODCLIENTE, C.cCodClaPer,C.cNroDocIde,cNroDocTri,	
		DC.cDirCliente, DEP1.cNomDepart,PRO1.cNomProvin,DIS1.cNomDistri, A.cCodTipCre
		,CP.CdesCorta



SELECT
	Cliente,TipoPersona,TipoDocumento,NroDoc,
	DireccDomicilio = DireccDomicilio, Distrito,Provincia ,Departamento, CodUbigeoINEI, 
	CantCredito = sum(CantCredito) ,CredMicroempresa = sum(CredMicroempresa),
	CredConsumo = sum(CredConsumo) ,CredHipotecarios = sum(CredHipotecarios),
	CredEmpSistFinanciera = sum(CredEmpSistFinanciera) , CredGrandesEmpresa = sum(CredGrandesEmpresa),
	CredMedianasEmpresas = sum (CredMedianasEmpresas) , CredPequeniaEmpresas = sum(CredPequeniaEmpresas)
INTO curEquifax02
FROM curEquifax01				
GROUP BY Cliente,TipoPersona,TipoDocumento,NroDoc,DireccDomicilio,Distrito,Provincia,
		 Departamento,CodUbigeoINEI		
		
		
		/*
		Select 			
			DireccDomicilio = len(DireccDomicilio) 									
		From #tab02
		Order By len(DireccDomicilio) desc
		*/

SELECT 
	Cliente,TipoPersona,TipoDocumento,NroDoc,
	DireccDomicilio = LEFT(CAST(DireccDomicilio AS VARCHAR(115)),115),  Distrito, Provincia ,Departamento,
	CodUbigeoINEI ,CantCredito  ,CredMicroempresa ,CredConsumo 	,CredHipotecarios 	,CredEmpSistFinanciera,
	CredGrandesEmpresa ,CredMedianasEmpresas ,CredPequeniaEmpresas			
INTO curEquifax03
From curEquifax02
		

		
		/*
		Select Cliente, count(Cliente)
		From #tab03
		Group By Cliente 
		Having count(Cliente) > 1
		*/

		--Select len(Cliente) from #tab03
		
ALTER TABLE curEquifax03
ADD Sec INT

		--Select * from #tab03
		
		----------------------------------------------------------------------
CREATE NONCLUSTERED INDEX curEquifax03_Cliente_IXN ON curEquifax03(Cliente)			

		---------------------------------------------------------------------
		
DECLARE @client CHAR(12) , @sec INT
SET @sec = 0
						
DECLARE cSecu CURSOR FOR
					
SELECT Cliente FROM curEquifax03 ORDER BY CantCredito DESC

OPEN cSecu
FETCH cSecu INTO @client
WHILE (@@FETCH_STATUS=0)
BEGIN							  								

SET @sec = @sec + 1			

UPDATE curEquifax03
SET Sec = @sec
WHERE Cliente = @client
			
FETCH cSecu INTO @client
END
CLOSE cSecu
DEALLOCATE cSecu

-------------------------------------------------------------------

SELECT * FROM curEquifax03 ORDER BY sec

/*

	Select * 
	from #tab03 
	where sec >= 200000 and sec <= 200188
	order by sec

*/
	
	DROP TABLE curEquifax01
	DROP TABLE curEquifax02
	DROP TABLE curEquifax03

END

