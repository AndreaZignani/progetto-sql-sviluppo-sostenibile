-- 1) SOSTENIBILITA'

/*
TOP 10 Paesi per Energia Primaria derivata da fonti rinnovabili.

OBIETTIVO:
Individuare i 10 Paesi con la quota più alta di energia primaria
proveniente da fonti rinnovabili nel 2019, per capire chi è più
avanti nella transizione energetica.

RISULTATO ATTESO:
Una classifica di 10 Paesi con la relativa quota in cui
in testa mi aspetto Paesi ricchi di risorse idroelettriche
e geotermiche.

NOTA SUI DATI:
La colonna renewables_rate nel 2019 è disponibile solo per 72 Paesi
su 176, e gran parte dell'Africa resta fuori. La classifica va letta
come "i migliori tra i Paesi con il dato disponibile", non come una
classifica mondiale completa. Lo stesso vale per la query BOTTOM 10.

RISULTATO:
Ipotesi confermata: in testa Islanda (80,1%, geotermia e idroelettrico),
Norvegia (67,1%) e Brasile (47,3%), seguiti da Svezia, Nuova Zelanda,
Austria e Svizzera.
*/
SELECT country, renewables_rate
FROM energy_data
WHERE year = 2019 AND renewables_rate IS NOT NULL
ORDER BY renewables_rate DESC
LIMIT 10;


/*
BOTTOM 10 Paesi per Energia Primaria derivata da fonti rinnovabili.

OBIETTIVO:
Individuare i 10 Paesi con la quota più bassa di energia primaria da
fonti rinnovabili nel 2019, per capire dove la transizione energetica
è più indietro.

RISULTATO ATTESO:
Una classifica di 10 Paesi con quote vicine allo zero (meno dell'1%),
saranno soprattutto Paesi produttori di petrolio e gas, che hanno
energia fossile abbondante e a basso costo.

RISULTATO:
Trinidad e Tobago, Turkmenistan, Oman, Arabia
Saudita, Kuwait, Qatar e Algeria sono tutti sotto lo 0,3%.
*/
SELECT country, renewables_rate
FROM energy_data
WHERE year = 2019 AND renewables_rate IS NOT NULL
ORDER BY renewables_rate ASC
LIMIT 10;


/*
Confronto emissione CO2 per persona con la media mondiale.

OBIETTIVO:
Calcolare le emissioni di CO2 per abitante di ogni Paese nel 2019
e affiancarle alla media mondiale, per
distinguere chi inquina di più in rapporto alla popolazione e non
solo in valore assoluto.

RISULTATO ATTESO:
Una classifica dei Paesi con le tonnellate di CO2 per persona,
la media mondiale e la posizione in classifica. Mi aspetto
che i grandi emettitori risultino molto più in basso,
in quanto hanno la popolazione molto più elevata rispetto agli altri Paesi.

RISULTATO:
Media 4,38 t/persona.
- Scendono molto: Cina (1° per emissioni totali, 23° pro capite
  con 7,66 t), India (3° → 94°, 1,8 t), Indonesia (6° → 86°), Messico (9° → 70°).
- Restano in alto: Stati Uniti (2° → 9°, 14,68 t), Canada (7° → 5°),
  Arabia Saudita (8° → 6°).
- In testa ci sono piccoli Paesi produttori di petrolio e gas:
  Qatar (32,47 t), Bahrein, Kuwait, Emirati Arabi Uniti.
*/
WITH emissions_per_person AS (
	SELECT w.country,
		   e.co2_emissions_kt_by_country,
		   w.population,
		   e.co2_emissions_kt_by_country * 1000 / w.population AS co2_emission_per_person
	FROM world_data w
	INNER JOIN energy_data e
			ON w.id_country = e.id_country
	WHERE e.year = 2019 AND e.co2_emissions_kt_by_country IS NOT NULL
)

SELECT country,
       ROUND(co2_emission_per_person, 2) AS co2_emission_per_person,
       ROUND(SUM(co2_emissions_kt_by_country) OVER () * 1000
             / SUM(population) OVER (), 2) AS media_mondiale,
	   RANK() OVER(ORDER BY co2_emission_per_person DESC) AS posizione_pro_capite,
	   RANK() OVER(ORDER BY co2_emissions_kt_by_country DESC) AS posizione_totale
FROM emissions_per_person
ORDER BY co2_emission_per_person DESC;


-- 2) SANITA' e EDUCAZIONE

/*
Migliori e peggiori Paesi per Aspettativa di Vita

OBIETTIVO:
Individuare i 10 Paesi con l'aspettativa di vita più alta e i 10 con
quella più bassa.

RISULTATO ATTESO:
Voglio capire quanto è ampio il divario tra i due estremi e 
se i Paesi di ciascun gruppo hanno caratteristiche
comuni, come l'area geografica.
*/
(SELECT 'Migliori' AS gruppo, country, life_expectancy
 FROM world_data
 WHERE life_expectancy IS NOT NULL
 ORDER BY life_expectancy DESC
 LIMIT 10)
UNION ALL
(SELECT 'Peggiori', country, life_expectancy
 FROM world_data
 WHERE life_expectancy IS NOT NULL
 ORDER BY life_expectancy ASC
 LIMIT 10);

/*
Migliori e peggiori Paesi per Mortalità Infantile

OBIETTIVO:
Individuare i 10 Paesi con la mortalità infantile più bassa (migliori)
e i 10 con la più alta (peggiori).

RISULTATO ATTESO:
Voglio verificare se i Paesi in fondo a questa classifica sono gli
stessi che hanno l'aspettativa di vita più bassa, cioè se esiste un
gruppo di Paesi in difficoltà su tutti gli indicatori sanitari.
*/
(SELECT 'Migliori' AS gruppo, country, infant_mortality
 FROM world_data
 WHERE infant_mortality IS NOT NULL
 ORDER BY infant_mortality ASC
 LIMIT 10)
UNION ALL
(SELECT 'Peggiori', country, infant_mortality
 FROM world_data
 WHERE infant_mortality IS NOT NULL
 ORDER BY infant_mortality DESC
 LIMIT 10);

/*
Migliori e peggiori Paesi per Educazione

OBIETTIVO:
Individuare i 10 Paesi con il tasso di iscrizione all'istruzione
accademica più alto e i 10 con il più basso.

RISULTATO ATTESO:
Capire la differenza di accesso all'istruzione superiore nel mondo e se i Paesi più indietro
nell'istruzione coincidono con quelli più indietro nella sanità.
*/
(SELECT 'Migliori' AS gruppo, country, gtee_rate
 FROM world_data
 WHERE gtee_rate IS NOT NULL
 ORDER BY gtee_rate DESC
 LIMIT 10)
UNION ALL
(SELECT 'Peggiori', country, gtee_rate
 FROM world_data
 WHERE gtee_rate IS NOT NULL
 ORDER BY gtee_rate ASC
 LIMIT 10);


/*
Paesi in difficoltà su più indicatori (sanità e istruzione)

OBIETTIVO:
I Paesi in fondo alle classifiche sono sempre gli stessi?
Unisco i tre gruppi dei 10 peggiori (aspettativa di vita, mortalità
infantile, iscrizione all'università) e conto in quante classifiche
compare ogni Paese.

RISULTATO ATTESO:
Un elenco dei Paesi che compaiono in almeno 2 classifiche su 3,
con il numero di classifiche e quali sono.

RISULTATO:
Sì, esiste un gruppo di Paesi in difficoltà su tutti i fronti.
In tutte e 3 le classifiche: Somalia, Chad, Repubblica Centrafricana,
Sierra Leone, Guinea Equatoriale.
In 2 classifiche su 3: Nigeria, Lesotho, Guinea-Bissau, Sud Sudan.
*/
WITH peggiori AS (
	(SELECT country
	 FROM world_data
	 WHERE life_expectancy IS NOT NULL
	 ORDER BY life_expectancy ASC
	 LIMIT 10)
	UNION ALL
	(SELECT country
	 FROM world_data
	 WHERE infant_mortality IS NOT NULL
	 ORDER BY infant_mortality DESC
	 LIMIT 10)
	UNION ALL
	(SELECT country
	 FROM world_data
	 WHERE gtee_rate IS NOT NULL
	 ORDER BY gtee_rate ASC
	 LIMIT 10)
)
SELECT country,
       COUNT(*) AS n_classifiche
FROM peggiori
GROUP BY country
HAVING COUNT(*) >= 2
ORDER BY n_classifiche DESC;

/*
Accesso ai combustibili puliti nei Paesi in difficoltà su più indicatori

OBIETTIVO:
Misurare l'accesso ai combustibili puliti per cucinare nei 5 Paesi
presenti in tutte e 3 le classifiche dei peggiori, e confrontarlo
con la media dei Paesi.

RISULTATO:
Repubblica Centrafricana 0,7%, Sierra Leone 0,7%, Somalia 2,9%,
Ciad 6,1%, Guinea Equatoriale 24% (con un PIL pro capite di circa 8.400 $).
Media dei Paesi: 67%.
*/
WITH accesso_2019 AS (
	SELECT country,
	       access_to_clean_fuels_for_cooking_rate,
	       AVG(access_to_clean_fuels_for_cooking_rate) OVER () AS media_paesi
	FROM energy_data
	WHERE year = 2019
)
SELECT country,
       ROUND(access_to_clean_fuels_for_cooking_rate * 100, 1) AS accesso_perc,
       ROUND(media_paesi * 100, 1) AS media_paesi_perc
FROM accesso_2019
WHERE country IN ('Central African Republic', 'Chad', 'Equatorial Guinea',
                  'Sierra Leone', 'Somalia')
ORDER BY accesso_perc;

/*
Correlazioni tra sanità, educazione, economia e accesso all'energia pulita

OBIETTIVO:
Misurare con il coefficiente di correlazione quanto 
sono legati tra loro alcuni indicatori di sviluppo:
  1. iscrizione universitaria e aspettativa di vita;
  2. accesso a combustibili puliti per cucinare e mortalità infantile;
  3. accesso a combustibili puliti per cucinare e aspettativa di vita;
  4. accesso a combustibili puliti per cucinare e tasso di natalità;
  5. PIL pro capite e aspettativa di vita;
  6. logaritmo del PIL pro capite e aspettativa di vita.

NOTA SUL PIL:
Il PIL pro capite ha una distribuzione molto sbilanciata (pochi Paesi
ricchissimi, moltissimi poveri) e il suo legame con l'aspettativa di
vita non è lineare: 1.000 $ in più pesano moltissimo in Ciad e quasi
niente in Svizzera. Pearson misura solo relazioni lineari, quindi
applico il logaritmo naturale (LN) al PIL, che misura le variazioni
in termini relativi (+10% di reddito conta allo stesso modo ovunque).
Escludo i valori nulli o non positivi, per cui LN non è definito.

RISULTATO ATTESO:
Capire se istruzione, salute, ricchezza e accesso all'energia
pulita si muovono insieme, e quale di questi fattori è più legato
alla salute della popolazione.

RISULTATO:
  1. iscrizione universitaria - aspettativa di vita:      r = +0,72
  2. combustibili puliti - mortalità infantile:            r = -0,81
  3. combustibili puliti - aspettativa di vita:            r = +0,82
  4. combustibili puliti - tasso di natalità:              r = -0,84
  5. PIL pro capite - aspettativa di vita:                 r = +0,65
  6. LN(PIL pro capite) - aspettativa di vita:             r = +0,85
Tutti gli indicatori si muovono insieme. Il confronto tra il punto 3
e il punto 5 (0,82 contro 0,65) era falsato dalla non linearità del
PIL: con la trasformazione logaritmica il legame tra reddito e salute
sale da 0,65 a 0,85 e supera quello dei combustibili puliti (0,82).
La classifica dei coefficienti si ribalta: il PIL non era un fattore
debole, era solo misurato nella scala sbagliata.

ATTENZIONE - CORRELAZIONE NON E' CAUSALITA':
L'accesso ai combustibili puliti cresce insieme a tutto il resto dello
sviluppo (reddito, istruzione, sanità), quindi una correlazione alta
non dimostra che siano i combustibili puliti a far vivere più a lungo.
La raccomandazione sulla cucina pulita resta valida per un motivo
diverso: l'inquinamento dell'aria domestica prodotto bruciando legna,
carbone e carbone vegetale per cucinare ha effetti sulla salute ben
documentati (malattie respiratorie e cardiovascolari, polmoniti nei
bambini piccoli). È questo l'argomento su cui poggia la raccomandazione,
non la gara tra coefficienti.
*/
SELECT CORR(gtee_rate, life_expectancy)
FROM world_data;

SELECT CORR(e.access_to_clean_fuels_for_cooking_rate, w.infant_mortality)
FROM energy_data e
INNER JOIN world_data w ON e.id_country = w.id_country
WHERE e.year = 2019;

SELECT CORR(e.access_to_clean_fuels_for_cooking_rate, w.life_expectancy)
FROM energy_data e
INNER JOIN world_data w ON e.id_country = w.id_country
WHERE e.year = 2019;

SELECT CORR(e.access_to_clean_fuels_for_cooking_rate, w.birth_rate)
FROM energy_data e
INNER JOIN world_data w ON e.id_country = w.id_country
WHERE e.year = 2019;

SELECT CORR(e.pil_per_capita, w.life_expectancy)
FROM energy_data e
INNER JOIN world_data w ON e.id_country = w.id_country
WHERE e.year = 2019;

SELECT CORR(LN(e.pil_per_capita), w.life_expectancy)
FROM energy_data e
INNER JOIN world_data w ON e.id_country = w.id_country
WHERE e.year = 2019 AND e.pil_per_capita > 0;


-- 3) EVOLUZIONE TEMPORALE

/*
Paesi con il maggiore aumento della quota di energia rinnovabile (2000-2019)

OBIETTIVO:
Confrontare per ogni Paese la quota di energia rinnovabile sul consumo
finale di energia nel 2000 e nel 2019, e individuare i 10 Paesi in cui
è aumentata di più. 

RISULTATO ATTESO:
Una classifica di 10 Paesi con la quota del 2000, quella del 2019 e la
variazione in punti percentuali.
Capire i migliori Paesi per transizione verso le energie rinnovabili
negli ultimi vent'anni.

RISULTATO:
Danimarca +26,8 pp (dal 10,7% al 37,5%), Uruguay +22,0, Islanda +20,4,
Bosnia ed Erzegovina +17,7, Gabon +17,1, Lituania +16,3, Finlandia +14,1,
Slovacchia +13,9, Germania +13,5, Svezia +13,1.
Prevalgono i Paesi europei, dove la crescita viene da politiche
energetiche mirate (eolico, biomasse moderne).
*/
WITH evoluzione_temp AS(
	SELECT country,
	MAX(CASE WHEN year=2000 THEN renewable_energy_share_in_final_energy_consumption_rate END) AS ren_rate_2000,
	MAX(CASE WHEN year=2019 THEN renewable_energy_share_in_final_energy_consumption_rate END) AS ren_rate_2019
	FROM energy_data
	GROUP BY country
)
SELECT country,
	   ROUND(ren_rate_2000 * 100, 2) AS quota_2000_perc,
	   ROUND(ren_rate_2019 * 100, 2) AS quota_2019_perc,
	   ROUND((ren_rate_2019 - ren_rate_2000) * 100, 2) AS variazione_pp
FROM evoluzione_temp
WHERE (ren_rate_2000 IS NOT NULL) AND (ren_rate_2019 IS NOT NULL)
ORDER BY (ren_rate_2019 - ren_rate_2000) DESC
LIMIT 10;


/*
Paesi con il maggiore calo della quota di energia rinnovabile (2000-2019)

OBIETTIVO:
Guardare la classifica opposta: i 10 Paesi in cui la quota di
rinnovabili sul consumo finale è scesa di più.

RISULTATO ATTESO:
Mi aspetterei Paesi che hanno aumentato l'uso di fossili, ma questa
metrica include le biomasse tradizionali,
quindi un calo può avere un significato diverso.

RISULTATO:
Guinea Equatoriale -39,3 pp, Bangladesh -34,3, Ghana -29,8,
Cambogia -28,2, Indonesia -26,5, Afghanistan -26,5, Samoa -25,5,
Saint Kitts e Nevis -25,1, Tagikistan -23,9, Benin -23,8.
Sono soprattutto Paesi a basso e medio reddito. Qui un calo non
indica un passo indietro nella transizione: spesso significa che
le famiglie passano dalla legna bruciata in casa a elettricità o gas.
*/
WITH evoluzione_temp AS(
	SELECT country,
	MAX(CASE WHEN year=2000 THEN renewable_energy_share_in_final_energy_consumption_rate END) AS ren_rate_2000,
	MAX(CASE WHEN year=2019 THEN renewable_energy_share_in_final_energy_consumption_rate END) AS ren_rate_2019
	FROM energy_data
	GROUP BY country
)
SELECT country,
	   ROUND(ren_rate_2000 * 100, 2) AS quota_2000_perc,
	   ROUND(ren_rate_2019 * 100, 2) AS quota_2019_perc,
	   ROUND((ren_rate_2019 - ren_rate_2000) * 100, 2) AS variazione_pp
FROM evoluzione_temp
WHERE (ren_rate_2000 IS NOT NULL) AND (ren_rate_2019 IS NOT NULL)
ORDER BY (ren_rate_2019 - ren_rate_2000) ASC
LIMIT 10;