

SELECT 
	A.cCodCtaCre, CC.cCodCliente, CC.cNomCliente , NroDocumento = ISNULL(CC.cNroDocIde , CC.cNroDocTri)
FROM KPYMCRECONVEN A		
	INNER JOIN GENMCRECLI B 
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES]  CC
		ON CC.cCodCliente = B.cCodCliente
WHERE  A.cEstCreCon IN ('F','H') 
	AND CC.cNomCliente LIKE '%Vargas%Antonio%Alejandro%'
	OR CC.cNomCliente LIKE '%Santos%Solano%Melecio%Armando%'
	OR CC.cNomCliente LIKE 'Cifuentes%Núñez%Julio%Agustin%'
	OR CC.cNomCliente LIKE 'Paucar%Poma%Fortunato%Candelario%'
	OR CC.cNomCliente LIKE '%Alfaro%Marín%Yovana%'
	OR CC.cNomCliente LIKE '%Candiotti%Huincho%Uths%Saul%'
	OR CC.cNomCliente LIKE '%Lozano%Lobato%Wagner%Felimon%'
	OR CC.cNomCliente LIKE '%Bobadilla%Merlo%California%Carmen%'
	OR CC.cNomCliente LIKE '%Raez%Bustamante%Guillermo%Raul%'	
	OR CC.cNomCliente LIKE '%Del%Valle%Aguirre%Edwin%David%'	
	OR CC.cNomCliente LIKE '%Nuñez%Palomino%Dante%Antonio%'	
	OR CC.cNomCliente LIKE '%Porras%Casas%Miller%Marcelo%'	
	OR CC.cNomCliente LIKE '%Romero%Santos%Aranda%Maria%'		
	OR CC.cNomCliente LIKE '%Flores%Berrospi%Cristian%'		
	OR CC.cNomCliente LIKE '%Ungaro%Nuñez%Diana%Mirella%'		
	OR CC.cNomCliente LIKE '%Nuñez%Lopez%Leoncio%Jorge%'		
	OR CC.cNomCliente LIKE '%Reyes%Salvador%Maria%Domitila%'		
	OR CC.cNomCliente LIKE '%Reyes Salvador, Maria Domitila%'		
	OR CC.cNomCliente LIKE '%Inga%Palomino%Edwin%Ruben%'		
	OR CC.cNomCliente LIKE '%Aucaruri%Galarza%Kelly%Beatriz%'				
	OR CC.cNomCliente LIKE '%Yarin%Carhuallanqui%Eraclea%Graciela%'				
	OR CC.cNomCliente LIKE '%Cajahuaringa%Buendia%Norma%'				
	OR CC.cNomCliente LIKE '%Quito%Escobar%Elmer%Eloy%'				
	OR CC.cNomCliente LIKE '%Cadenas%Toribio%Raquel%Beatriz%'				
	OR CC.cNomCliente LIKE '%Quito%Escobar%Elmer%Eloy%'				
	OR CC.cNomCliente LIKE '%Reyes%Barrios%Elizabeth%Rosa%'				
	OR CC.cNomCliente LIKE '%Huaira%Suasnabar%Mariluz%'
	OR CC.cNomCliente LIKE '%Quintanilla%Linares%Manuel%'
	OR CC.cNomCliente LIKE '%Asociación%Junta%Comerciantes%1040%'
	OR CC.cNomCliente LIKE '%Ymaña%Lopez%Karina%Anghela%'
	OR CC.cNomCliente LIKE '%Huaira%Suasnabar%Mariluz%'
	OR CC.cNomCliente LIKE '%Lazo%Cerron%Rocio%'
	OR CC.cNomCliente LIKE '%Villagaray%Camposano%Jessica%'
	OR CC.cNomCliente LIKE '%Contreras%Hurtado%Aracely%Yuli%'
	OR CC.cNomCliente LIKE '%Soto%Canales%Maximo%'
	OR CC.cNomCliente LIKE '%Cordero%Perez%Felicita%Maritza%'
	OR CC.cNomCliente LIKE '%Rojas%Tocas%Lucio%'
	OR CC.cNomCliente LIKE '%Cáceres%Cárdenas%Luis%Carlos%'
	OR CC.cNomCliente LIKE '%Valencia%Ángeles%Marleny%Jenny%'
		
	

/*
SELECT *
FROM CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES]  
WHERE  cNomCliente LIKE '%YARASCA%CORREA%PLACIDA%'
*/