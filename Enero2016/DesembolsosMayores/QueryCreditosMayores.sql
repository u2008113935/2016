/*

Solicito la Data de todos los créditos desembolsadios 
desde: 01/03/2015 hasta 30/09/2015.
Cuyos montos de créditos sean mayores= a US $ 300,000 o equivalente en soles al 
tipo de cambio de cada mes.

Datos que requerimos:
1.Nombre del cliente
2.Monto
3.Moneda 
4.Fecha de desembolso
5.Destino del crédito
6.CIIU
7.Agencia

*/

SET LANGUAGE spanish;
		--Tipo cambio a junio 2015
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
	SELECT --dFecTipCam=rtrim(left(cast(dFecTipCam as date),7)),
		nTipCambio = nTipCamFij
	FROM GENTTipCambio
	WHERE left(cast(dFecTipCam as date),10) ='2015-09-01')

Select 	
	Anio = year(A.DFECDESCRE),
	Mes = MONTH (A.DFECDESCRE),
	NombreMes =	DATENAME(month, A.DFECDESCRE),	
	CodigoCliente		=	B.cCodCliente,		
	NombreCliente		=	C.cNomCliente,								
	CodigoCredito		=	A.cCodCtaCre,																				
	MontoDesembolso		= A.nMonCapDes,
	TipoMoneda =
		CASE A.cCodTipMon
			WHEN '1' THEN 'SOLES'
			WHEN '2' THEN 'DOLARES'
		END, 	
	MontoDesembolsadoDolares	= 
		CASE A.cCodTipMon
			WHEN '1' THEN CAST (ROUND (A.nMonCapDes / @nTipCambio , 2) AS NUMERIC (14,2))
			WHEN '2' THEN A.nMonCapDes
		END,					
	TipoCambio = @nTipCambio,
	FechaDesembolso	= LEFT(CAST(A.dFecDesCre AS DATE),10),
	TipoCredito	= D.cDesTipCre, 
	SubTipoCredito	= D.cDesSubTip, 			 
	ProductoCrediticio = D.cDesProCre,  			 
	SubProductoCrediticio = D.cDesSubcRE,  											 																														
	-- A.cEstCreCon,
	EstadoCredito	=  CASE A.cEstCreCon
							WHEN 'G' THEN 'CANCELADO' 
							ELSE H.cDesConCre
					   END,		
	DestinoCredito = ISNULL(I.cDescriDes,'NO REGISTRA'),
	CIUU = ISNULL(C.cCodCiiu,'9999'), 
	DetalleCIUU = ISNULL(cdesactivi,'OTRAS ACTIVIDADES NO ESPECIFICADAS'),
	Oficina = O.cDesOficin,	
	Zona = G.cDesZona													
FROM [KPYMCRECONVEN] A 
	INNER JOIN [GENMCRECLI] B 
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C 
		ON C.cCodCliente = B.cCodCliente
	INNER JOIN [KPYTSUBTIPCRE] D
		ON D.cCodTipCre = A.cCodTipCre AND D.cCodProduc = A.cCodProduc 
			AND D.cCodSubPro = A.cCodSubPro AND D.lEstado = '1'
	INNER JOIN KPYTEstCreCon E 
		ON E.cEstCreCon = A.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin and O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] F
		ON F.cCodOficin = O.cCodOficin and F.lEstZonOfi = '1'
	INNER JOIN [GentZonas] G
		ON G.nCodZona = F.nCodZona		
	INNER JOIN [KPYTConCredit] H
		ON H.cCondicCon = B.cCondicCon			 														
	LEFT join KPYTDesCreCon I
		ON I.cCodDesCre = A.cCodDesCre	AND I.lConEstado = 1									
	INNER JOIN GENTCodCiiu L
		ON L.ccodciiu	=	C.ccodciiu
WHERE A.cEstCreCon IN ('F','H','G','I')
	AND LEFT(CAST(A.dFecDesCre AS DATE),10) >= '2015-09-01'	
	AND LEFT(CAST(A.dFecDesCre AS DATE),10) <= '2015-09-30'	
	AND CASE A.cCodTipMon
			WHEN '1' THEN CAST (ROUND (A.nMonCapDes / @nTipCambio , 2) AS NUMERIC (14,2))
			WHEN '2' THEN A.nMonCapDes 
		END  >= 300000
ORDER BY A.dFecDesCre --YEAR(A.DFECDESCRE), MONTH (A.DFECDESCRE)

-- 01/03/2015 hasta 30/09/2015.				
-- (22,242 row(s) affected)

/*
	SELECT * FROM GENDCodCiiu
	SELECT * FROM GENTCodCiiu WHERE ccodciiu = '9999'
	
*/