SET DATEFORMAT mdy

create table S(
Matr char(2) PRIMARY KEY,
SNome varchar(20) not null,
Citta char(2) null,
ACorso int not null,
Dip varchar(10) null)
go
create table D(
CD char(2) PRIMARY KEY,
CNome varchar(20) not null,
Citta char(2) null)
go
create table C(
CC char(2) PRIMARY KEY,
CNome varchar(20) not null,
CD char(2) not null references D)
go
create table E(
Matr char(2) references S,
CC char(2) references C,
Data date not null,
Voto int not null check ((voto>=18 and voto <=30) or (voto=33)),
PRIMARY KEY (Matr,CC) )
go


--inserimento degli studenti
Insert into S (Matr,SNome,Citta,ACorso,Dip)
values ('M1','Lucia Quaranta','SA',1,'DA')
Insert into S (Matr,SNome,Citta,ACorso,Dip)
values ('M2','Giacomo Tedesco','PA',2,'DB')
Insert into S (Matr,SNome,Citta,ACorso,Dip)
values ('M3','Carla Longo','MO',1,'DA')
Insert into S (Matr,SNome,Citta,ACorso,Dip)
values ('M4','Ugo Rossi','MO',1,'DB')
Insert into S (Matr,SNome,Citta,ACorso,Dip)
values ('M5','Valeria Neri','MO',2,'DA')
Insert into S (Matr,SNome,Citta,ACorso,Dip)
values ('M6','Giuseppe Verdi','BO',1,'DB')
Insert into S (Matr,SNome,Citta,ACorso,Dip)
values ('M7','Maria Russo','SA',1,'DA')
Insert into S (Matr,SNome,Citta,ACorso,Dip)
values ('M8','Marco Rossi','MO',2,'DA')
Insert into S (Matr,SNome,Citta,ACorso,Dip)
values ('M9','Francesca Verde','BO',2,'DB')

--inserimento dei docenti
insert into D (CD,CNome,Citta)
values ('D1','Paolo Rossi','MO')
insert into D (CD,CNome,Citta)
values ('D2','Maria Pastore','BO')
insert into D (CD,CNome,Citta)
values ('D3','Paola Caboni','FI')


--inserimento dei corsi
Insert into C(CC,CNome,CD)
values ('C1','Fisica 1','D1')
Insert into C(CC,CNome,CD)
values ('C2','Analisi Matematica 1','D2')
Insert into C(CC,CNome,CD)
values ('C3','Fisica 2','D1')
Insert into C(CC,CNome,CD)
values ('C4','Analisi Matematica 2','D3')


--inserimento degli esami
Insert into E (Matr,CC,Data,Voto)
values ('M1','C1','06-29-1995',24)
Insert into E (Matr,CC,Data,Voto)
values ('M1','C2','08-09-1996',33)
Insert into E (Matr,CC,Data,Voto)
values ('M1','C3','03-12-1996',30)
Insert into E (Matr,CC,Data,Voto)
values ('M2','C1','06-29-1995',28)
Insert into E (Matr,CC,Data,Voto)
values ('M2','C2','07-07-1996',24)
Insert into E (Matr,CC,Data,Voto)
values ('M3','C2','07-07-1996',27)
Insert into E (Matr,CC,Data,Voto)
values ('M3','C3','11-11-1996',25)
Insert into E (Matr,CC,Data,Voto)
values ('M4','C3','11-11-1996',33)
Insert into E (Matr,CC,Data,Voto)
values ('M6','C2','01-02-1996',28)
Insert into E (Matr,CC,Data,Voto)
values ('M7','C1','06-29-1995',24)
Insert into E (Matr,CC,Data,Voto)
values ('M7','C2','04-11-1996',26)
Insert into E (Matr,CC,Data,Voto)
values ('M7','C3','06-23-1996',27)

-- Creazione di una vista

CREATE VIEW StudentiPrimoAnno AS
SELECT Matr, Citta, ACorso
FROM S
WHERE S.ACorso = 1

SELECT *
FROM StudentiPrimoAnno

-- Viste aggiornabili

CREATE VIEW StudentiBiennio AS
SELECT S.Matr, S.Citta, S.ACorso
FROM S
WITH CHECK OPTION

SELECT *
FROM S

UPDATE StudentiBiennio
SET ACorso = 2
WHERE Matr = 'M1'

-- Con le viste aggiornabili si modifica anche la tabella di base

SELECT *
FROM S

-- GROUP BY

SELECT E.Matr, AVG(E.VOTO) AS MediaVoto
FROM E
GROUP BY MATR

-- HAVING

SELECT E.Matr, AVG(E.VOTO) AS MediaVoto
FROM E
GROUP BY MATR
HAVING AVG(E.VOTO) >= 28

-- Esempi Interrogazioni

-- Per ogni CittaStud il Dipartimento (DIP) dello studente con ACorso più alto

SELECT S1.Citta, S1.Dip, S1.ACorso
FROM S S1
WHERE S1.ACorso >= ALL (
		SELECT S2.ACorso
		FROM S S2
		WHERE S2.Citta = S1.Citta
		)

-- Per ogni DIP la CittaStud dello studente con Acorso più alto

SELECT S1.Dip, S1.Citta, S1.ACorso
FROM S S1
WHERE S1.ACorso >= ALL (
		SELECT S2.ACorso
		FROM S S2
		WHERE S2.Dip = S1.Dip
		)

-- Per ogni CittaStud il dipartimento con più studenti

SELECT Citta, Dip, COUNT(*) AS NumeroStudenti
FROM S S1
GROUP BY Citta, Dip
HAVING COUNT(*) >= ALL (
				SELECT COUNT(*)
				FROM S S2
				WHERE S1.Citta = S2.Citta
				GROUP BY S2.Dip
				)

-- Per ogni Dip la Cittastud con più studenti

SELECT CITTA, Dip, COUNT(*) AS NumStud
FROM S S1
GROUP BY Citta, Dip
HAVING COUNT(*) >= ALL (
				SELECT COUNT(*)
				FROM S S2
				WHERE S1.Dip = S2.Dip
				GROUP BY S2.Citta
				)

-- Per ogni CittaStud il Docente (CD) con più esami

SELECT S1.Citta, C1.CD, COUNT(*) AS NumEsami
FROM S S1
		JOIN E E1 ON (S1.Matr = E1.Matr)
		JOIN C C1 ON (E1.CC = C1.CC)
GROUP BY S1.Citta, C1.CD
HAVING COUNT(*) >= ALL(
						SELECT COUNT(*)
						FROM S S2
						JOIN E E2 ON (S2.Matr = E2.Matr)
						JOIN C C2 ON (E2.CC = C2.CC)
						WHERE S1.Citta = S2.Citta
						GROUP BY S2.Citta, C2.CD
						)

-- Selezionare gli studenti che nel 1995 hanno fatto lo stesso numero di esami fatti nel 1996

SELECT E1.Matr, COUNT(*) AS NumEsami
FROM E E1
WHERE YEAR(E1.Data) = 1995
GROUP BY E1.Matr
HAVING COUNT(*) = (
		SELECT COUNT (*)
		FROM E E2
		WHERE YEAR(E2.Data) = 1996
		AND E1.Matr = E2.Matr
		)

-- Selezionare per ogni Anno gli studenti con la somma di voti più alta

SELECT YEAR(E1.Data) AS Anno, E1.Matr, SUM(E1.Voto) AS SommaVoti
FROM E E1
GROUP BY YEAR(E1.Data), E1.Matr
HAVING SUM(E1.Voto) >= ALL (
							SELECT SUM(E2.Voto)
							FROM E E2
							WHERE YEAR(E1.Data) = YEAR(E2.Data)
							GROUP BY E2.Matr
							)