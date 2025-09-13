CREATE TABLE AUTO (
    CODAUTO VARCHAR(50) PRIMARY KEY,
    COSTRUTTORE VARCHAR(50) );

INSERT INTO AUTO (CODAUTO, COSTRUTTORE) VALUES
('Tipo', 'Fiat'),
('Uno', 'Fiat'),
('Fiesta', 'Ford'),
('Escort', 'Ford');

CREATE TABLE ACCESSORIO (
    CODACC VARCHAR(50) PRIMARY KEY,
    DESCRIZIONE VARCHAR(50) );

INSERT INTO ACCESSORIO (CODACC, DESCRIZIONE) VALUES
('PSci9', 'PortaSci'),
('PSci11', 'PortaSci'),
('VSport32', 'VolanteSportivo'),
('RLega16', 'RuoteInLega');


CREATE TABLE INSTALLABILE (
    CODAUTO VARCHAR(50),
    ANNOPROD INT,
    CODACC VARCHAR(50),
    PRIMARY KEY (CODAUTO, ANNOPROD, CODACC),
    FOREIGN KEY (CODAUTO) REFERENCES AUTO,
    FOREIGN KEY (CODACC) REFERENCES ACCESSORIO);

INSERT INTO INSTALLABILE (CODAUTO, ANNOPROD, CODACC) VALUES
  ('Tipo', 1989, 'PSci9'),
  ('Tipo', 1990, 'PSci11'),
  ('Fiesta', 1990, 'PSci11'),
  ('Fiesta', 1990, 'PSci9'),
  ('Uno', 1989, 'VSport32'),
  ('Uno', 1989, 'PSci9'),
  ('Uno', 1990, 'PSci9'),
  ('Uno', 1991, 'PSci11'),
  ('Escort', 1991, 'PSci9'),
  ('Escort', 1992, 'RLega16');

-- Auto che installano almeno un Portasci

SELECT DISTINCT A.*
FROM AUTO A 
        JOIN INSTALLABILE I ON (A.CODAUTO = I.CODAUTO)
        JOIN ACCESSORIO ACC ON (I.CODACC = ACC.CODACC)
WHERE ACC.DESCRIZIONE = 'PortaSci'

-- Costruttori che installano almeno un portasci

SELECT DISTINCT A.COSTRUTTORE
FROM AUTO A
        JOIN INSTALLABILE I ON (A.CODAUTO = I.CODAUTO)
        JOIN ACCESSORIO AC ON (I.CODACC = AC.CODACC)
WHERE AC.DESCRIZIONE = 'PortaSci'

-- Auto che nel 1990 installano almeno un Portasci

SELECT DISTINCT A.*
FROM AUTO A 
        JOIN INSTALLABILE I ON (A.CODAUTO = I.CODAUTO)
        JOIN ACCESSORIO ACC ON (I.CODACC = ACC.CODACC)
WHERE ACC.DESCRIZIONE = 'PortaSci'
AND I.ANNOPROD = 1990

-- Costruttori che nel 1990 installano almeno un Portasci

SELECT DISTINCT A.COSTRUTTORE
FROM AUTO A
        JOIN INSTALLABILE I ON (A.CODAUTO = I.CODAUTO)
        JOIN ACCESSORIO AC ON (I.CODACC = AC.CODACC)
WHERE AC.DESCRIZIONE = 'PortaSci'
AND I.ANNOPROD = 1990

-- Auto che non installano alcun volante sportivo

SELECT DISTINCT *
FROM AUTO A 
WHERE A.CODAUTO NOT IN (
                SELECT DISTINCT A1.CODAUTO
                FROM AUTO A1
                        JOIN INSTALLABILE I ON (A1.CODAUTO = I.CODAUTO)
                        JOIN ACCESSORIO AC ON (I.CODACC = AC.CODACC)
                WHERE AC.DESCRIZIONE = 'VolanteSportivo'
                )

-- Costruttori che in nessuna della loro auto mettono volante sportivo

SELECT DISTINCT A.COSTRUTTORE
FROM AUTO A
WHERE A.COSTRUTTORE NOT IN (
                    SELECT DISTINCT A1.COSTRUTTORE
                    FROM AUTO A1
                            JOIN INSTALLABILE I ON (A1.CODAUTO = I.CODAUTO)
                            JOIN ACCESSORIO AC ON (I.CODACC = AC.CODACC)
                    WHERE AC.DESCRIZIONE = 'VolanteSportivo'
                    )

-- Auto che installano tutti i Portasci

SELECT *
FROM AUTO A
WHERE NOT EXISTS (
            SELECT *
            FROM ACCESSORIO AC
            WHERE AC.DESCRIZIONE = 'PortaSci'
            AND NOT EXISTS (
                    SELECT *
                    FROM INSTALLABILE I
                    WHERE I.CODAUTO = A.CODAUTO
                    AND I.CODACC = AC.CODACC
            )
       )

-- Accessori installabili dopo il 1989 su tutte le auto fiat

--DIVIDENDO CODAUTO, CODACC
SELECT DISTINCT CODAUTO, CODACC
FROM INSTALLABILE
WHERE ANNOPROD > 1989

--DIVISORE
SELECT CODAUTO
FROM AUTO 
WHERE COSTRUTTORE = 'Fiat'

SELECT *
FROM ACCESSORIO AC
WHERE NOT EXISTS (
                    SELECT CODAUTO
                    FROM AUTO A
                    WHERE COSTRUTTORE = 'Fiat'
                    AND NOT EXISTS (
                                        SELECT DISTINCT CODAUTO, CODACC
                                        FROM INSTALLABILE I
                                        WHERE ANNOPROD > 1989
                                        AND AC.CODACC = I.CODACC
                                        AND I.CODAUTO = A.CODAUTO
                                    )
                    )

-- Costruttori tali che una loro auto installi tutti i portasci

SELECT DISTINCT COSTRUTTORE
FROM AUTO A
WHERE NOT EXISTS (
            SELECT *
            FROM ACCESSORIO AC
            WHERE AC.DESCRIZIONE = 'PortaSci'
            AND NOT EXISTS (
                    SELECT *
                    FROM INSTALLABILE I
                    WHERE I.CODAUTO = A.CODAUTO
                    AND I.CODACC = AC.CODACC
            )
       )

-- Costruttori tali che su tutte le loro auto installi tutti i portasci

