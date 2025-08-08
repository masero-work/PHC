Local nNumLinha, cAcessorios, lValidado
nNumLinha = 0
lValidado = .T. && Variável para controlar se todos os acessórios são válidos 

Select bi
Go Top
Scan
	nNumLinha = nNumLinha + 1
    cAcessorios = ""
    cAcessorios = Upper(Alltrim(bi2.u_acess))
    
    ** Certifica que todas as letras ficam em maiúsculas
    Replace bi2.u_acess With cAcessorios
    
    If not Empty(cAcessorios)
        lValidado = fValidarAcessorios(cAcessorios, nNumLinha)
        If Not lValidado
            Return lValidado
        Endif
    Endif
Endscan

Return lValidado

**************************************************************************************
**									Functions										**
**************************************************************************************
Function fValidarAcessorios(pAcessorios, pLinha)
	Local lValido, aLetras, nQtdLetras

    Dimension aLetras[1,2]
	nIndex = 0
	lValido = .F.

	** Array para guardar as letras permitidas
	Dimension a_LetrasPermitidas[8]
    
    ** Inicializa o array com as letras permitidas
	Alines(a_LetrasPermitidas, "A,B,C,D,E,F,G,H", 1, ",")

	** Cria o Regexp para validar o formato dos acessórios
	oRegExp = Createobject("VBScript.RegExp")
	oRegExp.Pattern = "^\s*[A-Za-z]\s*(;\s*[A-Za-z]\s*)*$"
	oRegExp.IgnoreCase = .T.
	oRegExp.Global = .F.

	If Not Empty(pAcessorios)
		If oRegExp.Test(pAcessorios)
			
            ** Separa as letras
			cCleanString = Strtran(pAcessorios," ","")

			nQtdLetras = Alines(aLetrasAVerificar, cCleanString, 1, ";")

			For i = 1 To nQtdLetras
				cLetra = Alltrim(Upper(aLetrasAVerificar[i]))

				** Verifica se a letra já existe no array
				lnFound = 0
				For j = 1 To nIndex
					If aLetras[j,1] == cLetra
						aLetras[j,2] = aLetras[j,2] + 1
						lnFound = 1
						Exit
					Endif
				Endfor

				** Se a letra não existe, adiciona ao array e incrementa o contador
				If lnFound = 0
					nIndex = nIndex + 1
					Dimension aLetras[nIndex,2]
					aLetras[nIndex,1] = cLetra
					aLetras[nIndex,2] = 1
				Endif
			Endfor

			** Verifica se a letra é permitida
			For i = 1 To nIndex
				nPosRelatorio = Ascan(a_LetrasPermitidas, aLetras[i,1], -1 , -1, 1, 8)

				If  nPosRelatorio = 0
					Messagebox("Linha " + astr(pLinha) + ": " + aLetras[i,1] + Chr(13) + Chr(13) + "Letras permitidas: A;B;C;D;E;F;G;H", 0+48, "Acessórios - Letra inválida!!")
					Return .F.
				Endif
			Endfor
		Else
			Messagebox("Linha " + astr(pLinha) + ": " + pAcessorios + Chr(13) + Chr(13) + "Letras/Formato permitido: A;B;C;D;E;F;G;H", 0+16, "Acessórios - Formato ou Caracteres inválidos!!")
			Return .F.
		Endif
	Endif
Endfunc