


/*

	SE SOLICITA LA DATA DE LOS CREDITOS VIGENTES A FINES DE SETIEMBRE INDICANDO LOS CAMPOS:
	CODIGO DEL CREDITO
	NOMBRES Y APELLIDOS DEL SUBPRESTATARIO
	DNI
	TIPO DE PROGRAMA (TECHO PROPIO, MI CONSTRUCCION, MI CASA MAS, MI VIVIENDA TRADICIONAL, MI HOGAR, 
	NUEVO CREDITO MI VIVIENDA),
	FECHA DE DESEMBOLSO  EN COFIDE
	TEA

*/



SELECT  
		CodigoCliente = B.cCodCliente, NombreCliente = CLIM.cNomCliente ,
		NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri),  --cCodTipDocId = ISNULL(CLIM.cCodTipDocId,'9'), 
		TipoDocumento = TD.cDesCorta ,TipoPersona = PC.cDesClaPer ,		
		CodigoCredito = A.ccodctacre, --A.ccodtipmon, 
		SaldoCapital  = A.nmonsalcap, TipoCambio = A.nTipCamFij,
		/*
		Moneda1 = CASE A.ccodtipmon 
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				 END,			
		*/
		SaldoCapitalSoles =  CASE A.ccodtipmon 
								WHEN '1' THEN A.nmonsalcap
								WHEN '2' THEN A.nmonsalcap * A.nTipCamFij
							END,
		MontoDesemb = CRE.nMonCapDes,
		Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
				END,
		MontoDesembSoles = 
				CASE cre.cCodTipMon
					WHEN '1' THEN CRE.nMonCapDes
					WHEN '2' THEN CRE.nMonCapDes * A.nTipCamFij
				END,						
		TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip , ProductoCrediticio = STC.cDesProCre,		
		SubProductoCrediticio = STC.cDesSubcRE, TEM = CRE.nTasintCom ,	TEA = Z.nTasIntAde,
		FechaDesembolso = LEFT(CAST(Z.dFecVigAde  AS DATE),10)	

--INTO #curDatos01		-- DROP TABLE #curDatos01
--SELECT TOP 5 A.* 
FROM KPYHSALCARTOT A
	INNER JOIN GENMCRECLI B
		ON A.CCODCTACRE = B.CCODCTACRE
	INNER JOIN [KPYMCRECONVEN] CRE
		ON CRE.cCodCtaCre = A.ccodctacre
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
			AND A.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = B.cCodCliente
	LEFT JOIN GENTClaPersona PC
		ON PC.cCodClaPer = CLIM.cCodClaPer AND PC.lConEstado = 1
	LEFT JOIN GENTTipDocIde TD
		ON TD.cCodTipDocId = CLIM.cCodTipDocId AND TD.lConEstado = 1 	
	LEFT JOIN   KPYMSolicitud S
		ON S.cCodSolCre = CRE.cCodSolCre --AND S.ccodcorade IS NOT NULL
	LEFT JOIN CAJMAdeudado_vis Z
		ON Z.cCodCorAde = S.cCodCorAde

WHERE	A.DFECPROCES = '2016-09-30'
		AND A.CESTCRECON IN ('F','H')
		AND A.cCodTipCre = '04'

-- (3,271 row(s) affected)

/*

SELECT * FROM #curDatos01

SELECT 
		SaldoCapitalSoles = SUM(SaldoCapitalSoles)
FROM #curDatos01

*/


/*

select nTasIntAde,dFecVigAde, *
from CAJMAdeudado_vis
 
SELECT *
FROM  CAJmAdeudado
 
select *
from  CAJDAdeudado

*/