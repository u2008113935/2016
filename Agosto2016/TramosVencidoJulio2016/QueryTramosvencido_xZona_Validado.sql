
DECLARE 
	@x_dFecSol AS DATETIME,
	@x_lConRep AS BIT
SET @x_dFecSol = '2016-07-31'
			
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

SELECT A.* FROM KPYHSALCARANA A 
WHERE cCodUsuAna = 'AALEGR'
	AND A.dFecProces = '2016-07-31'

--
*/


SELECT  A.cCodUsuAna ,  A.cCodOficin , 
		nSalTot = A.nMonSalVig + A.nSalCreJud ,
		nSalVenCon = (A.nSalCreVen) , -- OK
		nSalJud = (A.nSalCreJud),
		FecProces = LEFT(CAST(A.dFecProces AS DATE),10) ,  A.lEstadoSal
		--,*		
FROM KPYHSALCARANA A 
WHERE cCodUsuAna = 'GAYALA' --'AALEGR'
	AND A.dFecProces = '2016-07-31'


SELECT	A.cCodUsuAna, A.cCodOficin , 
		nSalTot = (A.nMonSalVig + A.nSalCreJud) ,
		nSalVenCon = (A.nSalCreVen) ,
		nSalJud = (A.nSalCreJud),
		FecProces = LEFT(CAST(A.dFecProces AS DATE),10) , nNumCli = B.nNumCli
		/*
		
		nSalVen01_07 = CASE S.ccodtipmon 
							WHEN 1 THEN (A.nSalCreR1)
							WHEN 2 THEN (A.nSalCreR1) * S.nTipCamFij
						END,
		nSalVen08_15 = CASE S.ccodtipmon 
							WHEN 1 THEN (A.nSalCreR2)
							WHEN 2 THEN (A.nSalCreR2) * S.nTipCamFij
						END,
		nSalVen16_30 = CASE S.ccodtipmon 
							WHEN 1 THEN (A.nSalCreR3)
							WHEN 2 THEN (A.nSalCreR3) * S.nTipCamFij
						END,
		nSalVen30_ = CASE S.ccodtipmon 
							WHEN 1 THEN (A.nSalCreR4)
							WHEN 2 THEN (A.nSalCreR4) * S.nTipCamFij
					 END,										
		*/
--INTO #curTramoVenc
-- SELECT TOP 5 * 
FROM KPYHSALCARANA A     
	INNER JOIN #CurCliAna B
		ON A.cCodUsuAna = B.cCodUsuAna	AND A.cCodOficin = B.cCodOficin
	--INNER JOIN KPYHSALCARTOT S
	--	ON S.ccodusuana = A.cCodUsuAna
	--		AND S.DFECPROCES = '2016-07-31'
WHERE A.dFecProces = '2016-07-31' --@x_dFecSol	
		--AND A.lEstadoSal = @x_lConRep
--GROUP BY A.cCodUsuAna, A.cCodOficin, A.dFecProces, B.nNumCli , S.ccodtipmon , S.nTipCamFij
--ORDER BY A.cCodOficin DESC	, A.cCodUsuAna DESC					
ORDER BY A.cCodUsuAna
					
/*
	DROP TABLE #CurCliAna
	DROP TABLE #curTramoVenc
	SELECT * FROM #curTramoVenc A
	SELECT * FROM #curTramoVenc A
	WHERE A.cCodOficin = '016'

*/

SELECT	A.cCodOficin, O.cDesOficin 
		, A.cCodUsuAna
		,nSalTot = (A.nSalTot)
		,nSalVen01_07 = (A.nSalVen01_07)
		,nSalVen08_15 = (A.nSalVen08_15)
		,nSalVen16_30 = (A.nSalVen16_30)
		,nSalVen30 = (A.nSalVen30_)
		,nSalVenCon = (A.nSalVenCon)
		,nSalJud = (A.nSalJud)
		,nNumCli = (A.nNumCli)
		,A.FecProces , ZON.cAbrZona 
FROM #curTramoVenc A
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona		

--WHERE ZON.nCodZona = '4'
--GROUP BY A.cCodOficin, O.cDesOficin, A.FecProces,ZON.nCodZona, ZON.cAbrZona 
		-- , A.cCodUsuAna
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
				
