-- Creazione delle tabelle
CREATE TABLE PERSONA (
    PERSONA CHAR(16) PRIMARY KEY, -- Codice fiscale
    NomeCognome NVARCHAR(100) NOT NULL,
    Nazione NVARCHAR(100) NOT NULL
);

CREATE TABLE NAVE (
    NAVE INT PRIMARY KEY,  
    Tipo NVARCHAR(50)
);

CREATE TABLE VIAGGIO (
    VIAGGIO INT PRIMARY KEY,  
    DESTINAZIONE NVARCHAR(100),
    NAVE INT ,
    NumPartecipanti INT ,
    ViaggioSuccessivo INT ,
	FOREIGN KEY (NAVE) REFERENCES NAVE,
    FOREIGN KEY (ViaggioSuccessivo) REFERENCES VIAGGIO 
);

CREATE TABLE PARTECIPA (
    PERSONA CHAR(16),
    VIAGGIO INT,
    FOREIGN KEY (PERSONA) REFERENCES PERSONA,
    FOREIGN KEY (VIAGGIO) REFERENCES VIAGGIO,
    PRIMARY KEY (PERSONA, VIAGGIO)
);



INSERT INTO PERSONA (PERSONA, NomeCognome, Nazione) VALUES
('PaoloRossi', 'PaoloRossi', 'Italia'),
('MariaVerdi', 'Maria Verdi', 'Italia'),
('JohnBelfio', 'John Belfiore', 'USA');


INSERT INTO NAVE (NAVE, Tipo) VALUES
(1, 'Crociera'),
(2, 'Traghetto'),
(3, 'AltaVelocita'),
(4, 'AltaVelocita');

INSERT INTO VIAGGIO (VIAGGIO, DESTINAZIONE, NAVE, NumPartecipanti, ViaggioSuccessivo) VALUES
(101, 'Palermo', 1, 150, NULL),
(102, 'Napoli', 2, 100, 101),
(1011, 'Palermo', 3, 150, NULL),
(1013, 'Salerno', 3, 150, NULL),
(1022, 'Napoli', 4, 100, 101);


INSERT INTO PARTECIPA (PERSONA, VIAGGIO) VALUES
('PaoloRossi', 101),
('MariaVerdi', 102),
('MariaVerdi', 101),
('JohnBelfio', 101),
('JohnBelfio', 102);

INSERT INTO PARTECIPA (PERSONA, VIAGGIO) VALUES
('PaoloRossi', 1011),
('MariaVerdi', 1022),
('MariaVerdi', 1011),
('JohnBelfio', 1011),
('JohnBelfio', 1022);

INSERT INTO PARTECIPA (PERSONA, VIAGGIO) VALUES
('PaoloRossi', 1013),
('MariaVerdi', 1013),
('JohnBelfio', 1013);

-- Persone che hanno partecipato ad un viaggio insieme a Paolo Rossi oppure che hanno fatto almeno un viaggio con una nave di tipo traghetto

SELECT P2.*
FROM PARTECIPA P
        JOIN PERSONA P1 ON (P.PERSONA = P1.PERSONA)
        JOIN PARTECIPA PA2 ON (PA2.VIAGGIO = P.VIAGGIO)
        JOIN PERSONA P2 ON (P2.PERSONA = PA2.PERSONA)
WHERE P1.NomeCognome = 'PaoloRossi'
UNION
SELECT P.*
FROM PERSONA P
        JOIN PARTECIPA PA ON (PA.PERSONA = P.PERSONA)
        JOIN VIAGGIO V ON (PA.VIAGGIO = V.VIAGGIO)
        JOIN NAVE N ON (N.NAVE = V.NAVE)
WHERE N.Tipo = 'Traghetto'

-- Navi che non hanno mai fatto un viaggio in cui partecipava una persona con nazionalità italia

SELECT *
FROM NAVE
WHERE NAVE NOT IN(
            SELECT N.NAVE
            FROM NAVE N
                    JOIN VIAGGIO V ON (N.NAVE = V.NAVE)
                    JOIN PARTECIPA P ON (V.VIAGGIO = P.VIAGGIO)
                    JOIN PERSONA PE ON (P.PERSONA = PE.PERSONA)
            WHERE Nazione = 'Italia'
            )

-- Persone che hanno partecipato in tutti i viaggi con destinazione 'Cipro' fatti con navi di tipo 'aliscafo'

SELECT *
FROM PERSONA
WHERE NOT EXISTS (
                    SELECT *
                    FROM NAVE N
                            JOIN VIAGGIO V ON (N.NAVE = V.NAVE)
                            WHERE DESTINAZIONE = 'Cipro'
                            AND Tipo = 'aliscafo'
                            AND NOT EXISTS (
                                            SELECT *
                                            FROM PARTECIPA P
                                            WHERE P.PERSONA = PERSONA.PERSONA
                                            AND P.VIAGGIO = V.VIAGGIO
                                            )
                            )

-- Selezionare persone che hanno partecipato ad almeno 5 viaggi effettuati con navi di tipo 'AltaVelocita'

SELECT P.PERSONA, COUNT(V.VIAGGIO) AS NUMEROVIAGGI
FROM PERSONA P
        JOIN PARTECIPA PA ON (P.PERSONA = PA.PERSONA)
        JOIN VIAGGIO V ON (PA.VIAGGIO = V.VIAGGIO)
        JOIN NAVE N ON (V.NAVE = N.NAVE)
WHERE Tipo = 'AltaVelocita'
GROUP BY P.PERSONA
HAVING COUNT(V.VIAGGIO) >= 5

-- Selezionare per ogni codice fiscale la destinazione preferita da quella persona considerando solo i viaggi aliscafo

SELECT P.PERSONA, V.DESTINAZIONE, COUNT(V.VIAGGIO) AS NumeroViaggi
FROM PERSONA P 
        JOIN PARTECIPA PA ON (P.PERSONA = PA.PERSONA)
        JOIN VIAGGIO V ON (PA.VIAGGIO = V.VIAGGIO)
        JOIN NAVE N ON (V.NAVE = N.NAVE)
WHERE N.Tipo = 'AltaVelocita'
GROUP BY P.PERSONA, V.DESTINAZIONE
HAVING COUNT(V.VIAGGIO) >= ALL (
                        SELECT COUNT(V.VIAGGIO)
                        FROM PERSONA P 
                                JOIN PARTECIPA PA ON (P.PERSONA = PA.PERSONA)
                                JOIN VIAGGIO V ON (PA.VIAGGIO = V.VIAGGIO)
                                JOIN NAVE N ON (V.NAVE = N.NAVE)
                        WHERE Tipo = 'AltaVelocita'
                        GROUP BY P.PERSONA, V.DESTINAZIONE)

-- Con viste

CREATE VIEW PersonaDestinazione
AS
SELECT P.PERSONA, V.DESTINAZIONE, COUNT(V.VIAGGIO) AS NumeroViaggi
FROM PERSONA P 
        JOIN PARTECIPA PA ON (P.PERSONA = PA.PERSONA)
        JOIN VIAGGIO V ON (PA.VIAGGIO = V.VIAGGIO)
        JOIN NAVE N ON (V.NAVE = N.NAVE)
WHERE N.Tipo = 'AltaVelocita'
GROUP BY P.PERSONA, V.DESTINAZIONE

SELECT *
FROM PersonaDestinazione X
WHERE NumeroViaggi = (
                        SELECT MAX(NumeroViaggi)
                        FROM PersonaDestinazione Y
                        WHERE X.PERSONA = Y.PERSONA)

-- Per ogni destinazione selezionare la persona con più viaggi

SELECT X.DESTINAZIONE, X.PERSONA, NumeroViaggi
FROM PersonaDestinazione X
WHERE NumeroViaggi = (
                        SELECT MAX(NumeroViaggi)
                        FROM PersonaDestinazione Y
                        WHERE X.DESTINAZIONE = Y.DESTINAZIONE)

-- Selezionare le coppie di codici fiscali tali che le due persone hanno fatto almeno un viaggio nello stesso tipo di nave

CREATE VIEW PersonaTipo
AS
SELECT PA.PERSONA, N.Tipo
FROM PARTECIPA PA
            JOIN VIAGGIO V ON (PA.VIAGGIO = V.VIAGGIO)
            JOIN NAVE N ON (V.NAVE = N.NAVE)

SELECT DISTINCT P1.PERSONA, P2.PERSONA
FROM PersonaTipo P1
        JOIN PersonaTipo P2 ON (P1.Tipo = P2.Tipo)
WHERE P1.PERSONA > P2.PERSONA