



--CREATE PROCEDURE Kpy_LisEvaSolMes_SP
DECLARE 
       @x_cCodSol          CHAR(10) ,
       @x_cCodOficin CHAR(3),
       @x_nTipCon          CHAR(1) , 
       @x_nNumEvaMes INT ,  
       @x_cCodClient CHAR(12)
/*
AS
BEGIN
*/

SET @x_cCodSol    = '0060069242'
SET @x_cCodOficin = '006'
SET @x_nTipCon    = 'E'
SET @x_nNumEvaMes = 1522086
SET @x_cCodClient = '107011829695'


       SET NOCOUNT ON
       IF @x_nTipCon = 'S'
             BEGIN
                    SELECT 
                           Modo = CASE WHEN EVA.cCOdSolCre IS NULL THEN 'I' ELSE 'U' End , 
                           cCodSolCre = ISNULL(EVA.cCodSolCre,''), 
                           dFecEvaCre = dFecEvaCre, 
                           nIndConCod = ISNULL(nIndConCod,0), 
                           nIndFiador = ISNULL(nIndFiador,0), 
                           nTipCamFij = ISNULL(nTipCamFij,0), 
                           dFecPriPag = dFecPriPag, 
                           dFecIniFlu = dFecIniFlu, 
                           cUbigeoNeg = ISNULL(cUbigeoNeg,''), 
                           cObsScorin = ISNULL(cObsScorin,''), 
                           cObsFortal = ISNULL(cObsFortal,''), 
                           cObsDebili = ISNULL(cObsDebili,''), 
                           cObsLiquid = ISNULL(cObsLiquid,''), 
                           cObsSolven = ISNULL(cObsSolven,''), 
                           cObsRotCap = ISNULL(cObsRotCap,''), 
                           cObsRenAct = ISNULL(cObsRenAct,''), 
                           cObsCicFin = ISNULL(cObsCicFin,''), 
                           cObsApaFin = ISNULL(cObsApaFin,''), 
                           cObsDatGen = ISNULL(cObsDatGen,''), 
                           cObsProOtr = ISNULL(cObsProOtr,''), 
                           cObsPolFin = ISNULL(cObsPolFin,''), 
                           cObsContin = ISNULL(cObsContin,''), 
                           cObsCenRie = ISNULL(cObsCenRie,''), 
                           cObsSobree = ISNULL(cObsSobree,''), 
                           nIndImpObs = ISNULL(nIndImpObs,0), 
                           nSalTotDeu = ISNULL(nSalTotDeu,0), 
                           EVC.cCodOficin,
                           C.cNomEmp,
                           C.cDirEmp,
                           D.cNomDepart,
                           E.cNomProvin,
                           F.cNomDistri,
                           G.cNomZona,
                           cDesConven = ISNULL(H.cDesConven, ''),
                           cDesMotSol = ISNULL(I.cdescorta, ''),
                           cDocIdeCony = ISNULL(K.cNroDocIde, ''),
                           cDesConLab = ISNULL(L.cDesConLab, ''),
                           dfecPriPag = dfecPriPag,
                           cDesNivRie = ISNULL(N.cDesNivRie,''),
                           cNomDepCli = ISNULL(P.cNomDepart, ''),
                           cNomProCli = ISNULL(Q.cNomProvin, ''),
                           cNomDisCli = ISNULL(R.cNomDistri, ''),
                           cNomZonCli = ISNULL(S.cNomZona, ''),
                           cNomFrmEva = ISNULL(T.cNomFrmEva, ''),
                           nIngMinSol = ISNULL(T.nIngMinSol,0), 
                           nIngMinDol = ISNULL(T.nIngMinDol,0), 
                           nLimIngBru = ISNULL(T.nLimIngBru,0),
                           cDesTipAct = ISNULL(V.cDesTipAct, ''),
                           cDesTipCre, cDesSubTip, cDesProCre, cDesSubCre, U.cDesTipMon, 
                           cDesmonApr = W.cDesTipMon,
                           dFecVisita = dFecVisita,
                           nAspCuaLoc = ISNULL(nAspCuaLoc,0),
                           cAspTieLoc = ISNULL(cAspTieLoc, ''),
                           cAspExpAct = ISNULL(cAspExpAct, ''),
                           cHorDedAct = ISNULL(cHorDedAct, ''),
                           cEstMesBue = ISNULL(cEstMesBue, ''),
                           cEstMesMal = ISNULL(cEstMesMal, ''),
                           nAspNroTrab = ISNULL(nAspNroTrab, 0),
                           cHorAteNeg = ISNULL(cHorAteNeg, ''),
                           nAspNroDep = ISNULL(nAspNroDep, 0),
                           cObsComUef = ISNULL(cObsComUef, ''),
                           nMonProSol = ISNULL(B.nMonProSol, 0),
                           nCouProSol = ISNULL(B.nCouProSol, 0),
                           nTazProSol = ISNULL(B.nTazProSol, 0),
                           nCuoAprSol = ISNULL(EVC.nCuoAprSol, 0),
                           cgirnegeva = ISNULL(B.cgirnegeva,''),
                           lIndMicMic = CAST (ISNULL(B.lIndMicMic,0) AS BIT),
                           nEvaTipGar = ISNULL(B.nEvaTipGar, 0),
                           nEvaCatRie = ISNULL(B.nEvaCatRie, 0),   
                           nEvaNumCuo = ISNULL(B.nEvaNumCuo, 0),
                           cEvaComSus = ISNULL(B.cEvaComSus, ''),
                           cEvaDesRie = ISNULL(CASE WHEN B.nEvaCatRie = '0'  THEN 'NORMAL'
                                                                   WHEN B.nEvaCatRie = '1'  THEN 'CPP'  
                                                                   WHEN B.nEvaCatRie = '2'  THEN 'DEFICIENTE'
                                                                   WHEN B.nEvaCatRie = '3'  THEN 'DUDOSO'     
                                                                   ELSE 'PERDIDA' END, ''),
 
 
                           B.nNumEvaMes, A.cCodClient, A.cCodtipCre, EVC.cCodEstEva, CAST(0 AS NUMERIC(14,2))  AS nValExcCre,
 
                           lIndRevCre = CONVERT(BIT, ISNULL(lIndRevCre,0)), nNumEvaRev = ISNULL(nNumEvaRev,0),
                           B.nLiqActPas,
                           B.nSolPat,
                           B.nRotCapTra,
                           B.nRenAct,
                           B.nRotInv,
                           B.nAplFin,
                           nValPresup = ISNULL(B.nValPresup,0.00),
                           nMonFinCma = ISNULL(B.nMonFinCma,0.00),
                           nMonFinCli = ISNULL(B.nMonFinCli,0.00),
                           cCodbiepag = ISNULL(TIPBIE.cCodbiepag,'1'),
                           cDesbiepag = ISNULL(TIPBIE.cDesbiepag,'Presupuesto de Obra')
 
                    FROM KpyMSolicitud A 
                           LEFT JOIN (SELECT TOP 1 cCodSolCre,nNumEvaMes FROM KpyDEvaSolici
 
                                                         WHERE cCodSolCre = @x_cCodSol) EVA 
                                  ON A.cCodSolCre = EVA.cCodSolCre
                           LEFT JOIN KpyMEvaClient EVC 
                                  ON EVC.nNumEvaMes = EVA.nNumEvaMes      
                           LEFT JOIN KpyMEvaSolMes B
                                  ON EVC.nNumEvaMes = B.nNumEvaMes  
                           LEFT JOIN KPYTTipBiepag TIPBIE    
                                  ON B.cCodbiepag = TIPBIE.cCodbiepag     
 
                           LEFT JOIN (SELECT cCodCliente,
 
                                                        cCodDepart = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 11,2),
 
                                                        cCodDistri = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 13,2),
 
                                                        cCodProvin = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 15,2),
 
                                                        cCodzona = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 17,3),
 
                                                        cDirEmp = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 21,256),
 
                                                        cNomEmp = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cNomEmp), 21,256),
 
                                                        cCodConLab = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cCodConLab), 21,20)
                                         
										 FROM CmachyoCli..CliDFueIngreso A
                                         WHERE A.cCodCliente = @x_cCodClient
                                                      AND cCodTipFin = 'I'
                                           GROUP BY A.cCodCliente) C
                                  On A.cCodClient = C.cCodCliente
                           LEFT JOIN GentDepartame D
                                  ON C.cCodDepart = D.cCodDepart
                           LEFT JOIN GentProvincia E
                                  ON C.cCodDepart = E.cCodDepart
                                        AND C.cCodProvin = E.cCodProvin
                           LEFT JOIN GentDistrito F
                                  ON C.cCodDepart = F.cCodDepart
                                        AND C.cCodProvin = F.cCodProvin
                                        AND C.cCodDistri = F.cCodDistri
                           LEFT JOIN GentZona G
                                  ON C.cCodDepart = G.cCodDepart
                                        AND C.cCodProvin = G.cCodProvin
                                        AND C.cCodDistri = G.cCodDistri
                                        AND C.cCodZona = G.cCodZona
                           LEFT JOIN KpyMConvenios H
                                  ON A.cCodConVen = H.cCodConven
                           LEFT JOIN KPYTMotSolici I
                                  ON A.cCodMotSol = I.cCodMotSol
                           LEFT JOIN CmachyoCli..CliMPernat J
                                  On A.cCodClient = J.cCodCliente
                           LEFT JOIN CmachyoCli..ClimClientes K
                                  ON J.cCodConyug = K.cCodCliente
                           LEFT JOIN GENTConLaboral L ---
                                  ON C.cCodConLab = L.cCodConLab
                           LEFT JOIN KpyMScorinCre M
                                  ON A.nNumScoCli= M.nNumScoCli
                           LEFT JOIN KpytNivRieSco N
                                  ON M.nTotaScore Between N.nScoIniNiv And N.nScoFinNiv
                                        AND M.cModeScore = N.cCodTipMod
                                        AND N.lEstNivRie = 1
                                        AND A.cCodTipcre Like N.cCodTipcre
                                        AND A.cCodProduc Like RTRIM(N.cCodProduc)
                           LEFT JOIN CmachyoCli..CliMDirecc O
                                  ON A.cCodclient = O.cCodCliente
                                        AND O.bDirPredet = 1
                                        AND O.lEstDirecc = 1       
                           LEFT JOIN GentDepartame P
                                  ON O.cCodDepart = P.cCodDepart
                           LEFT JOIN GentProvincia Q
                                  ON O.cCodDepart = Q.cCodDepart
                                        AND O.cCodProvin = Q.cCodProvin
                           LEFT JOIN GentDistrito R
                                  ON O.cCodDepart = R.cCodDepart
                                        AND O.cCodProvin = R.cCodProvin
                                        AND O.cCodDistri = R.cCodDistri
                           LEFT JOIN GentZona S
                                  ON O.cCodDepart = S.cCodDepart
                                        AND O.cCodProvin = S.cCodProvin
                                        AND O.cCodDistri = S.cCodDistri
                                        AND O.cCodZona = S.cCodZona
                           LEFT JOIN KpyTSubTipCre T
                                  ON A.cCodTipCre = T.cCodTipcre
                                        AND A.cCodProduc = T.cCodProduc
                                        AND A.cCodSubPro = T.cCodSubPro
                                        AND T.lEstado=1
                           LEFT JOIN GentMoneda U
                                  ON A.cCodMoneda = U.cCodTipmon
                           LEFT JOIN KPYTTipActSco V
                                  ON A.ccodtipact =  V.cTipActScO
                                        AND V.CCODOFICIN = @x_cCodOficin
                           LEFT JOIN GentMoneda W
                                  ON A.cMonedaApr  = W.cCodTipmon
                    WHERE A.cCodSolCre = @x_cCodSol
             END
       ELSE
             BEGIN
                    BEGIN
                           SELECT 
                                  Modo = CASE WHEN EVA.cCOdSolCre IS NULL 
                                                      THEN 'I'
                                                      ELSE 'U'
                                               END , 
                                  cCodSolCre = ISNULL(EVA.cCodSolCre,''), 
                                  dFecEvaCre = dFecEvaCre, 
                                  nIndConCod = ISNULL(nIndConCod,0), 
                                  nIndFiador = ISNULL(nIndFiador,0), 
                                  nTipCamFij = ISNULL(nTipCamFij,0), 
                                  dFecPriPag = dFecPriPag, 
                                  dFecIniFlu = dFecIniFlu, 
                                  cUbigeoNeg = ISNULL(cUbigeoNeg,''), 
                                  cObsScorin = ISNULL(cObsScorin,''), 
                                  cObsFortal = ISNULL(cObsFortal,''), 
                                  cObsDebili = ISNULL(cObsDebili,''), 
                                  cObsLiquid = ISNULL(cObsLiquid,''), 
                                  cObsSolven = ISNULL(cObsSolven,''), 
                                  cObsRotCap = ISNULL(cObsRotCap,''), 
                                  cObsRenAct = ISNULL(cObsRenAct,''), 
                                  cObsCicFin = ISNULL(cObsCicFin,''), 
                                  cObsApaFin = ISNULL(cObsApaFin,''), 
                                  cObsDatGen = ISNULL(cObsDatGen,''), 
                                  cObsProOtr = ISNULL(cObsProOtr,''), 
                                  cObsPolFin = ISNULL(cObsPolFin,''), 
                                  cObsContin = ISNULL(cObsContin,''), 
                                  cObsCenRie = ISNULL(cObsCenRie,''), 
                                  cObsSobree = ISNULL(cObsSobree,''), 
                                  nIndImpObs = ISNULL(nIndImpObs,0), 
                                  nSalTotDeu = ISNULL(nSalTotDeu,0), 
                                  EVC.cCodOficin,
                                  C.cNomEmp,
                                  C.cDirEmp,
                                  D.cNomDepart,
                                  E.cNomProvin,
                                  F.cNomDistri,
                                  G.cNomZona,
                                  cDesConven = ISNULL(H.cDesConven, ''),
                                  cDesMotSol = ISNULL(I.cdescorta, ''),
                                  cDocIdeCony = ISNULL(K.cNroDocIde, ''),
                                  cDesConLab = ISNULL(L.cDesConLab, ''),
                                  dfecPriPag = dfecPriPag,
                                  cDesNivRie = ISNULL(N.cDesNivRie,''),
                                  cNomDepCli = ISNULL(P.cNomDepart, ''),
                                  cNomProCli = ISNULL(Q.cNomProvin, ''),
                                  cNomDisCli = ISNULL(R.cNomDistri, ''),
                                  cNomZonCli = ISNULL(S.cNomZona, ''),
                                  cNomFrmEva = ISNULL(T.cNomFrmEva, ''),
                                  nIngMinSol = ISNULL(T.nIngMinSol,0), 
                                  nIngMinDol = ISNULL(T.nIngMinDol,0), 
                                  nLimIngBru = ISNULL(T.nLimIngBru,0),
                                  cDesTipAct = ISNULL(V.cDesTipAct, ''),
                                  cDesTipCre, cDesSubTip, cDesProCre, cDesSubCre, U.cDesTipMon, 
                                  cDesmonApr = W.cDesTipMon,
                                  dFecVisita = dFecVisita,
                                  nAspCuaLoc = ISNULL(nAspCuaLoc,0),
                                  cAspTieLoc = ISNULL(cAspTieLoc, ''),
                                  cAspExpAct = ISNULL(cAspExpAct, ''),
                                  cHorDedAct = ISNULL(cHorDedAct, ''),
                                  cEstMesBue = ISNULL(cEstMesBue, ''),
                                  cEstMesMal = ISNULL(cEstMesMal, ''),
                                  nAspNroTrab = ISNULL(nAspNroTrab, 0),
                                  cHorAteNeg = ISNULL(cHorAteNeg, ''),
                                  nAspNroDep = ISNULL(nAspNroDep, 0),
                                  cObsComUef = ISNULL(cObsComUef, ''),
                                  nMonProSol = ISNULL(B.nMonProSol, 0),
                                  nCouProSol = ISNULL(B.nCouProSol, 0),
                                  nTazProSol = ISNULL(B.nTazProSol, 0),
                                  nCuoAprSol = ISNULL(EVC.nCuoAprSol, 0),
                                  cgirnegeva = ISNULL(B.cgirnegeva,''),
                                  lIndMicMic = CAST (ISNULL(B.lIndMicMic,0) AS BIT),
                                  nEvaTipGar = ISNULL(B.nEvaTipGar, 0),
                                  nEvaCatRie = ISNULL(B.nEvaCatRie, 0),   
                                  nEvaNumCuo = ISNULL(B.nEvaNumCuo, 0),
                                  cEvaComSus = ISNULL(B.cEvaComSus, ''),
                                  cEvaDesRie = ISNULL(CASE WHEN B.nEvaCatRie = '0'  THEN 'NORMAL'
                                                                          WHEN B.nEvaCatRie = '1'  THEN 'CPP'   
                                                                          WHEN B.nEvaCatRie = '2'  THEN 'DEFICIENTE'
                                                                          WHEN B.nEvaCatRie = '3'  THEN 'DUDOSO' 
                                                                          ELSE 'PERDIDA' END, ''),
                                  B.nNumEvaMes, EVC.cCodClient, A.cCodtipCre, EVC.cCodEstEva, CAST(0 AS NUMERIC(14,2))  AS nValExcCre,
 
                                  lIndRevCre = CONVERT(BIT, ISNULL(lIndRevCre,0)), nNumEvaRev = ISNULL(nNumEvaRev,0),
                                  B.nLiqActPas,
                                  B.nSolPat,
                                  B.nRotCapTra,
                                  B.nRenAct,
                                  B.nRotInv,
                                  B.nAplFin,
                                  nValPresup = ISNULL(B.nValPresup,0.00),
                                  nMonFinCma = ISNULL(B.nMonFinCma,0.00),
                                  nMonFinCli = ISNULL(B.nMonFinCli,0.00),
                                  cCodbiepag = ISNULL(TIPBIE.cCodbiepag,'1'),
                                  cDesbiepag = ISNULL(TIPBIE.cDesbiepag,'Presupuesto de Obra')
                           FROM KpyMEvaClient EVC 
                                  INNER JOIN (SELECT TOP 1 cCodSolCre,nNumEvaMes 
                                                   FROM KpyDEvaSolici
                                                      WHERE nNumEvaMes = @x_nNumEvaMes) EVA
                                        ON EVC.nNumEvaMes = EVA.nNumEvaMes      
                                  LEFT JOIN KpyMSolicitud A
                                        ON A.cCodSolCre = EVA.cCodSolCre                                    
                                  LEFT JOIN KpyMEvaSolMes B
                                        ON EVC.nNumEvaMes = B.nNumEvaMes  
                                  LEFT JOIN KPYTTipBiepag TIPBIE    
                                        ON B.cCodbiepag = TIPBIE.cCodbiepag     
 
                                  LEFT JOIN (SELECT cCodCliente,
 
                                                               cCodDepart = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 11,2),
 
                                                               cCodDistri = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 13,2),
 
                                                               cCodProvin = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 15,2),
 
                                                               cCodzona = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 17,3),
 
                                                               cDirEmp = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cDirEmp), 21,256),
 
                                                               cNomEmp = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cNomEmp), 21,256),
 
                                                               cCodConLab = SUBSTRING(MAX(CONVERT(VARCHAR(10),dFecRegFin,120)+cCodDepart+a.cCodDistri+cCodProvin+cCodZona+a.cCodConLab), 21,20)
                                                  FROM CmachyoCli..CliDFueIngreso A
                                                  WHERE A.cCodCliente = @x_cCodClient
                                                             And cCodTipFin = 'I'
                                                  GROUP BY A.cCodCliente) C
                                      On A.cCodClient = C.cCodCliente 
                                  left Join GentDepartame D                
 
                                        On C.cCodDepart = D.cCodDepart
                                  Left Join GentProvincia E
                                        On C.cCodDepart = E.cCodDepart
                                        And C.cCodProvin = E.cCodProvin
                                  Left Join GentDistrito F
                                        On C.cCodDepart = F.cCodDepart
                                        And C.cCodProvin = F.cCodProvin
                                        And C.cCodDistri = F.cCodDistri
                                  Left Join GentZona G
                                        On C.cCodDepart = G.cCodDepart
                                        And C.cCodProvin = G.cCodProvin
                                        And C.cCodDistri = G.cCodDistri
                                        And C.cCodZona = G.cCodZona
                                  Left Join KpyMConvenios H
                                        On A.cCodConVen = H.cCodConven
                                  Left Join KPYTMotSolici I
                                        On A.cCodMotSol = I.cCodMotSol
                                  Left Join CmachyoCli..CliMPernat J
                                        On A.cCodClient = J.cCodCliente
                                  Left Join CmachyoCli..ClimClientes K
                                        On J.cCodConyug = K.cCodCliente
                                  Left Join GENTConLaboral L  --- 
                                        On C.cCodConLab = L.cCodConLab
                                  Left Join KpyMScorinCre M
                                        On A.nNumScoCli= M.nNumScoCli
                                  Left Join KpytNivRieSco N
                                        On M.nTotaScore Between N.nScoIniNiv And N.nScoFinNiv
                                        And M.cModeScore = N.cCodTipMod
                                        And N.lEstNivRie = 1
                                        And A.cCodTipcre Like N.cCodTipcre
                                        And A.cCodProduc Like RTRIM(N.cCodProduc)
                                  Left Join CmachyoCli..CliMDirecc O
                                        On A.cCodclient = O.cCodCliente
                                        And O.bDirPredet = 1
                                        And O.lEstDirecc = 1       
                                  Left Join GentDepartame P
                                        On O.cCodDepart = P.cCodDepart
                                  Left Join GentProvincia Q
                                        On O.cCodDepart = Q.cCodDepart
                                        And O.cCodProvin = Q.cCodProvin
                                  Left Join GentDistrito R
                                        On O.cCodDepart = R.cCodDepart
                                        And O.cCodProvin = R.cCodProvin
                                        And O.cCodDistri = R.cCodDistri
                                  Left Join GentZona S
                                        On O.cCodDepart = S.cCodDepart
                                        And O.cCodProvin = S.cCodProvin
                                        And O.cCodDistri = S.cCodDistri
                                        And O.cCodZona = S.cCodZona
                                  Left Join KpyTSubTipCre T
                                        On A.cCodTipCre = T.cCodTipcre
                                        And A.cCodProduc = T.cCodProduc
                                        And A.cCodSubPro = T.cCodSubPro
                                        AND T.lEstado=1
                                  Left Join GentMoneda U
                                        On A.cCodMoneda = U.cCodTipmon
                                  Left Join KPYTTipActSco V
                                        On A.ccodtipact =  V.cTipActScO
                                        AND V.CCODOFICIN = @x_cCodOficin
                                  Left Join GentMoneda W
                                        On A.cMonedaApr  = W.cCodTipmon
                           Where B.nNumEvaMes = @x_nNumEvaMes                                               
                    END
             END           
--END
