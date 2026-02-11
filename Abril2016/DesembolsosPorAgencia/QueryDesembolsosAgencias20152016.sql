

SELECT  CRE.cCodCtaCre, FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10), CRE.cCodOficin 
INTO #curLisDes
FROM [KPYMCRECONVEN] CRE 
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre			
WHERE   CRE.cEstCreCon IN ('F','H','G','I') 
		AND LEFT(CAST(CRE.dFecDesCre AS DATE),10) >= '2015-01-01' 
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)
	
/*	

Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), NombreMes = DATENAME(MONTH, CRE.DFECDESCRE),
*/

/*

SELECT * FROM #curLisDes

SELECT * FROM #curLisDes
WHERE cCodOficin = '002'
	AND YEAR(FechaDesembolso) = 2015 
	AND MONTH (FechaDesembolso) = 1

*/

SET LANGUAGE spanish;

SELECT  cCodOficin, Anio = YEAR(FechaDesembolso), Mes = MONTH (FechaDesembolso), NombreMes = DATENAME(MONTH, FechaDesembolso),
		NumeroDesembolsos = COUNT(cCodCtaCre)
INTO #curLisDes02
FROM #curLisDes
GROUP BY cCodOficin , FechaDesembolso
ORDER BY cCodOficin , YEAR(FechaDesembolso), MONTH (FechaDesembolso)

/*

SELECT * FROM #curLisDes02

SELECT  NumeroDesembolsos = SUM(NumeroDesembolsos)
FROM #curLisDes02
WHERE cCodOficin = '002' AND Anio = 2015 AND Mes = 1

*/

SELECT  cCodOficin, Anio, Mes, NombreMes,
		NumeroDesembolsos = SUM(NumeroDesembolsos)
INTO #curLisDes03
FROM #curLisDes02
--WHERE cCodOficin = '002' --AND Anio = 2015 AND Mes = 1
GROUP BY cCodOficin, Anio, Mes, NombreMes
ORDER BY cCodOficin, Anio, Mes, NombreMes


SELECT * FROM #curLisDes03

SELECT cCodOficin, Anio, Mes, NombreMes, NumeroDesembolsos
FROM #curLisDes03


SELECT A.* , Oficina = O.cDesOficin
INTO #curLisDes04
FROM #curLisDes03 A
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'	


SELECT cCodOficin, Oficina, Anio, Mes, NombreMes, NumeroDesembolsos
FROM #curLisDes04


CREATE TABLE #curLisDes05( 
cCodOficin CHAR(3), Oficina CHAR(100), 
Enero2015 INT, Febrero2015 INT, Marzo2015 INT, Abril2015 INT, Mayo2015 INT, Junio2015 INT, Julio2015 INT, Agosto2015 INT, Septiembre2015 INT,
Octubre2015 INT, Noviembre2015 INT, Diciembre2015 INT,
Enero2016 INT, Febrero2016 INT, Marzo2016 INT, Abril2016 INT)

INSERT INTO #curLisDes05

SELECT * FROM #curLisDes05

SELECT cCodOficin, Oficina, Anio, Mes, NombreMes, NumeroDesembolsos
FROM #curLisDes04


SELECT cCodOficin, Oficina, Anio, Mes, NombreMes, NumeroDesembolsos
FROM #curLisDes04
WHERE   cCodOficin = '002'
		AND Anio = 2015
		--AND Mes = 1


SELECT  cCodOficin, Oficina, [1],[2],[3],[4],[5],[6],[7],[8],[9],[10],[11],[12]
FROM ( SELECT  cCodOficin, Oficina, Mes, NumeroDesembolsos 		
	   FROM #curLisDes04 
	   WHERE  cCodOficin = '002' AND Anio = 2015	   
	   ) AS SourceTable
PIVOT ( 
AVG( NumeroDesembolsos)
FOR Mes IN ([1],[2],[3],[4],[5],[6],[7],[8],[9],[10],[11],[12])) AS PivotTable
ORDER BY cCodOficin



SELECT  cCodOficin, Oficina, [1],[2],[3],[4]
FROM ( SELECT  cCodOficin, Oficina, Mes, NumeroDesembolsos 		
	   FROM #curLisDes04 
	   WHERE  cCodOficin = '002' AND Anio = 2016
	   ) AS SourceTable
PIVOT ( 
AVG( NumeroDesembolsos)
FOR Mes IN ([1],[2],[3],[4],[5])) AS PivotTable
ORDER BY cCodOficin


DROP TABLE #curLisDes
DROP TABLE #curLisDes02
DROP TABLE #curLisDes03
DROP TABLE #curLisDes04

-- (34,017 row(s) affected)


SELECT TipoActa, DetalleTipoActa, DesCorta, [2016], [2015], [2014], [2013], [2012], [2011]
--INTO #curEstSitFin0111
FROM ( SELECT  TipoActa, DetalleTipoActa, DesCorta, Anio,
		MontoDesembolsado  		
	   FROM #curLisSalPro03 ) AS SourceTable
PIVOT ( 
AVG(MontoDesembolsado)
FOR Anio IN ([2016],[2015],[2014],[2013],[2012],[2011])) AS PivotTable
ORDER BY TipoActa