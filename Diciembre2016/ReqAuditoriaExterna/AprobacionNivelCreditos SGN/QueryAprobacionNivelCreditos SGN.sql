

-- SELECT * FROM kpydComaprCre

SELECT * FROM HYO00402.SOFCMACHYO.DBO.SIPTCARGOPER 
SELECT * FROM HYO00402.SOFCMACHYO.DBO.SIPTAreaCmac 
SELECT * FROM siptsubnivsal 

SELECT * FROM kpydComaprCre WHERE cCodPerson = 'WINGAS' AND cCodTipAct = 'N03'
ORDER BY dFecRegApr ASC


SELECT * FROM [sipmpersonal] 
WHERE cCodPerson = 'WINGAS'

SELECT * FROM KPYTTipActa
WHERE lConEstado = 1
	AND cCodTipAct = 'N03'


SELECT * FROM [sipmpersonal] 
WHERE cCodPerson = 'WINGAS'



SET LANGUAGE spanish;

DECLARE		@lnTipCambio NUMERIC(14,4)

SELECT @lnTipCambio = nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),7)  = LEFT(CAST(GETDATE() AS DATE),7)			
GROUP BY nTipCamFij 

SELECT 						
		Anio = YEAR(A.dFecRegApr) , Mes = DATENAME(MONTH,A.dFecRegApr),
		C.cCodCtaCre, 
		C.cCodUsuAna AS 'CodAsesorActual', NombreAsesor = P.cNomPerson ,  
		A.cCodUsuReg , NombreAprobador = SP.cNomPerson ,
		DesCorta = ISNULL(N.cDesCorta, 'SIN NIVEL') , DetalleTipoActa = ISNULL(N.cDesTipAct,'SIN NIVEL') ,
		FechaRegApr = LEFT(CAST(A.dFecRegApr AS DATE),10),
		N.cCodOficin,
		 nSaldoCapi = (CASE 
						WHEN C.cEstCreCon IN ('F', 'H') THEN (C.nMonCapDes - C.nMonCapPag) * 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					 END),
		nSaldoVig = (CASE 
						WHEN C.cEstCreCon = 'F' AND C.cCodRefina = 'N' THEN C.nMonSalNor * 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1 
								END
						ELSE 0 
					END),
		nSaldoVen = (CASE 
						WHEN C.cEstCreCon = 'F' AND C.nMonSalVen > 0 THEN C.nMonSalVen * 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
									ElSE 1
								END
						ELSE 0 
					END),
		nSaldoJud = (CASE 
						WHEN C.cEstCreCon = 'H' THEN C.nMonSalVen * 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
									ELSE 1
								END
						ELSE 0 
					END),
		nSaldoRef = (CASE 
						WHEN C.cEstCreCon = 'F' AND C.nMonSalNor > 0 AND C.cCodRefina = 'S' THEN C.nMonSalNor	* 
								CASE 
									WHEN C.cCodTipMon = '2' THEN @lnTipCambio 
										ELSE 1
									END
						ELSE 0 
					 END)
		,B.cCodCliente
		 
INTO #curTab01		-- DROP TABLE #curTab01						
FROM [KPYMCRECONVEN] C 
	INNER JOIN [sipmpersonal] P
		ON P.cCodPerson = C.cCodUsuAna	 	
	INNER JOIN kpydComaprCre A
		ON C.cCodSolCre =  A.cCodSolCre
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.cCodUsuReg	
	LEFT JOIN KPYTTipActa N
		ON N.cCodTipAct = A.cCodTipAct  
		AND N.cCodOficin = C.cCodOficin 
		AND N.lConEstado = 1	
	LEFT JOIN GENMCreCli B WITH(NOLOCK)
		ON C.cCodCtaCre = B.cCodCtaCre	 	
		
												
WHERE 
	--N.cCodTipAct = 'N05'		
	--AND YEAR(A.dFecRegApr) = 2016
	--AND  MONTH(A.dFecRegApr) <= 9
	A.cCodUsuReg = 'WINGAS'
	AND N.cCodOficin = '065'
	AND C.CESTCRECON IN ('F','H')	
ORDER BY A.dFecRegApr

-- 1962

SELECT 
	cCodCtaCre, COUNT(cCodCtaCre)
FROM #curTab01
GROUP BY cCodCtaCre
HAVING COUNT(cCodCtaCre) > 1


SELECT 
	cCodUsuReg,	NombreAprobador,
	nSaldoCapi			=	SUM(nSaldoCapi),
	nSaldoVig			=	SUM(nSaldoVig),
	nSaldoCa			=	SUM(nSaldoVen)	+	SUM(nSaldoJud),
	nSaldoRef			=	SUM(nSaldoRef),
	NroCreditos			=	COUNT(cCodCtaCre),
	NroClientes			=	COUNT(cCodCliente)
	--RatioMora			=	SUM(nSaldoVen)	+	SUM(nSaldoJud) / SUM(nSaldoCapi)                                                                                    
INTO #curTab02			-- drop table #curTab02
FROM #curTab01
GROUP BY cCodUsuReg,	NombreAprobador

SELECT * FROM #curTab02

SELECT 
	cCodUsuReg,	NombreAprobador,	
	RatioMora = (nSaldoCa / nSaldoCv) * 100 ,
	CAR = 
	nSaldoCv,	nSaldoCa,	nSaldoRef,	NroCreditos,	NroClientes
FROM #curTab02


/*

SELECT  
		cCodTipAct,	cDesTipAct,	cDesCorta
FROM KPYTTipActa
WHERE lConEstado = 1
GROUP BY cCodTipAct,	cDesTipAct,	cDesCorta


SELECT *
FROM KPYTTipActa
WHERE lConEstado = 1

SELECT TOP 10 *
FROM kpydComaprCre

*/