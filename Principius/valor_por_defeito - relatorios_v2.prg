Local nNumDos, mBIStamp, mSel, boNdos

nNumDos = 0

** Vai obter o número interno do dossier que se encontra em memória
If Wexist("SBO")
	nNumDos = bo.ndos   
else
    messagebox("Não foi encontrado nenhum dossier interno em memória." + chr(13) + "Contate o suporte técnico!", "Erro", 16)
Endif

** Cursor para colocar as linhas com erros
Create Cursor curErros (num_serie C(50), Erro C(100), stamp C(25))

Do Case

		** Relatório de Manutenção de Extintores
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
					SELECT bi.obrano, bi.bostamp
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
					FROM bi (nolock) JOIN st (nolock) ON bi.u_agente = st.u_agente AND bi.binum1 = st.pbruto AND convert(int, LEFT(bi.u_codacess, 1)) = st.u_codtrab AND CONVERT(int, LEFT(bi.u_codacess,1)) <> 4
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



				*****************INSERIR ACESSÓRIOS AQUI

				*!* SELECT
				*!* TRIM(value) AS letter,
				*!* COUNT(*) AS count
				*!* FROM (
				*!* SELECT value
				*!* FROM bi
				*!* JOIN bi2 ON bi.bistamp = bi2.bi2stamp
				*!* CROSS APPLY STRING_SPLIT(bi2.u_acess, ';')
				*!* WHERE bi.bostamp = '<<alltrim(tmpObrano.bostamp)>>'
				*!* ) AS split_letters
				*!* GROUP BY TRIM(value)
				*!* ORDER BY letter



				TEXT TO mSEL2 NOSHOW TEXTMERGE
					-- Remove tabelas temporárias se existirem
					DROP TABLE IF EXISTS #Letters;
                    DROP TABLE IF EXISTS #Results;
					
                    -- Remove tabelas temporárias se existirem
                    DROP TABLE IF EXISTS #Letters;
                    DROP TABLE IF EXISTS #Results
                    
                    DECLARE @ndos INT;
                    DECLARE @sql NVARCHAR(MAX);
                    DECLARE @letter NVARCHAR(10);
                    DECLARE @count INT;

                    SET @ndos = 12;
                    
                    -- Cria tabela temporária para armazenar as letras
                    SELECT 
                        LTRIM(RTRIM(value)) AS letter,
                        COUNT(*) AS letter_count
                    INTO #Letters
                    FROM (
                        SELECT value
                        FROM bi
                        JOIN bi2 ON bi.bistamp = bi2.bi2stamp
                        CROSS APPLY STRING_SPLIT(bi2.u_acess, ';')
                        WHERE bi.bostamp = 'RFC25070958795,203000001'
                    ) AS split_letters
                    GROUP BY LTRIM(RTRIM(value));

                    -- Cria tabela temporária para armazenar os resultados
                    CREATE TABLE #Results (
                        letter NVARCHAR(10),
                        letter_count INT,
                        ref NVARCHAR(100),
                        obs NVARCHAR(100)
                    );

                    -- Cursor para iterar sobre as letras
                    DECLARE letter_cursor CURSOR FOR
                    SELECT letter, letter_count FROM #Letters;

                    OPEN letter_cursor;
                    FETCH NEXT FROM letter_cursor INTO @letter, @count;

                    WHILE @@FETCH_STATUS = 0
                    BEGIN
                        SET @sql = '
                            IF EXISTS (
                                SELECT 1
                                FROM st WITH (NOLOCK)
                                JOIN stobs WITH (NOLOCK) ON st.ref = stobs.ref
                                WHERE stobs.u_ndos = @ndos AND st.u_acess = @letter
                            )
                            BEGIN
                                INSERT INTO #Results (letter, letter_count, ref, obs)
                                SELECT @letter, @count, st.ref, ''''
                                FROM st WITH (NOLOCK)
                                JOIN stobs WITH (NOLOCK) ON st.ref = stobs.ref
                                WHERE stobs.u_ndos = @ndos AND st.u_acess = @letter;
                            END
                            ELSE
                            BEGIN
                                INSERT INTO #Results (letter, letter_count, ref, obs)
                                VALUES (@letter, @count, '''', ''Acessório não encontrado: ' + @letter + ''');
                            END';

                        EXEC sp_executesql @sql,
                            N'@letter NVARCHAR(10), @count INT, @ndos INT',
                            @letter = @letter, @count = @count, @ndos = @ndos;

                        FETCH NEXT FROM letter_cursor INTO @letter, @count;
                    END

                    CLOSE letter_cursor;
                    DEALLOCATE letter_cursor;

                    SELECT * FROM #Results ORDER BY letter;

                    DROP TABLE #Letters;
                    DROP TABLE #Results;


				ENDTEXT
				**msg(mSEL2)
				If Not u_sqlexec(mSEL2, "tmpAccessorios")
					msg(mSEL2)
					msg("Erro ao importar os equipamentos, contate o administrador de sistema!")
					Return
				**Else
				**	Browse
				Endif

				Select tmpAccessorios
				Go Top
				Scan
					Select fi
					Do FTine2in
                    **Verifica se existem letras sem artigos
                    If Empty(tmpAccessorios.ref)
                        Replace fi.design   With tmpAccessorios.obs
                    Else
                        Replace fi.ref      With tmpAccessorios.ref
                    Endif
					Replace fi.qtt      With tmpAccessorios.letter_count
					Replace fi.bistamp  With mBIStamp
					Do Ftactref
				Endscan


				********************************************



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
