Local cAcessorio, nNdos

Select st

** Verifica se foram feitas alterações ao Acessório ou nº interno do dossier
If Not changed("st.u_acess") And Not changed("stobs.u_ndos")
	msg("Não foram feitas alterações ao Acessório ou nº interno do dossier.")
Else
	msg("Foram feitas alterações ao Acessório ou nº interno do dossier.")
Endif



If Not Empty(st.u_acess) And Empty(stobs.u_ndos)
	msg("Tem de selecionar um relatório para o acessório!")
	Return .F.
Else
	If Not Empty(st.u_acess) And Not Empty(stobs.u_ndos)
		cAcessorio = Alltrim(st.u_acess)
		nNdos = stobs.u_ndos

		** Verifica se existem acessórios duplicados
		TEXT TO mSEL TEXTMERGE NOSHOW
            SELECT st.ref
            FROM st (nolock) JOIN stobs ON st.ref = stobs.ref
            WHERE st.u_acess = '<<cAcessorio>>' AND stobs.u_ndos = <<nNdos>>
		ENDTEXT

		**msg(mSEL)
		If u_sqlexec(mSEL, "tmpST")
			If Reccount("tmpST") > 0
				**msg(astr(iif(",U_ACESS,"$sst.camposalterados,.t.,.f.)))
				msg(astr(changed("st.u_acess")))
				msg("Já existe um artigo com o mesmo Acessório e nº interno do dossier! (" + Alltrim(tmpST.ref) + ")")
				Return .F.
			Endif
		Else
			msg("Erro ao consultar a Base de Dados." + Chr(13) + "Contacte o Suporte Técnico.")
			Return .F.
		Endif

	Else
		** Se não existir letra para o Acessório, limpa o campo do nº interno do dossier
		If Empty(st.u_acess) And Not Empty(stobs.u_ndos)
			Replace stobs.u_ndos With 0
		Endif
	Endif
Endif

Return .T.
