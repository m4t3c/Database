-- ============================================================
-- DB di test: Autori, Libri, Competizioni, Giudizi
-- ============================================================

-- Pulizia (ignora errori se le tabelle non esistono)
DROP TABLE IF EXISTS GIUDIZIO;
DROP TABLE IF EXISTS LIBRO;
DROP TABLE IF EXISTS COMPETIZIONE;
DROP TABLE IF EXISTS AUTORE;

-- ---------------------
-- Schema
-- ---------------------
CREATE TABLE AUTORE (
  idAutore    INT PRIMARY KEY,
  nome        VARCHAR(50),
  cognome     VARCHAR(50),
  nazionalita VARCHAR(30),
  genere      VARCHAR(30)     -- genere letterario (es. 'Classico','Narrativa',...)
);

CREATE TABLE LIBRO (
  idLibro   INT PRIMARY KEY,
  titolo    VARCHAR(100) UNIQUE,
  argomento VARCHAR(40),
  idAutore  INT NOT NULL,
  FOREIGN KEY (idAutore) REFERENCES AUTORE(idAutore)
);

CREATE TABLE COMPETIZIONE (
  idComp INT PRIMARY KEY,
  anno   INT,
  tema   VARCHAR(40)
);

-- Un giudizio implica che un libro partecipa a quella competizione
CREATE TABLE GIUDIZIO (
  idComp    INT NOT NULL,
  idLibro   INT NOT NULL,
  punteggio INT,
  data      DATE,
  PRIMARY KEY (idComp, idLibro),
  FOREIGN KEY (idComp)  REFERENCES COMPETIZIONE(idComp),
  FOREIGN KEY (idLibro) REFERENCES LIBRO(idLibro)
);

-- ---------------------
-- Dati: AUTORE
-- ---------------------
INSERT INTO AUTORE VALUES
(1,'Luca','Rossi','Italiana','Classico'),
(2,'Marie','Dubois','Francese','Narrativa'),
(3,'Carlos','Alvarez','Spagnola','Saggio'),
(4,'Ana','Silva','Portoghese','Poesia'),
(5,'Giulia','Bianchi','Italiana','Narrativa'),
(6,'Hugo','Martin','Francese','Classico'),
(7,'Sofia','Garcia','Spagnola','Narrativa'),
(8,'Pedro','Santos','Portoghese','Classico'),
(9,'Chiara','Neri','Italiana','Saggio'),
(10,'Nicolas','Durand','Francese','Narrativa');

-- ---------------------
-- Dati: LIBRO
-- ---------------------
INSERT INTO LIBRO VALUES
(1001,'Mondi Lontani','Avventura',1),
(1002,'Le Onde','Mare',1),
(1003,'Il Futuro Che Viene','Futuro',1),
(1004,'Racconti di Viaggio','Viaggio',2),
(1005,'Paesaggi d''Inverno','Paesaggio',2),
(1006,'Sulle Rotte del Mare','Mare',3),
(1007,'Cronache Antiche','Storia',1),
(1008,'Saggi di Scienza','Scienza',3),
(1009,'Il Tempo e la Storia','Storia',6),
(1010,'Versi Atlantici','Mare',4),
(1011,'Trame Narrative','Narrativa',5),
(1012,'Geografie del Viaggio','Viaggio',7),
(1013,'Scoperte','Scienza',8),
(1014,'Miniature','Arte',9),
(1015,'Futuri Possibili','Futuro',10),
(1016,'Oceani','Mare',5),
(1017,'Carte Antiche','Storia',2),
(1018,'Viaggi e Confini','Viaggio',6);

-- ---------------------
-- Dati: COMPETIZIONE
-- ---------------------
INSERT INTO COMPETIZIONE VALUES
(100,2008,'Viaggi'),
(101,2009,'Viaggi'),
(102,2008,'Storia'),
(103,2009,'Storia'),
(104,2010,'Scienza'),
(105,2012,'Arte'),
(106,2012,'Viaggi'),
(107,2012,'Storia');

-- ---------------------
-- Dati: GIUDIZIO
-- ---------------------
INSERT INTO GIUDIZIO VALUES
-- Tema Viaggi 2008 (100)
(100,1002,7,'2008-05-10'),
(100,1004,6,'2008-05-10'),
(100,1012,8,'2008-05-10'),
(100,1016,9,'2008-05-10'),
(100,1018,5,'2008-05-11'),

-- Tema Viaggi 2009 (101)
(101,1004,7,'2009-06-01'),
(101,1012,6,'2009-06-01'),
(101,1016,4,'2009-06-01'),
(101,1018,9,'2009-06-01'),
(101,1002,8,'2009-06-02'),

-- Tema Storia 2008 (102)
(102,1007,4,'2008-04-01'),
(102,1009,6,'2008-04-01'),
(102,1017,5,'2008-04-01'),
(102,1014,3,'2008-04-01'),
(102,1001,2,'2008-04-02'),

-- Tema Storia 2009 (103)
(103,1007,9,'2009-04-01'),
(103,1009,5,'2009-04-01'),
(103,1017,6,'2009-04-01'),

-- Tema Scienza 2010 (104)
(104,1008,7,'2010-03-10'),
(104,1013,8,'2010-03-10'),
(104,1015,6,'2010-03-10'),
(104,1003,5,'2010-03-10'),

-- Tema Arte 2012 (105)
(105,1014,8,'2012-07-12'),
(105,1005,5,'2012-07-12'),

-- Tema Viaggi 2012 (106)
(106,1004,8,'2012-05-22'),
(106,1012,7,'2012-05-22'),
(106,1016,6,'2012-05-22'),
(106,1002,7,'2012-05-22'),
(106,1018,8,'2012-05-22'),

-- Tema Storia 2012 (107)
(107,1007,5,'2012-04-01'),
(107,1009,7,'2012-04-01'),
(107,1017,4,'2012-04-01');

-- Selezionare gli autori (tutti gli attributi) di nazionalità ‘Spagnola’ o ‘Portoghese’ 
-- che hanno almeno un libro con argomento ‘Mare’ giudicato in una competizione con tema ‘Viaggi’.
SELECT DISTINCT A.*
FROM AUTORE A
	JOIN LIBRO L ON A.idAutore = L.idAutore
	JOIN GIUDIZIO G ON L.idLibro = G.idLibro
	JOIN COMPETIZIONE C ON G.idComp = C.idComp
WHERE A.nazionalita IN ('Spagnola', 'Portoghese')
AND L.argomento = 'Mare'
AND C.tema = 'Viaggi'

-- Selezionare i generi degli autori tali che nessuno dei loro libri è stato giudicato in competizioni del 2012.
SELECT DISTINCT A.genere
FROM AUTORE A
WHERE A.idAutore NOT IN (
							SELECT L.idAutore
							FROM LIBRO L
							JOIN GIUDIZIO G ON L.idLibro = G.idLibro
							JOIN COMPETIZIONE C ON G.idComp = C.idComp
							WHERE C.anno = 2012)

-- Selezionare gli autori che sono stati giudicati in tutte le competizioni con tema ‘Storia’, considerando solo i giudizi con punteggio > 3.
SELECT A.*
FROM AUTORE A
WHERE NOT EXISTS (
					SELECT *
					FROM COMPETIZIONE C
					WHERE C.tema = 'Storia'
					AND NOT EXISTS (
									SELECT *
									FROM LIBRO L
										JOIN GIUDIZIO G ON L.idLibro = G.idLibro
									WHERE G.punteggio > 3
									AND G.idComp = C.idComp
									AND L.idAutore = A.idAutore))

-- Per ogni tema, contare il numero distinto di libri di autori Italiani che sono stati giudicati in competizioni di quel tema.
SELECT C.tema, COUNT(DISTINCT L.idLibro)
FROM COMPETIZIONE C
		JOIN GIUDIZIO G ON C.idComp = G.idComp
		JOIN LIBRO L ON G.idLibro = L.idLibro
		JOIN AUTORE A ON L.idAutore = A.idAutore
WHERE A.nazionalita = 'Italiana'
GROUP BY C.tema

-- Per ogni tema, contare il numero di libri di autori di genere ‘Classico’ 
-- e mostrare solo i temi per cui, nei giudizi di quel tema, il punteggio medio è > 6.
SELECT C.tema, COUNT(DISTINCT L.idLibro) AS NumeroLibri
FROM COMPETIZIONE C
		JOIN GIUDIZIO G ON C.idComp = G.idComp
		JOIN LIBRO L ON G.idLibro = L.idLibro
		JOIN AUTORE A ON L.idAutore = A.idAutore
WHERE A.genere = 'Classico'
GROUP BY C.tema
HAVING AVG(G.punteggio) > 6

-- Selezionare i libri (id, titolo) che hanno ricevuto almeno 5 giudizi totali e la cui media punteggi è ≥ la media globale di tutti i giudizi.
SELECT L.idLibro, L.titolo
FROM LIBRO L
	JOIN GIUDIZIO G ON L.idLibro = G.idLibro
GROUP BY L.idLibro, L.titolo
HAVING COUNT(G.idLibro) >= 5
AND AVG(G.punteggio) >= (
							SELECT AVG(punteggio)
							FROM GIUDIZIO G1)

-- Selezionare gli autori che non hanno mai vinto una competizione: cioè non hanno alcun libro che, in una stessa competizione, 
-- abbia punteggio strettamente maggiore di tutti gli altri libri giudicati in quella competizione.
SELECT *
FROM AUTORE A
WHERE NOT EXISTS(
					SELECT *
					FROM LIBRO L
					JOIN GIUDIZIO G ON L.idLibro = G.idLibro
					WHERE L.idAutore = A.idAutore
					AND G.punteggio > ALL (
												SELECT G1.punteggio
												FROM GIUDIZIO G1
												WHERE G1.idComp = G.idComp
												AND G1.idLibro <> G.idLibro))

-- Per ogni autore, selezionare idAutore, nome, cognome e il numero di competizioni distinte in cui è stato giudicato almeno 
-- un suo libro negli anni 2018–2020 (estremi inclusi).
-- Mostrare solo gli autori con conteggio ≥ 3
SELECT A.idAutore, A.nome, A.cognome, COUNT(DISTINCT C.idComp) AS NumeroCompetizioni
FROM AUTORE A
		JOIN LIBRO L ON A.idAutore = L.idAutore
		JOIN GIUDIZIO G ON L.idLibro = G.idLibro
		JOIN COMPETIZIONE C ON G.idComp = C.idComp
WHERE C.anno BETWEEN 2018 AND 2020
GROUP BY A.idAutore, A.nome, A.cognome
HAVING COUNT(DISTINCT C.idComp) >= 3

-- Selezionare per ciascun anno la competizione (idComp, tema) che ha avuto il maggior numero di libri distinti giudicati quell’anno.
-- (In caso di pari merito, restituire tutte.)
SELECT C.anno, C.idComp, COUNT(G.idLibro) AS NumeroLibri
FROM COMPETIZIONE C
	JOIN GIUDIZIO G ON C.idComp = G.idComp
GROUP BY C.anno, C.idComp
HAVING COUNT(DISTINCT G.idLibro) >= ALL (
										 SELECT COUNT(DISTINCT G1.idLibro)
										 FROM GIUDIZIO G1
												JOIN COMPETIZIONE C1 ON G1.idComp = C1.idComp
										 WHERE C.anno = C1.anno
										 GROUP BY C1.idComp)

-- Selezionare gli autori che hanno almeno un libro il cui punteggio massimo (fra tutte le competizioni) è ≥ 8 
-- e la cui media dei punteggi (sempre su tutti i giudizi dei suoi libri) è > 6.5.
SELECT A.idAutore, A.nome, A.cognome
FROM AUTORE A
		JOIN LIBRO L ON A.idAutore = L.idAutore
		JOIN GIUDIZIO G ON L.idLibro = G.idLibro
GROUP BY A.idAutore, A.nome, A.cognome
HAVING MAX(G.punteggio) >= 8
AND AVG(G.punteggio) > 6.5

-- Selezionare i temi per cui ogni autore Francese giudicato almeno una volta in quel tema 
-- ha almeno due libri distinti giudicati in competizioni con lo stesso tema.
-- Temi in cui ogni autore FR presente nel tema ha ≥ 2 libri nel tema
SELECT C.tema
FROM COMPETIZIONE C
GROUP BY C.tema
HAVING NOT EXISTS (
  SELECT 1
  FROM AUTORE A
  WHERE A.nazionalita = 'Francese'
    -- autore A "compare" nel tema C.tema almeno una volta
    AND EXISTS (
      SELECT 1
      FROM LIBRO L
      JOIN GIUDIZIO G  ON G.idLibro = L.idLibro
      JOIN COMPETIZIONE C1 ON C1.idComp = G.idComp
      WHERE L.idAutore = A.idAutore
        AND C1.tema = C.tema
    )
    -- ...ma ha meno di 2 libri distinti giudicati in quel tema
    AND (
      SELECT COUNT(DISTINCT L2.idLibro)
      FROM LIBRO L2
      JOIN GIUDIZIO G2  ON G2.idLibro = L2.idLibro
      JOIN COMPETIZIONE C2 ON C2.idComp = G2.idComp
      WHERE L2.idAutore = A.idAutore
        AND C2.tema = C.tema
    ) < 2
)