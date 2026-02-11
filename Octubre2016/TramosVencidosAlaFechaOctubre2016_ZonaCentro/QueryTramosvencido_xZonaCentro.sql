

DECLARE 
	@x_dFecSol AS DATETIME,
	@x_lConRep AS BIT
SET @x_dFecSol = '2016-10-26'
			
SET NOCOUNT ON
	IF MONTH(@x_dFecSol) != MONTH(@x_dFecSol + 1) AND @x_lconRep = '0'
		SET @x_lconRep = '0'
	ELSE
		SET @x_lconRep = '1'	
			
SELECT	A.cCodUsuAna, A.cCodOficin,	nNumCli = COUNT(DISTINCT cCodCliente)
INTO #CurCliAna
-- SELECT TOP 5 * 
FROM KPYHSALCARTOT A WITH (NOLOCK)
	INNER JOIN KPYTCTARELCLI B WITH (NOLOCK)
		ON A.ccodctacre = B.ccodctacre
WHERE B.ccodaplica = 'KPY'
	AND A.CESTCRECON IN ('F','H')
	AND DFECPROCES = @x_dFecSol
GROUP BY A.cCodUsuAna, A.cCodOficin
			

/*
--01 validando

SELECT TOP 5 A.* FROM KPYHSALCARTOT A WHERE A.DFECPROCES = '2016-07-31'
SELECT TOP 5 B.* FROM KPYTCTARELCLI B

SELECT * FROM #CurCliAna

SELECT TOP 5 * FROM KPYHSALCARANA A 

--
*/


SELECT	A.cCodUsuAna, A.cCodOficin,
		nSalTot = SUM(nMonSalVig + nSalCreJud),
		nSalVen01_07 = SUM(nSalCreR1),
		nSalVen08_15 = SUM(nSalCreR2),
		nSalVen16_30 = SUM(nSalCreR3),
		nSalVen30_ = SUM(nSalCreR4),
		nSalVenCon = SUM(nSalCreVen),
		nSalJud = SUM(nSalCreJud),
		FecProces = LEFT(CAST(A.dFecProces AS DATE),10),nNumCli = nNumCli
INTO #curTramoVenc
-- SELECT TOP 5 A.* 
FROM KPYHSALCARANA A     
	INNER JOIN #CurCliAna B
		ON A.cCodUsuAna = B.cCodUsuAna	AND A.cCodOficin = B.cCodOficin
WHERE A.dFecProces = @x_dFecSol	AND A.lEstadoSal = @x_lConRep
GROUP BY A.cCodUsuAna, A.cCodOficin, A.dFecProces, nNumCli
--ORDER BY A.cCodOficin DESC	, A.cCodUsuAna DESC					
					
/*
	DROP TABLE #CurCliAna
	DROP TABLE #curTramoVenc
	
	SELECT * FROM #curTramoVenc A
	
	SELECT * FROM #curTramoVenc A
	WHERE A.cCodOficin = '016'

*/

SELECT	A.cCodOficin, O.cDesOficin 
		,nSalTot = SUM(A.nSalTot)
		,nSalVen01_07 = SUM(A.nSalVen01_07)
		,nSalVen08_15 = SUM(A.nSalVen08_15)
		,nSalVen16_30 = SUM(A.nSalVen16_30)
		,nSalVen30 = SUM(A.nSalVen30_)
		,nSalVenCon = SUM(A.nSalVenCon)
		,nSalJud = SUM(A.nSalJud)
		,nNumCli = SUM(A.nNumCli)
		,A.FecProces , ZON.cAbrZona 
FROM #curTramoVenc A
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
WHERE ZON.nCodZona = '2'
GROUP BY A.cCodOficin, O.cDesOficin, A.FecProces,ZON.nCodZona, ZON.cAbrZona 
ORDER BY A.cCodOficin ASC 


/*
	
	DROP TABLE #CurCliAna
	DROP TABLE #curTramoVenc	

*/


/*
	SELECT TOP 1 * FROM [GENTOficinas] O WHERE O.lConEstado = '1'			
	SELECT * FROM [Gentofizonas] GOZ WHERE GOZ.lEstZonOfi = '1'
	SELECT * FROM [GentZonas] ZON
*/
				
