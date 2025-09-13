-- Selezionare gli autori della nazione 'Italy' che hanno scritto  almeno un articolo per una conferenza tenutasi in 'USA'
SELECT A.*
FROM Autore A
	JOIN Scrive S ON A.idautore = S.idautore
	JOIN Articolo AR ON S.idarticolo = AR.idarticolo
	JOIN Conferenza C ON AR.TitoloConferenza = C.titolo
	AND AR.AnnoConferenza = C.Anno
WHERE A.NazioneAutore = 'Italy'
AND C.NazioneConferenza = 'USA'

-- Selezionare gli autori che non hanno articoli in conferenze del 2020,  
-- ovvero per i quali  non ci sono articoli scritti  in conferenze del 2020
SELECT A.*
FROM AUTORE A
WHERE A.idautore NOT IN (
							SELECT S.idautore
							FROM Scrive S
								JOIN Articolo AR ON S.idarticolo = AR.idarticolo
							WHERE AR.AnnoConferenza = 2020)

-- Creare una vista StessaNazioneAnno(Titolo1,Titolo2,NAZIONECONFERENZA,Anno) tale che la conferenza con Titolo1 si è tenuta 
-- nella stessa Nazione e nello stesso Anno della conferenza con Titolo2
CREATE VIEW StessaNazioneAnno(Titolo1,Titolo2,NAZIONECONFERENZA,Anno)
AS
SELECT DISTINCT C1.titolo, C2.titolo, C1.NazioneConferenza, C1.Anno
FROM Conferenza C1
	JOIN Conferenza C2 ON C1.NazioneConferenza = C2.NazioneConferenza
	AND C1.Anno = C2.Anno
WHERE C1.titolo > C2.titolo

-- Selezionare gli autori che per l'anno 2022 (anno della conferenza) hanno  scritto più articoli che per l'anno 2020
select  a1.*, COUNT(*) AS NUMERO_ARTICOLI
from Autore a1
    join Scrive s1 on a1.idautore = s1.idautore
    join Articolo Art on Art.idarticolo=S1.idarticolo
where AnnoConferenza=2022
group by a1.idautore, a1.afferenza, a1.cognome, a1.nome, a1.NazioneAutore
HAVING COUNT(*) >   (SELECT COUNT(*)
                        from Scrive s2
                        join Articolo Art on Art.idarticolo=S2.idarticolo
                        where AnnoConferenza=2020 and s2.idautore=a1.idautore  )

-- Scrivere una vista AutoreConDueArticoli che individua gli autori (tutti gli attributi)  che hanno scritto esattamente due articoli
-- Quindi usare tale vista per individuare le conferenze (tutti gli attributi) in cui non c'è nessun articolo  scritto da un autore di
-- NazioneAutore='China' che è nella vista AutoreConDueArticoli
CREATE VIEW AutoreConDueArticoli
AS
SELECT A.idautore, A.nome, A.cognome, A.afferenza, A.NazioneAutore
FROM Autore A
	JOIN Scrive S ON A.idautore = S.idautore
GROUP BY A.idautore, A.nome, A.cognome, A.afferenza, A.NazioneAutore
HAVING COUNT(DISTINCT S.idarticolo) = 2

SELECT *
FROM Conferenza C
WHERE NOT EXISTS (
					SELECT *
					FROM ARTICOLO AR
					JOIN Scrive S ON AR.idarticolo = S.idarticolo
					JOIN AutoreConDueArticoli A2 ON S.idautore = A2.idautore
					WHERE A2.NazioneAutore = 'China'
					AND AR.TitoloConferenza = C.titolo
					AND AR.AnnoConferenza = C.Anno)