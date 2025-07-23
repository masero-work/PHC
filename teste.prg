Local nNumLinha, lValido
nNumLinha = 0

Select bi
Go Top
Scan
	nNumLinha = nNumLinha + 1
	cAcessorios = Alltrim(bi2.u_acess)
	**msg("linha " + astr(nNumLinha))
	**MSG(ASTR(fValidarAcessorios(cAcessorios, nNumLinha)))
	If Not fValidarAcessorios(cAcessorios, nNumLinha)
		**msg("ERRO LINHA " + astr(nNumLinha))
		Return .F.
	Endif
Endscan

Return .T.

***********************************************************************************************
**																							 **
**									Functions												 **
**																							 **
***********************************************************************************************
Function fValidarAcessorios(pAcessorios, pLinha)
	Local lValido, aLetras
	
	lValido = .T.
	
	** Initialize array and counter
	DIMENSION aLetras[1,2]
	nIndex = 0

	** Array para guardar os Nomes dos dossiers a fechar (obrigatório)
	Declare a_LetrasPermitidas(1)
	 a_LetrasPermitidas = "A,B,C,D,E,F,G,H"

	** Create RegExp object
	oRegExp = Createobject("VBScript.RegExp")
	oRegExp.Pattern = "^\s*[A-Za-z]\s*(;\s*[A-Za-z]\s*)*$"
	oRegExp.IgnoreCase = .T.
	oRegExp.Global = .F.

	IF not empty (cAcessorios)
	If oRegExp.Test(cAcessorios)
		** Clean and split
		lcClean = Strtran(cAcessorios, " ", "")
		lnCount = Alines(laParts, lcClean, 1, ";")

		For i = 1 To lnCount
			lcLetter = Upper(laParts[i])

			** Check if letter already exists in array
			lnFound = 0
			For j = 1 To nIndex
				If aLetras[j,1] == lcLetter
					aLetras[j,2] = aLetras[j,2] + 1
					lnFound = 1
					Exit
				Endif
			Endfor

			** If not found, add new entry
			If lnFound = 0
				nIndex = nIndex + 1
				Dimension aLetras[nIndex,2]
				aLetras[nIndex,1] = lcLetter
				aLetras[nIndex,2] = 1
			Endif
		Endfor

		** Verifica se a letra é permitida
		For i = 1 To nIndex
			nPosRelatorio = Ascan(a_LetrasPermitidas, aLetras[i,1], -1, -1, 1)
			**msg(astr(nPosRelatorio))
			If  nPosRelatorio = 0
				Messagebox("Linha " + astr(pLinha) + ": " + aLetras[i,1] + Chr(13) + Chr(13) + "Letras permitidas: A, B; C; D; E ;F ;G; H", 0+48, "Acessórios - Letra inválida!!")
				Return .F.
			Endif
		Endfor
	Else
		Messagebox("Linha " + astr(pLinha) + ": " + pAcessorios + Chr(13) + Chr(13) + "Formato permitido: A; B; C", 0+48, "Acessórios - Formato incorreto!!")
		Return .F.
	Endif
	endif
Endfunc
