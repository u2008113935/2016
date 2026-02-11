
	/*
		Se requiere sacar el ranking de asesores de acuerdo al alcance de metas en los meses de setiembre, 
		octubre, noviembre, diciembre. 
	*/

SET LANGUAGE spanish;
--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE left(cast(dFecTipCam AS DATE),10) ='2016-01-01')

-- DROP TABLE #tab01
Select 	
	CRE.cCodUsuAna AS 'CodAsesor',SP.cNomPerson AS 'NombreAsesor',N.cDesClaSub,UltimoCargo = 	CA.cDesCarPer, 
	C.cCodConven,C.cDesConven ,Oficina = O.cDesOficin ,Zona = ZON.cDesZona ,Mes = MONTH (CRE.DFECDESCRE),
	NombreMes =DATENAME(month, CRE.DFECDESCRE)	,CLI.cCodCliente AS 'CodigoCliente',
	CLIM.cNomCliente AS 'NombreCliente',CRE.cCodCtaCre AS 'CodigoCredito' ,CRE.cCodTipCre,
	STC.cDesTipCre AS 'TipoCredito',STC.cDesSubTip AS 'SubTipoCredito' ,CRE.cCodProduc, 
	STC.cDesProCre AS 'ProductoCrediticio', CRE.cCodSubPro, STC.cDesSubcRE AS 'SubProductoCrediticio', 										
		CASE cre.cCodTipMon
			WHEN '1' THEN 'SOLES'
			WHEN '2' THEN 'DOLARES'
		END AS 'Moneda',
	MontoDesembolsoenSoles = 
	 CASE cre.cCodTipMon
		WHEN '1' THEN CRE.nMonCapDes
		WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
	 END						
	 ,nSaldoCapi = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
								THEN @nTipCambio ELSE 1 END
					ELSE 0 END)
	,nSaldoVig = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.cCodRefina = 'N'
						THEN CRE.nMonSalNor * CASE WHEN CRE.cCodTipMon = '2' 
						THEN @nTipCambio ELSE 1 END
	 			ELSE 0 END)
	,nSaldoVen = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
						THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
						THEN @nTipCambio ElSE 1 END
				ELSE 0 END)
	,nSaldoJud = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
					* CASE WHEN CRE.cCodTipMon = '2'
						THEN @nTipCambio ELSE 1 END
						ELSE 0 END)
	,nSaldoRef = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
						AND CRE.cCodRefina = 'S'
						THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
						THEN @nTipCambio ELSE 1 END
						ELSE 0 END)					
	,TEM	= CRE.nTasintCom						
	,TEA	= CAST(ROUND((POWER(((CRE.nTasintCom / 100 ) + 1 ), 12)-1) * 100 , 6) AS NUMERIC(14,6))									
	,EstadoCredito =
		CASE CRE.cEstCreCon
			WHEN 'G' THEN 'CANCELADO' 
		    ELSE D.cDesConCre
		END					
	,left(cast(CRE.dFecDesCre as date),10) as 'FechaDesembolso'	
INTO #curListCartera01								
FROM [KPYMCRECONVEN] CRE 
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre AND CRE.cCodProduc = STC.cCodProduc 
			AND CRE.cCodSubPro = STC.cCodSubPro and STC.lEstado = '1'
	left JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna	
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 																				
	INNER join KPYMConvenios C
		ON C.cCodConven = CRE.cCodConven and C.cCodEstCon = 'A'								
	INNER JOIN SIPTCARGOPER CA
		ON CA.cCodGruPer = SP.cCodGruPer 				
	INNER JOIN [SIPDIncAsiPon] P 																																		
		ON P.cCodPerson = SP.cCodPerson	AND P.cCodPeriodo = '2015/11'
			AND P.cCodSituac = 'A'								
	INNER JOIN [SIPTClaSubNiv] N 							
		ON	N.cCodNivel = P.cCodNivel AND N.cCodSubNiv = P.cCodSubNiv 
			AND N.cCodClaSub = P.cCodClaSub AND N.lConEstado = 1 
			AND N.nCodPAPApr	=	8									
WHERE CRE.cEstCreCon in ('F','H','G')								
	AND LEFT(cast(CRE.dFecDesCre as date),10) >= '2015-09-01' 										
				
--	(96,918 row(s) affected)

/*
	DROP TABLE #curListCartera01
	SELECT * FROM #curListCartera01
	WHERE CodAsesor = 'AAVILA'
	ORDER BY CodAsesor

*/

CREATE TABLE #curAseMontoDes  (CodAsesor CHAR(6), TotalMontoDesembol NUMERIC(14,4))
--DELETE #curAseMontoDes

/*
	SELECT * FROM #curAseMontoDes
	DROP TABLE #curAseMontoDes
	
*/

---------------------------------------------------------------------------------	
DECLARE @CodigoAsesor CHAR(6)			  		
DECLARE cCur01 CURSOR FOR	

SELECT DISTINCT CodAsesor FROM #tab01 ORDER BY CodAsesor
			
OPEN cCur01
FETCH cCur01 into @CodigoAsesor
WHILE (@@FETCH_STATUS=0)
BEGIN	
			
	INSERT INTO #curAseMontoDes
	SELECT  CodAsesor,
			MontoDesembSoles = SUM(MontoDesembolsoenSoles)
	FROM #tab01
	WHERE CodAsesor = @CodigoAsesor
	GROUP BY CodAsesor		

FETCH cCur01 INTO @CodigoAsesor
END
CLOSE cCur01
DEALLOCATE cCur01
-------------------------------------------------------------------------------------

/*	
	SELECT * FROM #curAseMontoDes
	WHERE CodAsesor = 'AAVILA'
	ORDER BY CodAsesor
*/
