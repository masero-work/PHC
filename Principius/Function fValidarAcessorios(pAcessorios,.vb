Function fValidarAcessorios(pAcessorios, pLinha)
    Local lValido, a_LetrasPermitidas[8], laParts, lcLetter, i, lnCount

    lValido = .T.
    a_LetrasPermitidas = "A,B,C,D,E,F,G,H"
    
    If Empty(pAcessorios)
        Return .T.
    Endif

    * Remove spaces and split by ";"
    lcClean = Strtran(pAcessorios, " ", "")
    lnCount = Alines(laParts, lcClean, 1, ";")

    * Use a string to track used letters
    Local lcUsedLetters
    lcUsedLetters = ""

    For i = 1 To lnCount
        lcLetter = Upper(laParts[i])
        If At(lcLetter, a_LetrasPermitidas) = 0
            Messagebox("Linha " + astr(pLinha) + ": " + lcLetter + Chr(13) + Chr(13) + ;
                "Letras permitidas: A, B, C, D, E, F, G, H", 0+48, "Acessórios - Letra inválida!!")
            Return .F.
        Endif
        If At(lcLetter, lcUsedLetters) > 0
            Messagebox("Linha " + astr(pLinha) + ": " + lcLetter + Chr(13) + Chr(13) + ;
                "Letra repetida!", 0+48, "Acessórios - Duplicada!!")
            Return .F.
        Endif
        lcUsedLetters = lcUsedLetters + lcLetter
    Endfor

    Return .T.
Endfunc

' Here are some suggestions to improve performance and readability in your Visual FoxPro code:

' 1. Array Initialization
' Use Dimension instead of Declare for arrays. Declare is for public arrays, which is rarely needed inside functions.
' 2. Allowed Letters Array
' You can initialize a_LetrasPermitidas directly with all values, avoiding multiple aadd calls.
' 3. String Splitting
' Use Alines() with the delimiter directly, and avoid unnecessary cleaning if possible.
' 4. Letter Counting
' Use a simple array or a collection object for counting, or just check for duplicates if that's all you need.
' 5. RegExp Usage
' Consider simplifying the regular expression if possible, or skip it if you can validate with string functions.
' 6. Early Exit
' Return early when invalid data is found to avoid unnecessary processing.
' 7. Reduce MessageBox Calls
' Only show messages when strictly necessary, as they slow down batch processing.