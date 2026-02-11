

/***********************************************************************************************************************************************************************************************
*      Copyright © 2010 CMAC Huancayo -. All rights reserved.  
*                                           
*      Objetivo :                        retorna parametros de la solictud de opinion a GR
*  
*      Escrito por:                PEREZ PEREZ, JOSE JESUS
*      Email/Movil/Phone:          operez@cajahuancayo.com.pe
*  
*      Fecha creacion: 2010-03-10
*  
*      Sistema / Modulo:    VITALIS / CREDITOS
*
*      Modificaciones:  
*  
*            Fecha         Responsable          Descripcion del cambio
*      2010.04.22          OPEREZ              Se esta controlando los valores de opinioon y de excepcion.
*      2014.01.12          FASTUH              Se agrego nuevo tipo de parametro 'cOpiCarFia'
*      2014.12.30          OPEREZ              Se incluyo el parametro de riesgo "cOpiEndGerRie"
*              
*      Sintaxis de ejemplo:  
 
       EXEC KPY_RetParSolOpi_sp
             @x_cCodSolCre = '0020096725'
             
       
             
***********************************************************************************************************************************************************************************************/  
/*

CREATE PROCEDURE KPY_RetParSolOpi_sp
       @x_cCodSolCre CHAR(10)
       
AS
 
SET NOCOUNT ON
 
DECLARE @CurResult TABLE (  nNumExep      INT,                 
                                               cNomParam VARCHAR(200),            cNomVarApl       VARCHAR(250), 
                                               cCodOpeLog VARCHAR(3),             cValParam       VARCHAR(200), 
                                               cValCliente   VARCHAR(200), cEstExepCre CHAR(1),        
                                               cDescriEst    VARCHAR(200), lValExep BIT,                      
                                               cIndVBArea CHAR(3),                cDesArea       VARCHAR(200),   
                                               cCodGruPer CHAR(3),                cDesGruPer VARCHAR(200),
                                               nJerAprExc INT
                                               )
*/
                                   
--INSERT @CurResult

SELECT  CCODSOLCRE, nnumexep,cNomParam = cNombrePar , cNomVarApl = cDesEvaVal, cCodOpeLog = cOperadApl, 
		cValParam  = cValParam, cValCliente   = cValCliente, cEstExepCre, 
        cDescriEst = ISNULL(cDesEstExc,cDesOpinion), lValExep = 1, cIndVBArea, cDesArea = cDesAreVisBue, 
		A.cCodGruPer, cDesGruPer ,nJerAprExc, A.dFecRegExc, D.cDesAreVisBue, D.cMsjUsu
--INTO #curTab01		-- DROP TABLE #curTab01
FROM KPYDEXEPCRE A
       LEFT JOIN KPYTEstSolExc B
             ON A.cEstExepCre = B.cCodEstExc
       LEFT JOIN KPYTOpiGerRie G
             ON G.cCodTipOpi = cEstExepCre 
       INNER JOIN GENTParEvaVal C
             ON A.nTipValida = C.nTipValida 
             AND A.cNombrePar = C.cParEvaVal
             AND C.cCodTipApl = 'KPY'
       INNER JOIN GENTAreVisBueExc D
             ON cCodAreVisBue = cIndVBArea             
             AND cCodAplAre = 'KPY'      
       INNER JOIN GENTNivAprExc E
             ON D.cCodAplAre = E.cCodAplAre
             AND D.cCodAreVisBue = E.cCodAreVisBue      
             AND A.cCodGruPer = E.cCodGruPer    
       INNER JOIN GENDValidaOpe F WITH(NOLOCK)    
             ON F.cCodTipApl = 'KPY'     
             AND F.nTipValida = A.nTipValida 
             AND F.nNumValida = A.nNumValida 
             AND F.nNumDetVal = A.nNumDetVal 
WHERE  --CCODSOLCRE = @x_cCodSolCre
		cEstExepCre != 'X'
        AND cNombrePar IN ('cOpiEndCli','cOpiRefCre','cOpiTipCre','cOpiCarFia','cOpiEndGerRie')


SELECT  *
FROM #curTab01 
-- (13,314 row(s) affected)

SELECT *
FROM KPYDEXEPCRE
WHERE CCODSOLCRE = '0010247087'


SELECT  *
FROM #curTab01 
WHERE CCODSOLCRE = '0010247087'
ORDER BY CCODSOLCRE


SELECT  cCodCtaCre = ISNULL(C.cCodCtaCre,''), 
		A.CCODSOLCRE, A.cNomVarApl, A.cDescriEst, A.lValExep, A.cDesArea, A.cDesGruPer,
		A.dFecRegExc, A.cMsjUsu, S.cCodEstSol, E.cDescriEst, C.cEstCreCon,
		EstadoCredito =			 
			 ISNULL(
			 CASE C.cEstCreCon
				WHEN 'G' THEN 'CANCELADO' 
				ELSE D.cDesConCre
			 END,E.cDescriEst)             
FROM #curTab01 A
	LEFT JOIN KPYMSOLICITUD S
		ON S.cCodSolCre = A.CCODSOLCRE
	LEFT JOIN KPYMCRECONVEN C
		ON C.cCodSolCre = A.CCODSOLCRE
	LEFT JOIN KPYTEstSolCre E
		ON E.cCodEstSol = S.cCodEstSol
	LEFT JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = C.cCodCtaCre	
	LEFT JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon
ORDER BY A.CCODSOLCRE
-- (13,314 row(s) affected)


SELECT * FROM KPYTEstSolCre
SELECT * FROM KPYTEstSolRea


       
            
