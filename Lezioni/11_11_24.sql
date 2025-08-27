-- PRIMARY KEY

CREATE TABLE persona(
	CF varchar(20) PRIMARY KEY,
	nome varchar(50),
	cognome varchar(50)
);

-- testo inserendo le seguenti due insert, la seconda darà errore perchè si ripete a come CF che è primary key
INSERT INTO persona VALUES('a', 'b', 'c')
INSERT INTO persona VALUES('a', 'b1', 'c')

-- creo una nuova tabela che ha come chiave primaria la coppia di attributi (nome, cognome)
DROP TABLE persona
CREATE TABLE persona(
	CF varchar(20),
	nome varchar(50),
	cognome varchar(50)
	PRIMARY KEY (nome, cognome)
);

-- inserendo i valori di prima l'esecuzione non avrà errori
INSERT INTO persona VALUES('a', 'b', 'c')
INSERT INTO persona VALUES('a', 'b1', 'c')
SELECT * FROM persona

-- FOREIGN KEY

CREATE TABLE comune(
	comune VARCHAR(50) PRIMARY KEY,
	provincia VARCHAR(50)
);

--foreign key come vincolo di colonna
DROP TABLE persona
CREATE TABLE persona (
	CF VARCHAR(50) PRIMARY KEY,
	nome VARCHAR(50),
	cognome VARCHAR(50),
	comune_di_residenza VARCHAR(50) REFERENCES comune(comune) 
);

-- foreign key come vincolo di tabella
DROP TABLE persona
CREATE TABLE persona (
	CF VARCHAR(50) PRIMARY KEY,
	nome VARCHAR(50),
	cognome VARCHAR(50),
	comune_di_residenza VARCHAR(50),
	FOREIGN KEY(comune_di_residenza) REFERENCES comune
);

-- provo degli inserimenti
INSERT INTO comune VALUES('Sasso di Castalda', 'PZ')
INSERT INTO comune VALUES('Lama Mocogno', 'MO')
INSERT INTO comune VALUES('Rubiera', 'RE')
SELECT * FROM comune

-- nella tabella di riferimento aggiungo i seguenti valori 
INSERT INTO persona VALUES('BNVDNC0', 'Domenico', 'Beneventano', 'Sasso di Castalda')
INSERT INTO persona VALUES('BNVDNC1', 'Domenico', 'Beneventano', 'Sasso di Castalda')
INSERT INTO persona VALUES('CPPMTT0', 'Matteo', 'Coppa', NULL)

-- il seguente inserimento invece fallirà
INSERT INTO persona VALUES('ZCCLCU0', 'Luca', 'Zecchini', 'Lama M.')

-- NOT NULL
-- come vincolo di colonna
DROP TABLE persona
CREATE TABLE persona(
	CF varchar(20) PRIMARY KEY,
	nome varchar(50) NOT NULL,
	cognome varchar(50) NOT NULL
);

-- come vincolo di tabella
DROP TABLE persona
CREATE TABLE persona(
	CF varchar(20) PRIMARY KEY,
	nome varchar(50),
	cognome varchar(50),
	CHECK (nome IS NOT NULL and cognome IS NOT NULL)
);

-- l'inserimento sarà possibile per il primo dei due valori
INSERT INTO persona VALUES('BNVDNC0', 'Domenico', 'Beneventano')
INSERT INTO persona VALUES('ZCCLCU0', NULL, 'Zecchini')

-- UNIQUE
DROP TABLE persona
CREATE TABLE persona(
	CF varchar(20) PRIMARY KEY,
	nome varchar(50),
	cognome varchar(50),
	UNIQUE(nome, cognome)
);

-- il secondo di questi inserimenti fallirà
INSERT INTO persona VALUES('BNVDNC0', 'Domenico', 'Beneventano')
INSERT INTO persona VALUES('BNVDNC1', 'Domenico', 'Beneventano')

-- CHECK
DROP TABLE persona
CREATE TABLE persona(
	CF varchar(20) PRIMARY KEY,
	nome varchar(50),
	cognome varchar(50),
	eta INT CHECK(eta > 0 and eta < 120)
);

-- questa insert darà errore
INSERT INTO persona VALUES('BNVDNC1', 'Domenico', 'Beneventano', 158)

-- ESERCIZIO
-- 1. nessuna chiave
CREATE TABLE RubricaTelefonica(
	nome VARCHAR(50),
	cognome VARCHAR(50),
	NumeroTelefono VARCHAR(50)
)

-- 2. Chiave primaria (nome, cognome, NumeroTelefono)
DROP TABLE RubricaTelefonica
CREATE TABLE RubricaTelefonica(
	nome VARCHAR(50),
	cognome VARCHAR(50),
	NumeroTelefono VARCHAR(50)
	PRIMARY KEY (nome, cognome, NumeroTelefono)
)

-- 3. Chiave primaria (nome, cognome)
DROP TABLE RubricaTelefonica
CREATE TABLE RubricaTelefonica(
	nome VARCHAR(50),
	cognome VARCHAR(50),
	NumeroTelefono VARCHAR(50)
	PRIMARY KEY (nome, cognome)
)

-- 4. Chiave primaria (NumeroTelefono)
DROP TABLE RubricaTelefonica
CREATE TABLE RubricaTelefonica(
	nome VARCHAR(50),
	cognome VARCHAR(50),
	NumeroTelefono VARCHAR(50)
	PRIMARY KEY (NumeroTelefono)
)

-- 5. Chiave primaria (nome, cognome) chiave alternativa NumeroTelefono 
DROP TABLE RubricaTelefonica
CREATE TABLE RubricaTelefonica(
	nome VARCHAR(50),
	cognome VARCHAR(50),
	NumeroTelefono VARCHAR(50) NOT NULL,
	PRIMARY KEY (nome, cognome),
	UNIQUE (NumeroTelefono)
)