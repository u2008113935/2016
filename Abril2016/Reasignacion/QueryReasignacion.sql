/*
SELECT TOP 10 *
FROM KPYDSolReasignac
*/

SELECT *
FROM KPYDSolReasignac
WHERE  cnrosolrea IN ('1834','1871','1885')
		--ccodoficin = '013'
		--AND 
		--dfecregsol >= '2016-04-04' AND dfecregsol <= '2016-04-06'
		--AND cusumodsol = 'JPOMAP'
ORDER BY cnrosolrea, dfecregsol, dfecmodsol



SELECT TOP 5 *
FROM KPYMSolReasignac


SELECT *
FROM KPYMSolReasignac
WHERE --cnrosolrea = '1885' AND 
		ccodoficin = '013' AND ccodusuapr = 'JPOMAP'




	--==============================================================================================
	--	VALIDAR CARGO DE USUARIO SEA SUBGERENTE
	--==============================================================================================


	BEGIN TRANSACTION
		--==============================================================================================
		--	APROBAR MAESTRO DE REASIGNACIONES
		--==============================================================================================
		UPDATE KPYMSolReasignac
		SET	ccodestsol	=	'A',
			ccodusuapr	=	@x_cCodUsuApr,
			dfecregapr	=	GETDATE(),
			cusumodsol	=	@x_cCodUsuApr,
			dfecmodsol	=	GETDATE()
		WHERE cnrosolrea = @x_cnrosolrea

		IF @@ERROR <> 0
		BEGIN
			RETURN
		END
		
		--==============================================================================================
		--	APROBAR DETALLE DE REASIGNACIONES
		--==============================================================================================
		UPDATE KPYDSolReasignac
		SET		ccodestsol	=	'A',
				cusumodsol	=	@x_cCodUsuApr,
				dfecmodsol	=	GETDATE()
		WHERE cnrosolrea = @x_cnrosolrea
		
		IF @@ERROR <> 0
		BEGIN
			RETURN
		END
			
	COMMIT TRANSACTION
	
	
END



SELECT A.*, B.cDesOficin, C.cNomUsuAdm,	D.cdesestsol
FROM  KPYMSolReasignac A (NOLOCK)
	INNER JOIN GENTOficinas B
		ON B.cCodOficin = A.ccodoficin
	INNER JOIN ADMMUsuario C (NOLOCK)
		ON C.cCodUsuAdm = A.ccodususol
	INNER JOIN KPYTEstSolRea D (NOLOCK)
		ON D.ccodestsol = A.ccodestsol
WHERE A.ccodoficin = @x_cCodOficin
		AND A.ccodestsol LIKE @x_cCadEstSol
		AND CAST(A.dfecregsol AS DATE) BETWEEN @x_dFecIniSol AND @x_dFecFinSol



SELECT *
FROM KPYMSolReasignac 
WHERE ccodusuapr = 'JPOMAP' AND dfecregsol >= '2016-04-02'
ORDER BY dfecregapr ASC


SELECT * FROM KPYTEstSolRea

SELECT * 
FROM ADMMUsuario
--WHERE cCodOfiAdm = '013'
ORDER BY dFecModUsu

---------------------------------------------------------------------------------------



BEGIN
	SET NOCOUNT ON
	DECLARE @cTipReaCre CHAR(1)
	SELECT @cTipReaCre = cTipReaCre
	FROM KPYMSolReasignac
	WHERE cnrosolrea = @x_cnrosolrea

	IF @cTipReaCre = '3'
	BEGIN
		SELECT	MAX(A.cnrosolrea)	AS cnrosolrea
			,	A.ccodanades
			,	F.cNomPerson
			,	E.cDesTipCre
			,	SUM(C.nMonSalNor)	AS	nMonSalNor
			,	SUM(C.nMonSalVen)	AS	nMonSalVen
			,	COUNT(A.ccodctacre)	AS	nNroCredit
			,	COUNT(DISTINCT G.cCodCliente) AS nNroClient
			,	MAX(M.cMotivoRea)	AS	cMotivoRea
		FROM KPYDSolReasignac A (NOLOCK)
			INNER JOIN KPYMSolReasignac M
				ON M.cnrosolrea = A.cnrosolrea
			INNER JOIN KPYMCRECONVEN B (NOLOCK)
				ON B.cCodCtaCre = A.ccodctacre
			LEFT JOIN KPYHSalCarTot C (NOLOCK)
				ON C.cCodCtaCre = A.ccodctacre	
				AND C.dFecProces = DATEADD(day,-1,CONVERT(CHAR(6),M.dfecregsol,112) + '01')
			INNER JOIN GENTTipCambio D (NOLOCK)
				ON D.dFecTipCam = C.dFecProces+1
			INNER JOIN KPYTTipCredit E (NOLOCK)
				ON E.cCodTipCre = B.cCodTipCre
			INNER JOIN SIPMPersonal F (NOLOCK)
				ON F.cCodPerson = A.ccodanades
			INNER JOIN GENMCreCli G (NOLOCK)
				ON G.cCodCtaCre = A.ccodctacre
		WHERE A.cnrosolrea = '1885' --@x_cnrosolrea
		AND A.ccodestsol in ('E','S')
		GROUP BY A.ccodanades
			,	F.cNomPerson
			,	E.cDesTipCre
	END
	
	IF @cTipReaCre IN ('1','2')
	BEGIN

	DECLARE @cTipReaCre CHAR(1)
		SELECT	MAX(A.cnrosolrea)	AS cnrosolrea
			,	A.ccodanades
			,	F.cNomPerson
			,	E.cDesTipCre
			,	SUM(C.nMonSalNor)	AS	nMonSalNor
			,	SUM(C.nMonSalVen)	AS	nMonSalVen
			,	COUNT(A.ccodctacre)	AS	nNroCredit
			,	COUNT(DISTINCT G.cCodCliente) AS nNroClient
			,	MAX(M.cMotivoRea)	AS	cMotivoRea
		FROM KPYDSolReasignac A (NOLOCK)
			INNER JOIN KPYMSolReasignac M
				ON M.cnrosolrea = A.cnrosolrea
			INNER JOIN KPYMCRECONVEN B (NOLOCK)
				ON B.cCodUsuAna = A.ccodanaori
				AND B.cCodCtaCre =	CASE
										WHEN @cTipReaCre = '1' THEN A.ccodctacre
										ELSE B.cCodCtaCre
									END
			LEFT JOIN KPYHSalCarTot C (NOLOCK)
				ON C.cCodCtaCre = B.ccodctacre	
				AND C.dFecProces = DATEADD(DAY,-1,CONVERT(CHAR(6),M.dfecregsol,112) + '01')
			INNER JOIN GENTTipCambio D (NOLOCK)
				ON D.dFecTipCam = C.dFecProces + 1
			INNER JOIN KPYTTipCredit E (NOLOCK)
				ON E.cCodTipCre = B.cCodTipCre
			INNER JOIN SIPMPersonal F (NOLOCK)
				ON F.cCodPerson = A.ccodanades
			INNER JOIN GENMCreCli G (NOLOCK)
				ON G.cCodCtaCre = B.ccodctacre
		WHERE A.cnrosolrea = '1885' --@x_cnrosolrea
		AND A.ccodestsol IN ('E','S')
		GROUP BY A.ccodanades
			,	F.cNomPerson
			,	E.cDesTipCre
	END
END



SELECT D.nNroRegist, D.ccodctacre, D.ccodanaori, D.ccodanades, D.nmonsalcap,
			C.cNomCliente, cNomUsuOri = UO.cNomUsuAdm, cNomUsuDes = UD.cNomUsuAdm, K.cEstCreCon, E.cDescriEst
FROM KPYDSolReasignac D
	LEFT JOIN KPYMCRECONVEN K ON K.cCodCtaCre = D.ccodctacre
	INNER JOIN KPYTEstCreCon E ON E.cEstCreCon = K.cEstCreCon
	LEFT JOIN GENMCreCli G ON G.cCodCtaCre = D.ccodctacre
	LEFT JOIN CMACHYOCLI_MANIANA.DBO.CLIMClientes C ON G.cCodCliente = C.cCodCliente
	LEFT JOIN ADMMUsuario UO ON UO.cCodUsuAdm = D.ccodanaori
	LEFT JOIN ADMMUsuario UD ON UD.cCodUsuAdm = D.ccodanades
WHERE cnrosolrea	= '1885'	--@x_cnrosolrea
ORDER BY D.nNroRegist


	SELECT ccodanaori, ccodanades, *
	FROM KPYDSolReasignac 
	WHERE cnrosolrea = '1885'
	ORDER BY nNroRegist


	SELECT *
	FROM ADMMUsuario
	WHERE cCodUsuAdm = 'ASANDO'


	SELECT *
	FROM KPYTEstCreCon


SELECT	* --ccodestsol,			cdesestsol,			lestado
FROM  KPYTEstSolRea
WHERE ccodestsol LIKE @x_cCadEstSol
