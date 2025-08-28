CREATE TABLE Negozio (
    Negozio VARCHAR(22) PRIMARY KEY,
    Citta VARCHAR(22)
);

CREATE TABLE Vendita (
    Negozio VARCHAR(22),
    Cliente VARCHAR(22),
    Prodotto VARCHAR(22),
    PRIMARY KEY (Negozio, Cliente, Prodotto),
    FOREIGN KEY (Negozio) REFERENCES Negozio(Negozio) ON DELETE CASCADE
);

INSERT INTO Negozio (Negozio, Citta) VALUES ('N_A_MO', 'Modena');
INSERT INTO Negozio (Negozio, Citta) VALUES ('N_A_RE', 'Reggio');
INSERT INTO Negozio (Negozio, Citta) VALUES ('N_B_MO', 'Modena');
INSERT INTO Negozio (Negozio, Citta) VALUES ('N_C_MO', 'Modena');

INSERT INTO Vendita (Negozio, Cliente, Prodotto) VALUES ('N_B_MO', 'ClienteA', 'ProdottoA');
INSERT INTO Vendita (Negozio, Cliente, Prodotto) VALUES ('N_B_MO', 'ClienteB', 'ProdottoA');
INSERT INTO Vendita (Negozio, Cliente, Prodotto) VALUES ('N_C_MO', 'ClienteC', 'ProdottoB');
INSERT INTO Vendita (Negozio, Cliente, Prodotto) VALUES ('N_C_MO', 'ClienteD', 'ProdottoA');
INSERT INTO Vendita (Negozio, Cliente, Prodotto) VALUES ('N_A_MO', 'ClienteB', 'ProdottoA');
INSERT INTO Vendita (Negozio, Cliente, Prodotto) VALUES ('N_A_RE', 'ClienteB', 'ProdottoB');
INSERT INTO Vendita (Negozio, Cliente, Prodotto) VALUES ('N_C_MO', 'ClienteB', 'ProdottoB');

SELECT DISTINCT V1.Cliente, V2.Cliente
FROM Vendita V1
                JOIN Vendita V2 ON (V1.Prodotto = V2.Prodotto)
                JOIN Negozio N1 ON (V1.Negozio = N1.Negozio)
                JOIN Negozio N2 ON (V2.Negozio = N2.Negozio)
WHERE N1.Citta = N2.Citta
AND V1.Cliente > V2.Cliente

SELECT DISTINCT V1.Cliente, V2.Cliente
FROM Vendita V1
                JOIN Vendita V2 ON (V1.Negozio = V2.Negozio)
WHERE V1.Cliente > V2.Cliente

SELECT V1.Cliente, V2.Cliente
FROM Vendita V1
                JOIN VENDITA V2 ON (V1.Negozio = V2.Negozio)
WHERE V1.Prodotto = V2.Prodotto
AND V1.Cliente > V2.Cliente

SELECT DISTINCT V1.Negozio, V2.Negozio
FROM Vendita V1
                JOIN Vendita V2 ON (V1.Cliente = V2.Cliente)
WHERE V1.Negozio > V2.Negozio

SELECT DISTINCT N1.Negozio, N2.Negozio
FROM Negozio N1
                JOIN Negozio N2 ON (N1.Citta = N2.Citta)
                JOIN Vendita V1 ON (N1.Negozio = V1.Negozio)
                JOIN Vendita V2 ON (N2.Negozio = V2.Negozio)
WHERE V1.Cliente = V2.Cliente
AND N1.Negozio > N2.Negozio

SELECT V1.Negozio, V2.Negozio
FROM Vendita V1
                JOIN Vendita V2 ON (V1.Cliente = V2.Cliente)
WHERE V1.Prodotto = V2.Prodotto
AND V1.Negozio > V2.Negozio

SELECT DISTINCT N1.Negozio, N2.Negozio
FROM Negozio N1
                JOIN Negozio N2 ON (N1.Citta = N2.Citta)
                JOIN Vendita V1 ON (N1.Negozio = V1.Negozio)
                JOIN Vendita V2 ON (N2.Negozio = V2.Negozio)
WHERE V1.Prodotto = V2.Prodotto
AND V1.Cliente = V2.Cliente
AND N1.Negozio > N2.Negozio