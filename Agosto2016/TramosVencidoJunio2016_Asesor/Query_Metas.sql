

-- METAS DE LOS ASESORES

/*

SELECT  cCodPeriodo, cCodOficin, cCodUsuAna, 
		nSalCarTotMet = SUM(ISNULL(nSalCreMet,0.00)), nSalVen830Met = SUM(ISNULL(nSalVen23,0.00)),
		nSalVenJudMet = SUM(ISNULL(nSalVenJud,0.00)), nNumCreNueMet = SUM(ISNULL(nNumNueMet,0.00)),
        nNumCliTotMet = SUM(ISNULL(nNumCliMet,0.00))
--SELECT *
--INTO #curMetAnaCre
SELECT * 
FROM [HYO00409\HISTORICO].SOFCMACHYO_201606.dbo.KPYMMetAnaCre
WHERE  cCodPeriodo = '2016/06'	 
	AND cCodUsuAna = 'ACOAQU'
-- GROUP BY cCodPeriodo, cCodOficin, cCodUsuAna


--

SELECT *
FROM KPYHSalCarAna
WHERE dFecProces = '2016.06.30'
	AND cCodUsuAna ='ACOAQU'
	AND lEstadoSal = 1

SELECT *
FROM KPYMMETANACRE
WHERE cCodPeriodo='2016/06'
	AND cCodUsuAna='ACOAQU'


SELECT *
FROM KPYHSalCarIni
WHERE cCodPeriod='2016/02'
	AND cCodUsuAna='ACOAQU'

*/

-------------


/*======================================================================================================================== 
* Copyright © 2005 CMAC Huancayo -. All rights reserved. 
* 
* Objetivo:  Devuelve saldos de cartera por: Analista, Oficina analista, comite,
                    rango de fecha de proceso, estado y oficina credito. 
*
* Escrito por:                    Denny Fernández Santiani 
* Email/Movil/Phone: dfernandez@cmac-huancayo.com.pe 
* 
* Fecha creación:          2006/08/01 21:00 hrs 
* 
* Sistema / Modulo:        Vitalis / Créditos 
* 
* Modificaciones:
*      Fecha         Responsable Descripcion del cambio 
*      2006.08.01    DFERNA       Creación del procedimiento 
*      2006.11.08    DFERNA       Corrección de tipo de dato de cCodEstado 
*      2008.01.05    ARODRI       Se agrega codigos de cargo d eanaistas de CAP anteriores 
*      2008.09.04    ARODRI       Se agrega variables para nota final y dias minimos d eeprcibir comisiones
*      2008.10.04    ARODRI       Se valida mora mayor a 6%
*      2008.10.20    ARODRI       Se incluye nivel de analista
*      2010.03.25    PMAYHUA             Se agrego el cargo de Asesor de Negocios
*      2010.05.10    PMAYHUA             Se filtra cargos de Administradores de Cartera de Creditos desde la tabla SIPTCarAdmCre
*      2010.08.12    PMAYHUA             Se excluye Asesores de Negocio y Auxiliares de Crédito con Cartera en Formación que no
*                                              mantengan mora 0.00% durante los 6 primeros periodos de evaluación
*      2010.09.24    PMAYHUA             Se excluye Asesores de Negocio en Formación con Cartera I y Auxiliares de Crédito con
                                               Cartera en Formación que no mantengan mora 0.00% durante los 6 primeros periodos de evaluación
*      2010.10.15    PMAYHUA             Se agrego porcentaje de Mora
*      2012.02.23    PMAYHUA             Se agrego validación de nota minima
*      2012.09.21    PMAYHUA             Se modifico el tipo de dato de la variable @nNotMinInc
*      2014.07.31    EMEZAP       Se agrega la validacion para asesores de negocios AFC1  con asignacion de cartera
*      2014.08.10    EMEZAP       Se agrega campo cCodTipPon
*      2014.11.24    EMEZAP       Se agrega la validacion para asesores de negocios AFC1  con asignacion de cartera y se corrigio de pagos a asesores con 
                                               cartera en formacion que estaban comisionando por debajo del 4.5
*      2016.02.12    LFERNA       Se valida el nivel, sub nivel del colaborador, considerando el cargo que ocupa el periodo en ascensos y rotaciones
*
* Observaciones: 
* 
* Sintaxis de ejemplo: 
       DECLARE @x_nError INT
       EXEC SIP_DevPunAlc_SP 'P','2013/08', 'EMEZAP', @x_nError OUT
       SELECT @x_nError
========================================================================================================================*/ 
/*
CREATE PROCEDURE [dbo].[SIP_DevPunAlc_SP]
       @x_cOpcion          CHAR(1),
       @x_cCodPeriod CHAR(7),
       @x_cCodUsuMod CHAR(6),
       @x_nError           INT OUTPUT 
AS
SET NOCOUNT ON
BEGIN
   */

	   DECLARE       @nNotMinInc NUMERIC(9,2),
                    @nNotMinVar NUMERIC(9,2),
                    @nNotMinFij NUMERIC(9,2)
					
					,@x_cOpcion          CHAR(1),
					@x_cCodPeriod CHAR(7),
					@x_cCodUsuMod CHAR(6),
					@x_nError     CHAR(1)      --INT OUTPUT 


		SET @x_cCodPeriod = '2016/07'

       SELECT @nNotMinVar = CAST(cValVariable AS NUMERIC(9,2))
             FROM SIPDParametro
             WHERE cCodigoApl = 'PER'
                    AND cNomVariable = 'gnNotMinVar'
 
       SELECT @nNotMinFij = CAST(cValVariable AS NUMERIC(9,2))
             FROM SIPDParametro
             WHERE cCodigoApl = 'PER'
                    AND cNomVariable = 'gnNotMinFij' --> Incentivo Plus
       
       SET @nNotMinInc = CASE WHEN @nNotMinVar < @nNotMinFij
                                               THEN @nNotMinVar
                                               ELSE @nNotMinFij
                                        END
 
       DECLARE @dFecIniPer DATETIME = @x_cCodPeriod + '/01',
                    @dFecFinPer DATETIME = DATEADD(MONTH, 1, @x_cCodPeriod + '/01') - 1
 
             --========================================================================= 
             -- LISTADO DE COLABORADORES QUE FUERON ASESORES O AUXILIARES DE CRÉDITOS
             --=========================================================================
             DECLARE @dFecIniAsc DATETIME,
                           @dFecFinAsc DATETIME
 
             SET @dFecIniAsc = CAST(@x_cCodPeriod + '/01' AS DATETIME)
             SET @dFecFinAsc = DATEADD(MONTH,1,CAST(@x_cCodPeriod + '/01' AS DATETIME)) - 1
 
             -- PERSONAL ACTIVO QUE DURANTE EL MES SELECCIONADO FUE ASESOR O AUXILIAR DE CRÉDITOS
             SELECT DISTINCT A.cCodPerson
             INTO #tmpPerAseNeg
             FROM SIPDAscRotPer A
                    INNER JOIN SIPMPersonal B
                           ON A.cCodPerson = B.cCodPerson
             WHERE ISNULL(A.dFinAscRot, GETDATE()) >= @dFecIniAsc
                    AND A.dIniAscRot <= @dFecFinAsc
                    AND ( A.cCodGruPer IN ('013','057') 
                           OR RIGHT(A.cCodOrgani,6) IN ('PRI013', '057   ') )
             ORDER BY A.cCodPerson
 
             ;
             WITH
             cteCarPerSel AS (
                    -- ASCESOS O ROTACIONES EN EL MES SELECCIONADO
                    SELECT A.cCodPerson, A.cCodOficin, 
                                  dIniAscRot = CASE WHEN A.dIniAscRot < @dFecIniAsc THEN @dFecIniAsc ELSE A.dIniAscRot END,     
                                  dFinAscRot = CASE WHEN ISNULL(A.dFinAscRot, GETDATE()) > @dFecFinAsc THEN @dFecFinAsc ELSE ISNULL(A.dFinAscRot, GETDATE()) END,    
                                  nDiaAscRot = 0,     
                                  A.cCodGruPer, A.cCodNivel,  A.cCodSubNiv, A.cCodClaSub
                    FROM SIPDAscRotPer A
                           INNER JOIN #tmpPerAseNeg B
                                  ON A.cCodPerson = B.cCodPerson
                    WHERE ISNULL(A.dFinAscRot, GETDATE()) >= @dFecIniAsc
                           AND A.dIniAscRot <= @dFecFinAsc
             ),
             cteTotDiaCar AS (
                    -- N° DE DIAS QUE DURO SU ENCARGATURA-ROTACION.
                    SELECT cCodPerson, cCodOficin, dIniAscRot, dFinAscRot,
                                  nDiaAscRot = DATEDIFF(DD, dIniAscRot, dFinAscRot) + 1, 
                                  cCodGruPer, cCodNivel, cCodSubNiv, cCodClaSub
                    FROM cteCarPerSel
             ),
             cteColTotDia AS (
                    -- DIAS EN UN MISMO CARGO, NIVEL, SUB NIVEL
                    SELECT cCodPerson, cCodOficin, cCodGruPer, cCodNivel, cCodSubNiv, cCodClaSub, nDiaAscRot = SUM(nDiaAscRot)
                    FROM cteTotDiaCar
                    GROUP BY cCodPerson, cCodOficin, cCodGruPer, cCodNivel, cCodSubNiv, cCodClaSub
             ),
             cteCurFinal AS (
                    SELECT cCodPerson, cCodOficin, cCodGruPer, cCodNivel, cCodSubNiv, cCodClaSub, nDiaAscRot,
                                  nItem = ROW_NUMBER () OVER (PARTITION BY cCodPerson ORDER BY nDiaAscRot DESC)
                    FROM cteColTotDia
                    WHERE cCodGruPer IN ('013', '057')
             )
                    SELECT cCodPerson, cCodOficin, cCodGruPer, cCodNivel, cCodSubNiv, cCodClaSub, nDiaAscRot
                    INTO #tmpLisColAge
                    FROM cteCurFinal A
                    WHERE A.nItem = 1
                    
       --=================================================================================================
       -- CURSOR PARA EXCLUIR ASESORES DE NEGOCIO EN FORMACIÓN CON CARTERA I O AUXILIARES DE CRÉDITOS CON
       -- CARTERA EN FORMACION QUE NO MANTENGAN MORA 0.00% DURANTE LOS PRIMEROS 6 PERIODOS DE EVALUACIÓN
       -- (PLAZO ESTABLECIDO EN EL REGLAMENTO DE LINEA DE CARRERA)
       --=================================================================================================
 
       SELECT A.* 
       INTO #INICIO
       FROM SIPDAscRotPer  A
                    INNER JOIN SIPTCarAdmCre D
                           ON D.cCodGruPer = A.cCodGruPer
                                  AND D.lEstadoReg = 1
                    INNER JOIN SIPMPersonal C
                           ON C.cCodPerson = A.cCodPerson
                    INNER JOIN SELECT * FROM SIPDIncPunAlc E WHERE  E.cCodPeriodo = '2016/07'
                           ON E.cCodPerson = A.cCodPerson 
                                  AND E.cCodEstado = '0'
                                  AND E.cCodPeriodo = @x_cCodPeriod
       WHERE A.dIniAscRot >= C.dFecIngIns
             AND A.cCodAscRot<>'APO'
       ORDER BY CCODPERSON
 
       SELECT cCodPerson,dIniAscRot=MIN(dIniAscRot)
       INTO #FIN
       FROM #INICIO
             WHERE cCodGruPer IN ('ANA','013')
       GROUP BY cCodPerson
       UNION ALL 
       SELECT cCodPerson,dIniAscRot=MIN(dIniAscRot)
       FROM #INICIO
             WHERE cCodGruPer IN ('057')
       GROUP BY cCodPerson
 
       
       SELECT A.*,B.dFinAscRot,B.cCodGruPer ,B.cCodNivel,B.cCodSubNiv
       INTO #DETALLE
       FROM  #FIN A
             INNER JOIN SIPDAscRotPer B
                    ON A.CCODPERSON=B.cCodPerson
                           AND A.dIniAscRot=B.dIniAscRot     
 
       SELECT *, nItem=ROW_NUMBER() OVER(PARTITION BY CCODPERSON ORDER BY CCODPERSON,dIniAscRot DESC)
       INTO #CURSORFINAL
       FROM #DETALLE
 
       DELETE FROM #CURSORFINAL   
       WHERE nItem=2
 
       SELECT A.* ,         
                    nNroDiaLab = DATEDIFF(DAY,A.dIniAscRot, DATEADD(MONTH,1,CAST(@x_cCodPeriod + '/01' AS DATETIME))-1 ) + 1, -- ULTIMO DIA DE PERIODO A PROCESAR                 
                    lFlgForCar = CAST(0 AS BIT)             
       INTO #curLisNue
       FROM #cursorfinal   A      
                    
       UPDATE A
             SET A.lFlgForCar = CAST(1 AS BIT)
             FROM #curLisNue A
                    INNER JOIN SIPDIncAlcMen B
                           ON  B.cCodPerson = A.cCodPerson
                                  AND B.cTipRegRes = 'INI'
                                  AND B.cPeriodPro = CONVERT(CHAR(7), A.dIniAscRot, 111)
             WHERE A.dIniAscRot >= DATEADD(MONTH, -5, CAST(@x_cCodPeriod + '/01' AS DATETIME))
                    AND ((B.cCodPeriodo <> B.cPeriodPro
                                  AND B.nResSalCar = 0)
                           OR (B.cCodPeriodo = B.cPeriodPro
                                  AND B.nResSalMo1 = 0
                                  AND B.nResSalMo2 = 0
                                  AND B.nResSalMo3 = 0
                                  AND B.nResSalMo4 = 0
                                  AND B.nResSalJud = 0
                                  AND B.nResTotMor = 0))
                    AND ((A.cCodNivel = '03' AND A.cCodSubNiv = 'H')
                           OR (A.cCodNivel = '05' AND A.cCodSubNiv = 'B'))
       
       --================================================================================
       -- GENERANDO CURSOR DE ALCANCE MENSUAL E INDICADOR SI LE CORRESPONDE INCENTIVO
       --================================================================================      
 
             SELECT A.*,
                           dIniAscRot = C.dIniAscRot,
                           nNroDiaLab = ISNULL(C.nNroDiaLab, 0),
                           dFecIngIns = D.dFecIngIns,
                           cDesNivAna = ISNULL(E.cDesSubNiv, ''),
                           lMarPerInc = CAST(CASE WHEN ISNULL(A.nNotaFinal, 0.00) >= @nNotMinInc
                                                                                 AND ((C.lFlgForCar = 0 AND B.nPorMorAna <= 6)
                                                                                        OR(C.lFlgForCar = 1 AND B.nPorMorAna = 0))
                                                                   THEN 1
                                                                   ELSE 0
                                                             END AS BIT), B.nPorMorAna
             INTO #DATOSINCANA
             FROM SIPDIncPunAlc A
                    LEFT JOIN SIPDIncAlcMen B
                           ON B.cCodPerson = A.cCodPerson
                                  AND B.cCodPeriodo = @x_cCodPeriod
                                  AND B.cTipRegRes = 'FIN'
                    LEFT JOIN #curLisNue C
                           ON C.cCodPerson = A.cCodPerson
                    INNER JOIN SIPMPersonal D
                           ON D.cCodPerson = A.cCodPerson
                    LEFT JOIN #tmpLisColAge F
                           ON A.cCodPerson = F.cCodPerson
                    LEFT JOIN SIPTSubNivSal E
                           ON E.cCodNivel = F.cCodNivel
                                  AND E.cCodSubNiv = F.cCodSubNiv
                                  AND E.nCodPAPApr = dbo.SIP_CodPAPVig_fx()
             WHERE A.cCodPeriodo = @x_cCodPeriod
             ORDER BY nNotaFinal DESC, nSalVenJud DESC
 
       --================================================================================
       -- SE VERIFICA QUE ASESORES EN FORMACION CON MORA MAYOR A 0 NO COMISIONEN
       --================================================================================      
 
             UPDATE A
              SET lMarPerInc=CAST(0 AS BIT)
             FROM #DATOSINCANA A
                    INNER JOIN #curLisNue B
                           ON A.cCodPerson=B.CCODPERSON
             WHERE  B.dIniAscRot >= DATEADD(MONTH, -5, CAST(@x_cCodPeriod + '/01' AS DATETIME))
                           AND A.cCodNivAna IN('03H','05B')
                           AND nPorMorAna>0
                           AND lMarPerInc=1
 
       --================================================================================
       -- SE VERIFICA  SI  TIENEN CARTERA ASIGNADA
       --================================================================================                   
             UPDATE A
             SET lMarPerInc=CAST( CASE WHEN K.lIndAsiCar =1 THEN 1 ELSE 0 END AS BIT)
             FROM #DATOSINCANA A 
                    INNER JOIN KPYMMETANACRE K
                           ON A.cCodPerson=K.cCodUsuAna
                                  AND A.cCodOficin=K.cCodOficin
                                  AND A.cCodPeriodo=K.cCodPeriodo
             WHERE K.lIndAsiCar=1
                    AND nNotaFinal>=@nNotMinInc
       
             SELECT A.*,B.cCodTipPon
             FROM #DATOSINCANA A 
                    INNER JOIN SIPDIncAsiPon B
                           ON A.cCodPerson=B.cCodPerson
                                  AND B.cCodPeriodo=@x_cCodPeriod
             ORDER BY nNotaFinal DESC, nSalVenJud DESC
 
       DROP TABLE #tmpPerAseNeg
       DROP TABLE #tmpLisColAge
       DROP TABLE #INICIO
       DROP TABLE #FIN
       DROP TABLE #DETALLE
       DROP TABLE #CURSORFINAL
       DROP TABLE #curLisNue
       DROP TABLE #DATOSINCANA
