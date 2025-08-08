Local nNumDos, mBIStamp, mSel, boNdos

**select bo
**nNumDos = bo.ndos

nNumDos = 0


**msg("faturação de relatórios")
If Wexist("SBO")
	** Vai obter o número do dossier interno que se encontra em memória
	nNumDos = bo.ndos

Endif
** Cursor para colocar as linhas com erros
Create Cursor curErros (num_serie C(50), Erro C(100), stamp C(25))
Do Case

		** Relatório de Manutenção Extintores
	Case !Wexist("SFTAUTO") And nNumDos = 12
		Select ft
		mBIStamp = ""
		If sft.adding Or sft.editing
			Select fi
			Go Top
			mLinha1 = fi.Design
			Scan
				If Not Empty(fi.bistamp)
					mBIStamp = fi.bistamp
					Go Bottom
				Endif
			Endscan
			**msg(mBIStamp)
			Select fi
			Delete All
			Do FTine2in
			Replace fi.Design With mLinha1
			Replace fi.bistamp With mBIStamp
			Do Ftactref
			If Not Empty(mBIStamp)
				mDataO = dtoSql(bi.dataobra)
				TEXT TO mRel NOSHOW TEXTMERGE
					SELECT bi.obrano
					FROM bi
					WHERE bi.bistamp='<<mBIStamp>>'
				ENDTEXT
				u_sqlexec(mRel,"tmpObrano")
				TEXT TO mSel NOSHOW TEXTMERGE
					SELECT DISTINCT
						bi.u_agente AS 'agente',
						bi.binum1 AS 'peso_bruto',
						CONVERT(INT, left(bi.u_codacess, 1)) AS 'codigo_trabalho',
						COUNT(*) AS 'total_ref',
						st.ref
					FROM bi (nolock) JOIN st (nolock) ON bi.u_agente = st.u_agente AND bi.binum1 = st.pbruto AND convert(int, LEFT(bi.u_codacess, 1)) = st.u_codtrab AND CONVERT(int, LEFT(bi.u_codacess,1)) <> 10
					WHERE bi.ndos = 12 AND bi.obrano = <<tmpObrano.obrano>> AND bi.u_agente <> '' AND dataobra = '<<mDataO>>'
					GROUP BY bi.u_agente, bi.binum1, CONVERT(int, left(bi.u_codacess, 1)), st.ref
				ENDTEXT
				**msg(mSel)
				**	fAdicionarErros(12, "pErro")
				If Not u_sqlexec(mSel,"tmpLinhas")
					msg("Erro ao importar os equipamentos, contate o administrador de sistema!")
					Return
				Endif
				Select tmpLinhas
				Go Top
				Scan
					Select fi
					Do FTine2in
					Replace fi.ref With tmpLinhas.ref
					Replace fi.qtt With tmpLinhas.total_ref
					Replace fi.bistamp With mBIStamp
					Do Ftactref
				Endscan
				Do FTTOTS With sft.Euro
				Do U_FTILIQ
				sft.Refresh()
			Else
				Return
			Endif
		Endif
		Select fi
		Go Top
		Select ft

		** Relatório de Manutenção EA
	Case !Wexist("SFTAUTO") And nNumDos=18
		Select ft
		mBIStamp=''
		If sft.adding Or sft.editing
			Select fi
			Go Top
			mLinha1=fi.Design
			Scan
				If Not Empty(fi.bistamp)
					mBIStamp=fi.bistamp
					Go Bottom
				Endif
			Endscan
			Select fi
			Delete All
			Do FTine2in
			Replace fi.Design With mLinha1
			Replace fi.bistamp With mBIStamp
			Do Ftactref
			If Not Empty(mBIStamp)
				mDataO=dtoSql(bi.dataobra)
				TEXT TO mRel NOSHOW TEXTMERGE
						SELECT bi.obrano, bi.rdata
						FROM bi
						WHERE bi.bistamp='<<mBIStamp>>'
				ENDTEXT
				u_sqlexec(mRel,"tmpObrano")
				TEXT TO mSel NOSHOW TEXTMERGE
					SELECT DISTINCT
						CASE
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='M' AND bi.u_modelo='C.C.R.' THEN 7
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='M' AND bi.u_modelo='B.I.T.T.' THEN 8
							wHEN CONVERT(varchar,left(bi.u_codacess,1))='M' AND bi.u_modelo='B.T.G.' THEN 8
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='T' THEN 9
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='I' THEN 10
						ELSE
							100
						END,
						COUNT(*) AS Total,
						st.ref
					FROM bi inner join st ON
						CASE
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='M' AND bi.u_modelo='C.C.R.' THEN 7
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='M' AND bi.u_modelo='B.I.T.T.' THEN 8
							wHEN CONVERT(varchar,left(bi.u_codacess,1))='M' AND bi.u_modelo='B.T.G.' THEN 8
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='T' THEN 9
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='I' THEN 10
						ELSE
							100
						END=st.qttesp
					WHERE bi.ndos=18 AND bi.obrano=<<tmpObrano.obrano>> AND bi.rdata='<<dtoSQL(tmpObrano.rdata)>>'
					GROUP BY
						CASE
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='M' AND bi.u_modelo='C.C.R.' THEN 7
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='M' AND bi.u_modelo='B.I.T.T.' THEN 8
							wHEN CONVERT(varchar,left(bi.u_codacess,1))='M' AND bi.u_modelo='B.T.G.' THEN 8
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='T' THEN 9
							WHEN CONVERT(varchar,left(bi.u_codacess,1))='I' THEN 10
						ELSE
							100
						END,
						st.ref
				ENDTEXT
				u_sqlexec(mSel,"tmpLinhas")
				Select tmpLinhas
				Go Top
				Scan
					Select fi
					Do FTine2in
					Replace fi.ref With tmpLinhas.ref
					Replace fi.qtt With tmpLinhas.Total
					Replace fi.bistamp With mBIStamp
					Do Ftactref
				Endscan
				Do FTTOTS With sft.Euro
				Do U_FTILIQ
				sft.Refresh()
			Else
				Return
			Endif
		Endif
		Select fi
		Go Top
		Select ft

		** Relatórios de Manutenção SADI/SADEI/BLOCO AUT/GÁS / PCF / Cortina de Fogo
	Case !Wexist("SFTAUTO") And (nNumDos = 24 Or nNumDos = 22 Or nNumDos = 25 Or nNumDos = 26 Or nNumDos = 27 Or nNumDos = 28)
		Select ft
		mBIStamp = ""
		If sft.adding Or sft.editing
			Select fi
			Go Top
			mLinha1 = fi.Design
			Scan
				If Not Empty(fi.bistamp)
					mBIStamp=fi.bistamp
					Go Bottom
				Endif
			Endscan
			Select fi
			Delete All
			Do FTine2in
			Replace fi.Design With mLinha1
			Replace fi.bistamp With mBIStamp
			Do Ftactref
			**Central para o RM SADEI
			If nNumDos = 22
				Do FTine2in
				Replace fi.ref With bo3.u_ref
				Replace fi.Design With "CENTRAL"
				Replace fi.bistamp With mBIStamp
				Do Ftactref
			Endif
			If Not Empty(mBIStamp)
				mDataO=dtoSql(bi.dataobra)
				TEXT TO mRel NOSHOW TEXTMERGE
					SELECT bi.obrano
					FROM bi
					WHERE bi.bistamp='<<mBIStamp>>'
				ENDTEXT
				u_sqlexec(mRel,"tmpObrano")
				TEXT TO mSel NOSHOW TEXTMERGE
					SELECT u_ref, COUNT(*) as 'Total'
					FROM bi (nolock) join bi2 (nolock) on bi.bistamp=bi2.bi2stamp
					WHERE bi.ndos=<<nNumDos>> and bi.obrano=<<tmpObrano.obrano>> and dataobra='<<mDataO>>'
					GROUP BY bi2.u_ref
				ENDTEXT
				u_sqlexec(mSel,"tmpLinhas")
				Select tmpLinhas
				Go Top
				Scan
					Select fi
					Do FTine2in
					Replace fi.ref With tmpLinhas.u_ref
					Replace fi.qtt With tmpLinhas.Total
					Replace fi.bistamp With mBIStamp
					Do Ftactref
				Endscan
				Do FTTOTS With sft.Euro
				Do U_FTILIQ
				Select fi
				Go Top
				sft.Refresh()
			Else
				Return
			Endif
		Endif
		Select fi
		Go Top
		Select ft
	Otherwise
		Return
Endcase
Select curErros
If  Reccount("curErros") > 0
	**regua(2)
	msg("Existem linhas com erros, vai ser gerado um ficheiro xls!!")
	listtoexcel("curErros", "Lista de erros:")
	fecha("curErros")
	**fecha("xlsResults")
	**SQLDisconnect(lnSQLHand)
	Return
Endif

** Função para adicionar registo com erro
Function fAdicionarErros(pLinha, pErro)
	Select curErros
	Append Blank
	Replace	curErros.Linha	With pLinha
	Replace	curErros.Erro	With pErro
	Return .T.
Endfunc
