
DECLARE @ndos INT;
DECLARE @sql NVARCHAR(MAX);
DECLARE @letter NVARCHAR(10);
DECLARE @count INT;

SET @ndos = <<nNumDos>>;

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
    WHERE bi.bostamp = '<<alltrim(tmpObrano.bostamp)>>'
) AS split_letters
GROUP BY LTRIM(RTRIM(value));

-- Cria tabela temporária para armazenar os resultados
CREATE TABLE #Results (
    letter NVARCHAR(10),
    letter_count INT,
    ref NVARCHAR(18)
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
            INSERT INTO #Results (letter, letter_count, ref)
            SELECT @letter, @count, st.ref
            FROM st WITH (NOLOCK)
            JOIN stobs WITH (NOLOCK) ON st.ref = stobs.ref
            WHERE stobs.u_ndos = @ndos AND st.u_acess = @letter;
        END
        ELSE
        BEGIN
            INSERT INTO #Results (letter, letter_count, ref)
            VALUES (@letter, @count, NULL);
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
-- Fim do script