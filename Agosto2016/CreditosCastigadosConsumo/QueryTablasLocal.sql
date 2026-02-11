
-- select * FROM Ingresos 

SELECT  A.*	,
		B.NumEva, B.cCodSolCre, B.FecEvaCre, B.Boleta, B.DDJJ, B.Ingresos, B.Recibo, B.Pension, B.Constancia,
		B.Contrato, B.Obrero, B.Remuneracion, B.Ventas, B.Otros , B.CodigoCredito

FROM Castigados A
	LEFT JOIN Ingresos B
		ON B.CodigoCredito =  A.CuentaCredito
ORDER BY Nro


-- 2024