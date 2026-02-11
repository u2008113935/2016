SELECT  *
FROM KPYMMETANACRE----metas
WHERE cCodPeriodo='2016/03'


SELECT *
FROM KPYHSalCarAna---avance de metas
WHERE dFecProces between '2016.02.29' AND  '2016.03.31'
	AND lEstadoSal=1


SELECT *
FROM KPYHSalCarIni---saldos iniciales
WHERE cCodPeriod='2016/03'

-----------------------------------------------------------------------


select *
from KPYHSalCarAna
where dFecProces between '2016.01.31' and '2016.02.28'
and cCodUsuAna = 'aapoli'
and lEstadoSal = 1


SELECT * 
	/*
		cCodOficin,
		MetaCarteraColocaciones = SUM(nSalCreMet),
		MetaCarteraAtrasada =  SUM(nSalven23), 
		Meta =  SUM(nSalVenJud)
	*/
FROM KPYMMETANACRE
WHERE cCodPeriodo = '2016/03'
	--AND cCodUsuAna = 'aapoli'
	AND cCodOficin = '007'
ORDER BY cCodOficin --, cCodUsuAna


SELECT --* 
	--/*
		cCodOficin,
		MetaCarteraColocaciones = SUM(nSalCreMet),
		MetaCarteraAtrasada =  SUM(nSalven23), 
		Meta =  SUM(nSalVenJud)
	--*/
FROM KPYMMETANACRE
WHERE cCodPeriodo = '2016/03'
	--AND cCodUsuAna = 'aapoli'
	AND cCodOficin = '007'
GROUP BY cCodOficin
ORDER BY cCodOficin --, cCodUsuAna




select *
from  KPYHSalCarIni
where cCodPeriod = '2016/02'
and cCodUsuAna = 'aapoli'
