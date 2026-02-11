
/*
	
	SELECT * FROM kprTRepPrenda 
	WHERE cConEstRep = 1 ORDER BY cCodClaRep,cDesRepRep

*/


Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/***********************************************************************************************************************************************************************************************
*	Copyright  2007 CMAC Huancayo -. All rights reserved.  
*                                           
*	Objetivo : Listado de Prendas Existentes
*  
*	Escrito por: 			
*	Email/Movil/Phone:		
*  
*	Fecha creacion: 
*  
*	Sistema / Modulo:	VITALIS / PRENDARIOS
*
*	Modificaciones:    
*		Fecha  		Responsable		Descripcion del cambio
*		2008-12-15	PMAYHUA			Se agrego el codigo de Lote (cCodLinCre)
*		2009-01-16	PMAYHUA			Se Agrego Order By por cCodLote y cCodCtaKpr
*
*	Sintaxis de ejemplo:  
		EXEC KPR_PreExiSinDet_sp '002'
*
***********************************************************************************************************************************************************************************************/ 
CREATE PROCEDURE [dbo].[KPR_PreExiSinDet_sp]
@x_cCodOficin CHAR(3)

AS

SELECT	A.cCodCtaKpr, cCodLote = '          ', cDesTipMon,
		AVG(nMonsalAct) AS nMonsalAct, 
		SUM(nPesGraNet) AS nPesGraNet,
		SUM(nCanPieKpr) AS nCanPieKpr,
		'XX' = CASE WHEN MAX(cCodEstKpr) = 'C' THEN '2' ELSE '1' END
--INTO #curPreExi
FROM KPRMCrePrenda A
	INNER JOIN kprddetprenda B
		ON A.cCodCtaKpr = B.cCodCtaKpr
		AND A.cCodEstKpr IN ('P','D','R','A','H','G','C')
		AND A.cFlgCtto = '0'
		--AND A.ccodoficin= @x_cCodOficin
	INNER JOIN GENTMONEDA C
		ON A.cCodTipMon = C.cCodTipMon 
GROUP BY cDesTipMon, A.cCodCtaKpr


-- INSERT INTO #curPreExi

SELECT	A.ccodoficin ,A.cCodCtaKpr, C.cCodLinCre AS cCodLote, cDesTipMon,
		AVG(nMonsalAct) AS nMonsalAct, 
		SUM(nPesGraNet) AS nPesGraNet,
		SUM(nCanPieKpr) AS nCanPieKpr
		--'XX' = CASE WHEN MAX(cCodEstKpr) = 'C' THEN '2' ELSE '1' END
INTO #curPreExi
FROM KPRMCrePrenda A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaKpr = B.cCodCtaCre	
		AND A.cCodEstKpr in ('P','D','R','A','H','G','C')
		AND A.cFlgCtto = '1'
		--AND A.ccodoficin = @x_cCodOficin
	INNER JOIN kprddetprenda C
		ON B.cCodLinCre = C.cCodLinCre
	INNER JOIN GENTMONEDA D
		ON A.cCodTipMon = D.cCodTipMon 
GROUP BY A.ccodoficin, C.cCodLinCre, cDesTipMon, A.cCodCtaKpr
ORDER BY A.ccodoficin


SELECT ccodoficin, MontoSaldoActual = SUM(nMonsalAct), PesoNetoGramos =  SUM(nPesGraNet), CantidadPiezas = SUM(nCanPieKpr)
INTO #curPreExi02
FROM #curPreExi
GROUP BY ccodoficin
ORDER BY ccodoficin


SELECT	Oficina = O.cDesOficin, A.MontoSaldoActual, A.PesoNetoGramos, A.CantidadPiezas
FROM #curPreExi02 A
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.ccodoficin AND O.lConEstado = '1'	
ORDER BY A.ccodoficin


/*
	
	DROP TABLE #curPreExi
	DROP TABLE #curPreExi02

*/