/*

SELECT TOP 500 *
FROM CretraSisFin201601

SELECT TOP 5 *
FROM CretraSisFin201601V01

-----------------------------------------------

SELECT  A.ccodcli, A.cnomcli, A.cnudoci, B.CodSBS, A.cdesopu, A.ccalemp, A.cnomemp, A.cclafin, A.lmarca,
		B.Oficina, B.Zona, B.CodigoCredito, B.TipoCredito, B.SubTipoCredito, B.ProductoCrediticio,
		B.SubProductoCrediticio
FROM CretraSisFin201601 A
	INNER JOIN CretraSisFin201601V01 B
		ON B.cNroDocIde = A.cnudoci
WHERE A.ccodemp = '00107'
ORDER BY A.cnomcli

*/

/*

SELECT --TOP 5 
		A.*
FROM CretraVinculado201601 A
WHERE cclitra = '107010751363'
ORDER BY A.cnomcli


SELECT TOP 5 B.*
FROM CretraVinculado201601V01 B
ORDER BY B.NombreCliente

---------------------------------------------------

SELECT   
		A.cclitra, A.cnomtra, A.ccodcli, A.cnomcli, A.cdesopu, A.nrellabora, A.ctipo, A.ccodcta,
		A.nmonsol, A.dfecvig, A.cestado, A.ctipmon, A.ccodofi, B.cCodOficin, B.Oficina,
		A.saldo, A.nmontot, A.cdesquecarf, A.nprovi, 
		B.CodigoCredito, B.TipoCredito, B.SubTipoCredito, B.ProductoCrediticio, B.SubProductoCrediticio		
FROM CretraVinculado201601 A
	INNER JOIN CretraVinculado201601V01 B
		ON B.CodigoCredito = A.ccodcta
ORDER BY A.cnomtra

*/

SELECT TOP 5 A.*
FROM CretraMalHisCmac201601 A


SELECT TOP 5 B.*
FROM CretraMalHisCmac201601V01 B


---------------------------------------------------
SELECT  A.*,
		B.cCodOficin, B.Oficina, B.Zona, B.CodigoCredito, B.TipoCredito, B.SubTipoCredito,
		B.ProductoCrediticio, B.SubProductoCrediticio
FROM CretraMalHisCmac201601 A
	INNER JOIN CretraMalHisCmac201601V01 B
		ON B.CodigoCredito = A.ccodcta
ORDER BY A.cnomtra
