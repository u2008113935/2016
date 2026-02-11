/*
	Agencia, Asesor de negocios, Zona, Tipo de garantía, Fecha de desembolso, Fecha de reprogramación y/o refinanciamiento
	días de vencido

*/

SELECT * FROM RoyaAmarrilla
-- 247


SELECT A.*, B.* 
FROM RoyaAmarrilla A
	LEFT JOIN DATAROYA B
		ON B.CodigoCredito = A.cCodCtaCre
ORDER BY B.Anio, B.Mes


/*

SELECT * FROM DATAROYA 

DROP TABLE DATAROYA

*/