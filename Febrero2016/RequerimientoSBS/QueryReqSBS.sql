SELECT * FROM ReqSBS

SELECT * FROM ResultadoSBS

------------------------------------

SELECT  A.PERIODO, A.CODIGO, A.CARGO, A.ApellidosNombres, A.NombreConcepto, A.IMPORTE,
		B.CodigoAsesor, SaldoCapital = ISNULL(B.SaldoCapital,0), 
		CarteraAtrasada = ISNULL(B.CarteraAtrasada,0), Mora = ISNULL(B.Mora,0)
FROM ReqSBS A
	LEFT JOIN ResultadoSBS B
		ON B.CodigoAsesor = A.CODIGO
--WHERE CodigoAsesor IS NULL

SELECT * FROM ResultadoSBS
