
SELECT * FROM TramosAsesorJunioV04
WHERE Codigo = 'ACOAQU'


SELECT *
FROM PuntajeAsesorJunio2016
WHERE cCodPerson = 'ACOAQU'



SELECT  A.* , 
		B.cCodOficin , Oficina = O.cDesOficin ,	
		B.cCodTipPon, Nivel = B.cDesNivAna , SaldoColocaciones = B.nPunSalCar ,
		CreditosNuevos = B.nPunCreNue , VencidoJudicial = B.nPunVenJud ,
		Vencido8_30 = B.nPunVen830 , CrecimientioClie = B.nPunNumCli , EvalConoc = B.nNotConoci , TotalMora = B.nPunTotMor ,							 		 		    
		NotaParcial = B.nNotParcia , PremiosyCastigo = B.nPremioCas , NotaFinal = B.nNotaFinal , 
		RankingGeneral = B.nPosRnkGen , RankingOficina = B.nPosRnkOfi , MoraContable = B.nPorMorAna ,
		PercibioIncentivo = CASE B.lMarPerInc 
								WHEN 1 THEN 'SI' 
								WHEN 0 THEN 'NO' 
							END ,		
		FechaDesignacion = LEFT(CAST(B.dFecIngIns AS DATE),10)						
FROM TramosAsesorJunioV04 A
	INNER JOIN PuntajeAsesorJunio2016 B
		ON B.cCodPerson = A.Codigo
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GENTOficinas] O 
		ON O.cCodOficin COLLATE SQL_Latin1_General_CP1_CI_AS = B.cCodOficin and O.lConEstado = '1'	
--WHERE A.Codigo = 'EHUARC'


/*

SELECT *
FROM PuntajeAsesorJunio2016
WHERE cCodPerson = 'EHUARC'


----

SELECT *
FROM [HYO00409\HISTORICO].SOFCMACHYO_201606.DBO.KPYMMETANACRE
WHERE cCodPeriodo='2016/06'
	AND cCodUsuAna='ACOAQU'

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


--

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
    
/*
	
DECLARE      @nNotMinInc NUMERIC(9,2),
                    @nNotMinVar NUMERIC(9,2),
                    @nNotMinFij NUMERIC(9,2)
					,@x_cOpcion          CHAR(1),
					@x_cCodPeriod CHAR(7),
					@x_cCodUsuMod CHAR(6),
					@x_nError    CHAR(1)  -- INT OUTPUT 
 
       SET @x_cCodPeriod = '2016/06'
	   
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
                    INNER JOIN SIPDIncPunAlc E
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

*/