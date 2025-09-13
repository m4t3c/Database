CREATE TABLE BIBLIOTECA (
    BIBLIOTECA INT  PRIMARY KEY,   
    CITTA VARCHAR(50) NULL  
);

CREATE TABLE AUTORE (
    AUTORE INT NOT NULL,
    NAZIONALITA NVARCHAR(100),
    GENERE NVARCHAR(100),
    PRIMARY KEY (AUTORE, NAZIONALITA)
);

CREATE TABLE LIBRO (
    LIBRO INT NOT NULL PRIMARY KEY,
    ARGOMENTO NVARCHAR(100) NOT NULL,  
    AUTORE INT NOT NULL,
    NAZIONALITA NVARCHAR(100),
    CONSTRAINT FK_LIBRO_AUTORE FOREIGN KEY (AUTORE, NAZIONALITA) REFERENCES AUTORE 
);

CREATE TABLE PRESTITO (
    BIBLIOTECA INT,
    DATA_PRESTITO VARCHAR(10),  
    LIBRO INT,
    PRIMARY KEY (BIBLIOTECA, DATA_PRESTITO, LIBRO),
    CONSTRAINT FK_PRESTITO_BIBLIOTECA FOREIGN KEY (BIBLIOTECA) REFERENCES BIBLIOTECA ,
    CONSTRAINT FK_PRESTITO_LIBRO FOREIGN KEY (LIBRO) REFERENCES LIBRO 
);

INSERT INTO BIBLIOTECA (BIBLIOTECA, CITTA)VALUES
(1, 'Milano'),
(2, 'Roma'),
(3, 'Torino'),
(4, 'Milano'),
(5, 'Roma'),
(6, 'Torino'),
(7, 'Napoli'),
(8, 'Milano'),
(9, 'Firenze'),
(10, 'Venezia');


INSERT INTO AUTORE (AUTORE, NAZIONALITA, GENERE) VALUES
(1, 'Italia', 'Narrativa'),
(2, 'Francia', 'Poesia'),
(3, 'Inghilterra', 'Fantasy'),
(4, 'Italia', 'Classico'),
(5, 'Italia', 'Narrativa'),
(6, 'Inghilterra', 'Fantasy'),
(7, 'Spagna', 'Narrativa'),
(8, 'Francia', 'Poesia'),
(9, 'Italia', 'Classico'),
(10, 'Germania', 'Classico');


INSERT INTO LIBRO (LIBRO, ARGOMENTO, AUTORE, NAZIONALITA) VALUES
(101, 'Avventura', 1, 'Italia'),
(102, 'Storia', 2, 'Francia'),
(103, 'Magia', 3, 'Inghilterra'),
(104, 'Avventura', 4, 'Italia'),
(105, 'Storia', 4, 'Italia'),
(106, 'Avventura', 5, 'Italia'),
(107, 'Magia', 6, 'Inghilterra'),
(108, 'Magia', 6, 'Inghilterra'),
(109, 'Storia', 7, 'Spagna'),
(110, 'Storia', 8, 'Francia'),
(111, 'Magia', 8, 'Francia'),
(112, 'Avventura', 9, 'Italia'),
(113, 'Storia', 10, 'Germania');



INSERT INTO PRESTITO (BIBLIOTECA, DATA_PRESTITO, LIBRO) VALUES
(1, '2025-01-01', 101),
(2, '2025-01-02', 102),
(3, '2025-01-03', 103),
(1, '2025-01-04', 102),
(1, '2025-02-01', 101),
(1, '2025-02-02', 104),
(1, '2025-02-03', 106),
(2, '2025-02-01', 102),
(2, '2025-02-04', 107),
(2, '2025-02-05', 110),
(3, '2025-02-01', 103),
(3, '2025-02-06', 108),
(4, '2025-02-07', 109),
(4, '2025-02-08', 111),
(5, '2025-02-09', 104),
(6, '2025-02-10', 105),
(6, '2025-02-11', 109),
(7, '2025-02-12', 106),
(8, '2025-02-13', 107),
(9, '2025-02-14', 112),
(10, '2025-02-15', 113);

-- Selezionare gli autori  di GENERE 'Narrativa' o 'Poesia' ,
-- che hanno almeno un libro preso in prestito presso una biblioteca di 'Milano'
SELECT A.*
FROM AUTORE A
    JOIN LIBRO L ON (A.AUTORE = L.AUTORE
                        AND A.NAZIONALITA = L.NAZIONALITA)
    JOIN PRESTITO P ON (L.LIBRO = P.LIBRO)
    JOIN BIBLIOTECA B ON (P.BIBLIOTECA = B.BIBLIOTECA)
WHERE A.GENERE = 'Narrativa'
AND B.CITTA = 'Milano'
UNION
SELECT A.*
FROM AUTORE A
    JOIN LIBRO L ON (A.AUTORE = L.AUTORE
                        AND A.NAZIONALITA = L.NAZIONALITA)
    JOIN PRESTITO P ON (L.LIBRO = P.LIBRO)
    JOIN BIBLIOTECA B ON (P.BIBLIOTECA = B.BIBLIOTECA)
WHERE A.GENERE = 'Poesia'
AND B.CITTA = 'Milano'

-- Selezionare le città tali che in nessuna biblioteca della città è stato preso in prestito un libro di un autore italiano
SELECT DISTINCT B.CITTA
FROM BIBLIOTECA B
WHERE B.BIBLIOTECA NOT IN (
                            SELECT P.BIBLIOTECA
                            FROM PRESTITO P
                                    JOIN LIBRO L ON P.LIBRO = L.LIBRO
                            WHERE L.NAZIONALITA = 'Italia')

-- Selezionare i libri degli autori di Genere 'Narrativa' che sono stati presi in prestito in tutte le biblioteche di Modena
SELECT L.*
FROM LIBRO L
    JOIN AUTORE A ON (L.AUTORE = A.AUTORE
                        AND L.NAZIONALITA = A.NAZIONALITA)
WHERE A.GENERE = 'Narrativa'
AND NOT EXISTS (
                 SELECT *
                 FROM BIBLIOTECA B
                 WHERE B.CITTA = 'Modena'
                 AND NOT EXISTS (
                                    SELECT *
                                    FROM PRESTITO P
                                    WHERE P.BIBLIOTECA = B.BIBLIOTECA
                                    AND P.LIBRO = L.LIBRO))

-- Selezionare, per ogni GENERE, il numero distinto di biblioteche della citta di Milano in cui ci sono stati prestiti di libri di quel genere
SELECT A.GENERE, COUNT(DISTINCT B.BIBLIOTECA) AS NumBiblioteche
FROM AUTORE A
    JOIN LIBRO L ON (A.AUTORE = L.AUTORE AND A.NAZIONALITA = L.NAZIONALITA)
    JOIN PRESTITO P ON (L.LIBRO = P.LIBRO)
    JOIN BIBLIOTECA B ON (P.BIBLIOTECA = B.BIBLIOTECA)
WHERE B.CITTA = 'Milano'
GROUP BY A.GENERE

-- Selezionare per ogni CITTA (di biblioteca), 
-- l'ARGOMENTO dei libri con il maggior numero di prestiti effettuati, considerando solo libri di autori di genere 'Classico'
SELECT B.CITTA, L.ARGOMENTO, COUNT(P.LIBRO) AS NumPrestiti
FROM BIBLIOTECA B
        JOIN PRESTITO P ON B.BIBLIOTECA = P.BIBLIOTECA
        JOIN LIBRO L ON P.LIBRO = L.LIBRO
        JOIN AUTORE A ON (L.AUTORE = A.AUTORE AND L.NAZIONALITA = A.NAZIONALITA)
WHERE A.GENERE = 'Classico'
GROUP BY B.CITTA, L.ARGOMENTO
HAVING COUNT(P.LIBRO) >= ALL (
                                SELECT COUNT(P.LIBRO)
                                FROM BIBLIOTECA B1
                                        JOIN PRESTITO P1 ON B1.BIBLIOTECA = P1.BIBLIOTECA
                                        JOIN LIBRO L1 ON P1.LIBRO = L1.LIBRO
                                        JOIN AUTORE A1 ON (L1.AUTORE = A1.AUTORE AND L1.NAZIONALITA = A1.NAZIONALITA)
                                WHERE A1.GENERE = 'Classico'
                                AND B1.CITTA = B.CITTA
                                GROUP BY B1.CITTA, L1.ARGOMENTO)

-- Creare una vista VBIBLIOTECHE per selezionare le biblioteche in cui il numero di prestiti di libri con argomento Avventura scritti da autori 
-- di genere Classico è maggiore del numero di prestiti di libri con argomento Storia scritti da autori di genere Narrativa.
-- Selezionare quindi le citta X tali che tutte e sole le biblioteche della citta X sono anche biblioteche contenute nella vista VBIBLIOTECHE.
CREATE VIEW PAvventura
AS
SELECT P.BIBLIOTECA
FROM PRESTITO P
    JOIN LIBRO L ON P.LIBRO = L.LIBRO
    JOIN AUTORE A ON (L.AUTORE = A.AUTORE AND L.NAZIONALITA = A.NAZIONALITA)
WHERE L.ARGOMENTO = 'Avventura'
AND A.GENERE = 'Classico'

CREATE VIEW PStoria
AS
SELECT P.BIBLIOTECA
FROM PRESTITO P
    JOIN LIBRO L ON P.LIBRO = L.LIBRO
    JOIN AUTORE A ON (L.AUTORE = A.AUTORE AND L.NAZIONALITA = A.NAZIONALITA)
WHERE L.ARGOMENTO = 'Storia'
AND A.GENERE = 'Narrativa'

CREATE VIEW VBIBLIOTECHE
AS
SELECT B.*
FROM BIBLIOTECA B
        JOIN PAvventura PA ON B.BIBLIOTECA = PA.BIBLIOTECA
        JOIN PStoria PS ON B.BIBLIOTECA = PS.BIBLIOTECA
GROUP BY B.BIBLIOTECA, B.CITTA
HAVING COUNT(PA.BIBLIOTECA) > COUNT(PS.BIBLIOTECA)

-- Selezionare i prestiti fatti nelle biblioteche di 'Milano' o 'Roma'  di libri di un autore di GENERE 'Narrativa'.
SELECT P.*
FROM PRESTITO P
        JOIN LIBRO L ON P.LIBRO = L.LIBRO
        JOIN AUTORE A ON L.AUTORE = A.AUTORE
        AND L.NAZIONALITA = A.NAZIONALITA
        JOIN BIBLIOTECA B ON P.BIBLIOTECA = B.BIBLIOTECA
WHERE B.CITTA = 'Milano'
AND A.GENERE = 'Narrativa'
UNION
SELECT P.*
FROM PRESTITO P
        JOIN LIBRO L ON P.LIBRO = L.LIBRO
        JOIN AUTORE A ON L.AUTORE = A.AUTORE
        AND L.NAZIONALITA = A.NAZIONALITA
        JOIN BIBLIOTECA B ON P.BIBLIOTECA = B.BIBLIOTECA
WHERE B.CITTA = 'Roma'
AND A.GENERE = 'Narrativa'

-- Selezionare il Genere degli autori i cui libri non sono mai stati presi in prestito in una biblioteca di 'Milano'
SELECT A.GENERE
FROM AUTORE A
WHERE NOT EXISTS (
                    SELECT *
                    FROM LIBRO L
                        JOIN PRESTITO P ON L.LIBRO = P.LIBRO
                        JOIN BIBLIOTECA B ON P.BIBLIOTECA = B.BIBLIOTECA
                    WHERE L.AUTORE = A.AUTORE
                    AND L.NAZIONALITA = A.NAZIONALITA
                    AND B.CITTA = 'Milano')

-- Selezionare le biblioteche di ‘Milano’ in cui sono stati prestati tutti i libri degli autori di Genere 'Narrativa'
SELECT B.*
FROM BIBLIOTECA B
WHERE B.CITTA = 'Milano'
AND NOT EXISTS (
                SELECT *
                FROM LIBRO L
                        JOIN AUTORE A ON L.AUTORE = A.AUTORE
                        AND L.NAZIONALITA = A.NAZIONALITA
                WHERE A.GENERE = 'Narrativa'
                AND NOT EXISTS (
                                SELECT *
                                FROM PRESTITO P
                                WHERE P.BIBLIOTECA = B.BIBLIOTECA
                                AND P.LIBRO = L.LIBRO))

-- Selezionare, per ogni CITTA, il numero distinto di libri di un autore italiano presi in prestito in biblioteche di quella citta
SELECT B.CITTA, COUNT(DISTINCT L.LIBRO) AS NumeroLibri
FROM BIBLIOTECA B
        JOIN PRESTITO P ON B.BIBLIOTECA = P.BIBLIOTECA
        JOIN LIBRO L ON P.LIBRO = L.LIBRO
WHERE L.NAZIONALITA = 'Italia'
GROUP BY B.CITTA

-- Selezionare per ogni ARGOMENTO (di libro), la citta delle biblioteche  con il maggior numero di prestiti effettuati, 
-- considerando solo libri di autori di genere 'Classico'. Riportare in uscita solo gli argomenti con almeno tre libri distinti.
SELECT ARGOMENTO, CITTA
FROM LIBRO L
    JOIN PRESTITO P ON L.LIBRO = P.LIBRO
    JOIN BIBLIOTECA B ON P.BIBLIOTECA = B.BIBLIOTECA
    JOIN AUTORE A ON L.AUTORE = A.AUTORE
    AND L.NAZIONALITA = A.NAZIONALITA
WHERE A.GENERE = 'Classico'
GROUP BY ARGOMENTO, CITTA
HAVING COUNT(*) >= ALL (
                                SELECT COUNT(*)
                                FROM PRESTITO P1
                                    JOIN BIBLIOTECA B1 ON P1.BIBLIOTECA = B1.BIBLIOTECA
                                WHERE P1.LIBRO = P.LIBRO
                                GROUP BY ARGOMENTO, CITTA)
