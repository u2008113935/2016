


/*

SELECT * 
FROM CompletarAGROPECUARIO
--  (106 row(s) affected)

*/

--
SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
SELECT nTipCamFij
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2016-08-01')	

	
SELECT	
		B.Nro , B.cCodCliente , B.cNomCliente , 
		--C.cCodCtaCre ,
		SaldoCapitalSoles = (CASE WHEN C.cEstCreCon IN ('F', 'H')
								THEN (C.nMonCapDes - C.nMonCapPag) 
									* CASE WHEN C.cCodTipMon = '2' 
											THEN @nTipCambio ELSE 1 END
											ELSE 0 END)	,
		B.cCodCtaCre , B.cCodNorRef , B.nDiaAtrCre , B.cDesCorta , B.cDesQueCarI ,
		B.cDesQueCarF , B.cDesSubCre , B.RefinanciadoOculto , B.SUSTENTO 	
FROM HYO00402.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYMCRECONVEN] C
	INNER JOIN CompletarAGROPECUARIO B
		ON B.cCodCtaCre COLLATE SQL_Latin1_General_CP1_CI_AS = C.cCodCtaCre
ORDER BY B.Nro





