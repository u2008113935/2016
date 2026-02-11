
SELECT 	
	A.dFecKardex, A.cHorKardex, A.dFecHorSis, A.cCodUsuSis, A.cCodUsuSOp, A.cVenOperac, A.cSerTermin,A.cCodCuenta, 
	A.cCodTipOpe, B.cDesTipOpe,
	A.cCodUsuOpe, A.nMonTotKar, A.cCodOfiOri, A.cCodOfiDes, A.cCodTipCre, A.cCodTipPro, A.cCodTipSub,
	TipoCredito = C.cDesTipCre, ProductoCredito = C.cDesProCre, SubProductoCredito = C.cDesSubCre,
	A.nSalCapita, A.nSalIntere
FROM GENMKARDEX A
	INNER JOIN SOFCMACHYO_DIARIO_NOCHE.dbo.GENTTIPOPERAC B
		ON A.CCODTIPOPE = B.CCODTIPOPE 	
	INNER JOIN [KPYTSUBTIPCRE] C
		ON C.cCodTipCre = A.cCodTipCre AND C.cCodProduc = A.cCodTipPro  AND C.cCodSubPro = A.cCodTipSub 
		AND  C.lEstado = '1'	
WHERE A.cCodTipKar = 'KPY'
      AND A.CCODCUENTA IN (
	  	'107006101006181396'	
	  )

ORDER BY A.dFecKardex

/*
	SELECT * FROM  [sipmpersonal] SP WHERE SP.cCodPerson = 'UCIE01'

	SELECT TOP 5 * FROM SOFCMACHYO_DIARIO_NOCHE.dbo.GENTTIPOPERAC

	SELECT * FROM SOFCMACHYO_DIARIO_NOCHE.dbo.GENTTIPOPERAC WHERE ccodtipope = '1025'

*/