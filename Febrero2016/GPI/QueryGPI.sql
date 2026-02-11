--USE G_PEI
--GO
DECLARE @X_cCodPeriod CHAR(7)='2014/03'

SELECT cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon, nMonDes, nNumCtaDes	--	SELECT TOP 20 *
FROM [HYO00409\HISTORICO].G_PEI.DBO.RPYHEstCarCre
WHERE cCodPeriodo=@X_cCodPeriod
AND cCodTipCre!='99'
AND cCodProduc!='99'
AND cCodSubPro!='99'
AND cCodOficin='000'
AND cCodTipMon!='3'
AND cCodTipCre+cCodProduc+cCodSubPro!='031316'
AND nMonDes>0
ORDER BY cCodTipCre, cCodProduc, cCodSubPro, cCodTipMon


/*
	SELECT * FROM KPYTSUBTIPCRE
	SELECT * FROM KPYTTipCredit
*/