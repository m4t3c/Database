SET DATEFORMAT mdy

create table S(
Matr char(2) PRIMARY KEY,
SNome varchar(20) not null,
Citta char(2) null,
ACorso int not null)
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
Insert into S (Matr,SNome,Citta,ACorso)
values ('M1','Lucia Quaranta','SA',1)
Insert into S (Matr,SNome,Citta,ACorso)
values ('M2','Giacomo Tedesco','PA',2)
Insert into S (Matr,SNome,Citta,ACorso)
values ('M3','Carla Longo','MO',1)
Insert into S (Matr,SNome,Citta,ACorso)
values ('M4','Ugo Rossi','MO',1)
Insert into S (Matr,SNome,Citta,ACorso)
values ('M5','Valeria Neri','MO',2)
Insert into S (Matr,SNome,Citta,ACorso)
values ('M6','Giuseppe Verdi','BO',1)
Insert into S (Matr,SNome,Citta,ACorso)
values ('M7','Maria Rossi',null,1)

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


-- SELF JOIN
-- Coppie di studenti che risiedono nella stessa città

SELECT S1.SNome, S2.SNome
FROM S AS S1
		JOIN S AS S2 ON (S1.Citta = S2.Citta)
WHERE S1.Matr > S2.Matr -- Serve < o > per evitare che mi dia le stesse coppie in ordine diverso

-- Matricola degli studenti che hanno sostenuto almeno uno degli esami sostenuti dallo studente 'Carla Longo'

SELECT DISTINCT E2.Matr
FROM S S1 
JOIN E E1 ON (S1.Matr = E1.Matr)
JOIN E E2 ON (E1.CC = E2.CC)
WHERE S1.SNome LIKE 'Carla Longo'
AND E1.Matr <> E2.Matr

DROP TABLE S
CREATE TABLE S  (Matr VARCHAR(3), SNome VARCHAR(10))
DROP TABLE C
CREATE TABLE C  (CC VARCHAR(3), CNome VARCHAR(10))
DROP TABLE E
CREATE TABLE E  (Matr VARCHAR(3), CC VARCHAR(3), voto integer)
DROP TABLE D

INSERT INTO S VALUES ('M1','Ada')
INSERT INTO S VALUES ('M2','Ugo')
INSERT INTO C VALUES ('C1','Bio')
INSERT INTO C VALUES ('C2','SQL')
INSERT INTO E VALUES ('M1','C1', 30)

-- LEFT JOIN
-- Studenti che hanno sostenuto esami con i relativi attributi di E inclusi gli studenti che non hanno sostenuto esami

SELECT *
FROM S LEFT JOIN E ON (S.Matr = E.Matr)

-- I corsi per i quali si sono sostenuti esami con i relativi attributi di E inclusi i corsi per i quali non vi sono stati esami sostenuti
SELECT *
FROM E RIGHT JOIN C ON (C.CC = E.CC)

-- 