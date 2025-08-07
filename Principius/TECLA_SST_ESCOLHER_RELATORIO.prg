If sst.editing
    TEXT TO mSEL TEXTMERGE NOSHOW
        SELECT ndos, nmdos
        FROM ts (nolock)
        WHERE ndos IN(12, 18, 24, 25, 26, 27, 28)
        ORDER BY nmdos
    ENDTEXT

    if u_sqlexec(mSEL, "tmpTS")
        If Reccount("tmpTS") > 0
            n_Col = 2
            n_Aux = 0
            Declare list_tit(n_Col),list_cam(n_Col),list_tam(n_Col),list_tag(n_Col),list_pic(n_Col),list_ali(n_Col)

            n_Aux = n_Aux + 1
            list_tit(n_Aux) = "Documento"
            list_cam(n_Aux) = "tmpTS.nmdos"
            list_pic(n_Aux) = ""
            list_tam(n_Aux) = 8*8
            list_tag(n_Aux) = ""
            list_ali(n_Aux) = 0

            n_Aux = n_Aux + 1
            list_tit(n_Aux) = "Nº dossier"
            list_cam(n_Aux) = "tmpTS.ndos"
            list_pic(n_Aux) = ""
            list_tam(n_Aux) = 8*4
            list_tag(n_Aux) = ""
            list_ali(n_Aux) = 0
            
            m.escolheu = .F.
            Browlist('Relatórios','tmpTS','meubrowlista',.f.,.f.,.f.,.f.,.f.,,.t.,.f.,,,,.f.,.t.,.f.)

            ** Se escolheu um registo no Browlist é feito um requery ao BO (Dossiers Internos) e abre um novo Dossier Interno
            If m.escolheu
                **Replace st.u_acess With Upper(Alltrim(st.u_acess))
                Replace stobs.u_ndos With tmpTS.ndos

                sst.refresh
            Endif
        Else
            msg("Não foram encontrados relatórios!")
        Endif
    else
        Messagebox("Erro ao consultar a Base de Dados." + Chr(13) + "Contacte o Suporte Técnico.", 0+16, "Erro")
    Endif
Else
    msg("Tem de estar em modo de edição para poder escolher um relatório.")
Endif