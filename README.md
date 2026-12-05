# Sviluppo sostenibile globale: un'analisi SQL tra Paesi

**Dove intervenire per migliorare salute e accesso all'energia pulita?**
Analisi comparativa di 170+ Paesi su energia, emissioni, sanità, istruzione ed economia, con PostgreSQL.

📊 **[Guarda la presentazione completa (PDF)](Progetto_SQL_di_Andrea_Zignani.pptx.pdf)**

![SQL](https://img.shields.io/badge/SQL-PostgreSQL-336791?logo=postgresql&logoColor=white)
![Excel](https://img.shields.io/badge/Data%20prep-Excel-217346?logo=microsoftexcel&logoColor=white)
![Status](https://img.shields.io/badge/stato-completato-2E6F73)

---

## Indice

- [Il contesto](#il-contesto)
- [I dati](#i-dati)
- [Il metodo](#il-metodo)
- [Le domande di analisi](#le-domande-di-analisi)
- [Cosa ho trovato](#cosa-ho-trovato)
- [La raccomandazione](#la-raccomandazione)
- [Limiti dell'analisi](#limiti-dellanalisi)
- [Struttura del repository](#struttura-del-repository)
- [Come riprodurre l'analisi](#come-riprodurre-lanalisi)
- [Cosa ho imparato](#cosa-ho-imparato)

---

## Il contesto

Ho lavorato come **data analyst per un'organizzazione no profit** che promuove lo sviluppo sostenibile globale. L'obiettivo era confrontare i Paesi su sostenibilità, sanità, istruzione ed economia, e trasformare i dati in una **raccomandazione concreta**: dove concentrare un intervento, cosa fare e perché.

## I dati

| Dataset | Contenuto | Fonte |
|---|---|---|
| Global Country Information Dataset 2023 | Indicatori economici, demografici, sanitari, ambientali e di istruzione (195 Paesi) | [Kaggle](https://www.kaggle.com/datasets/nelgiriyewithana/countries-of-the-world-2023) |
| Global Data on Sustainable Energy | Accesso all'energia, fonti rinnovabili, emissioni di CO₂, PIL, serie storica 2000-2020 | [Kaggle](https://www.kaggle.com/datasets/anshtanwar/global-data-on-sustainable-energy) |

I due dataset sono stati caricati in PostgreSQL come tabelle `world_data` ed `energy_data`, collegate tramite `id_country`.

## Il metodo

1. **Preparazione in Excel**
   - Selezione delle sole colonne utili (eliminati capitale, valuta, prefisso telefonico, coordinate).
   - Numeri senza separatori delle migliaia, massimo 2 decimali, anno come intero.
   - Percentuali in forma decimale con 4 cifre (`0.4499` = 44,99%), colonne con suffisso `_rate`.
   - Colonne rinominate senza spazi né parentesi, nomi dei Paesi allineati tra i due file per permettere la JOIN.
2. **Analisi in SQL** (PostgreSQL + pgAdmin 4)
   - Filtri, ordinamenti e `LIMIT` per le classifiche.
   - `INNER JOIN` tra le due tabelle.
   - CTE (`WITH`) per rendere leggibili i passaggi intermedi.
   - Window function (`RANK() OVER`, `SUM() OVER`, `AVG() OVER`) per posizioni e medie.
   - Pivot con `MAX(CASE WHEN ...)` per confrontare il 2000 con il 2019.
   - `UNION ALL` + `GROUP BY` / `HAVING` per incrociare più classifiche.
   - `CORR()` per misurare le correlazioni, con trasformazione logaritmica `LN()` dove serve.
3. **Documentazione**: ogni query è commentata con *obiettivo*, *risultato atteso* e *risultato*.
4. **Presentazione**: i risultati sono raccolti in un deck di 13 slide che porta alla raccomandazione finale.

## Le domande di analisi

**Sostenibilità**
- Quali Paesi hanno la quota più alta e più bassa di energia primaria da fonti rinnovabili?
- Chi emette più CO₂ in rapporto alla popolazione, e non solo in valore assoluto?

**Sanità e istruzione**
- Quali sono i Paesi migliori e peggiori per aspettativa di vita, mortalità infantile e iscrizione universitaria?
- I Paesi in fondo alle classifiche sono sempre gli stessi?
- Quanto sono legati tra loro istruzione, salute, reddito e accesso all'energia pulita?

**Evoluzione temporale**
- Dove è cresciuta, e dove è calata di più, la quota di rinnovabili tra il 2000 e il 2019?

## Cosa ho trovato

### 1. Chi guida la transizione energetica (2019)

![Quota di rinnovabili 2019](images/01_rinnovabili_2019.png)

In testa ci sono i Paesi ricchi di idroelettrico e geotermia: **Islanda (80,1%)**, **Norvegia (67,1%)** e **Brasile (47,3%)**, seguiti da Svezia e Nuova Zelanda.
In fondo ci sono i produttori di petrolio e gas: Trinidad e Tobago, Turkmenistan, Oman, Arabia Saudita, Kuwait, Qatar e Algeria, tutti **sotto lo 0,3%**.

> Il dato sulle rinnovabili 2019 è disponibile solo per 72 Paesi su 176 e manca gran parte dell'Africa: le classifiche vanno lette come "i migliori tra i Paesi con il dato disponibile".

### 2. Pro capite la classifica delle emissioni cambia

![Emissioni di CO2 pro capite](images/02_emissioni_co2.png)

La media mondiale, calcolata in modo **ponderato** (emissioni totali ÷ popolazione totale), è di **4,38 t di CO₂ per abitante**.

| Paese | Posizione per emissioni totali | Posizione pro capite | t / abitante |
|---|---|---|---|
| Cina | 1° | 23° | 7,66 |
| Stati Uniti | 2° | 9° | 14,68 |
| India | 3° | 94° | 1,80 |
| Indonesia | 6° | 86° | 2,29 |
| Canada | 7° | 5° | 15,68 |
| Arabia Saudita | 8° | 6° | 15,28 |

Al primo posto pro capite c'è il **Qatar con 32,5 t**, oltre 7 volte la media mondiale, seguito da Bahrein, Kuwait ed Emirati Arabi Uniti.

### 3. Un gruppo di Paesi indietro su tutti i fronti

![Paesi in difficoltà su più indicatori](images/04_paesi_in_difficolta.png)

Ho unito le tre classifiche dei 10 peggiori (aspettativa di vita, mortalità infantile, iscrizione universitaria) e ho contato in quante compare ogni Paese.

- **In tutte e 3:** Repubblica Centrafricana, Ciad, Guinea Equatoriale, Sierra Leone, Somalia.
- **In 2 su 3:** Guinea-Bissau, Lesotho, Nigeria, Sud Sudan.

Sono tutti Paesi dell'Africa subsahariana. Nei 5 Paesi presenti in tutte le classifiche, l'accesso ai combustibili puliti per cucinare va dallo **0,7% al 24%**, contro una **media del 67%**. La Guinea Equatoriale ha un PIL pro capite di circa 8.400 $ ma solo il 24% di accesso: la ricchezza da sola non basta a portare energia pulita nelle case.

### 4. Sviluppo, salute ed energia pulita si muovono insieme

![Correlazioni](images/03_correlazioni.png)

| Coppia di indicatori | r (Pearson) |
|---|---|
| **log(PIL pro capite) – aspettativa di vita** | **+0,85** |
| Combustibili puliti – tasso di natalità | −0,84 |
| Combustibili puliti – aspettativa di vita | +0,82 |
| Combustibili puliti – mortalità infantile | −0,81 |
| Iscrizione universitaria – aspettativa di vita | +0,72 |
| PIL pro capite (scala originale) – aspettativa di vita | +0,65 |

**Un passaggio importante.** Nella prima versione il PIL sembrava il fattore più debole (0,65). Ma il PIL pro capite ha una distribuzione molto sbilanciata e il suo legame con la salute non è lineare: 1.000 $ in più contano moltissimo in Ciad e quasi niente in Svizzera. La correlazione di Pearson misura solo relazioni lineari, quindi ho applicato il **logaritmo** al PIL: il coefficiente sale a **0,85** e la classifica si ribalta.

La lezione: questi indicatori crescono tutti insieme, e una correlazione alta non dice cosa causa cosa.

### 5. Rinnovabili 2000-2019: due transizioni diverse

![Rinnovabili 2000-2019](images/05_rinnovabili_2000_2019.png)

| Aumento maggiore | | Calo maggiore | |
|---|---|---|---|
| Danimarca | +26,8 pp | Guinea Equatoriale | −39,3 pp |
| Uruguay | +22,0 pp | Bangladesh | −34,3 pp |
| Islanda | +20,4 pp | Ghana | −29,8 pp |
| Bosnia ed Erzegovina | +17,7 pp | Cambogia | −28,2 pp |
| Gabon | +17,1 pp | Indonesia | −26,5 pp |

Gli aumenti vengono soprattutto da Paesi europei con politiche energetiche mirate (eolico, biomasse moderne). I cali invece **non sono passi indietro**: questa metrica include la legna bruciata in casa, quindi un calo nei Paesi a basso e medio reddito spesso significa che le famiglie passano dalla legna a elettricità o gas per cucinare.

## La raccomandazione

**Portare energia pulita in cucina dove serve di più.**

![Raccomandazione](images/06_raccomandazione.png)

| | |
|---|---|
| **Dove** | I 5 Paesi indietro su tutti gli indicatori: Repubblica Centrafricana, Ciad, Guinea Equatoriale, Sierra Leone, Somalia. |
| **Cosa** | Progetti per sostituire legna e carbone vegetale con GPL o elettricità per cucinare. |
| **Perché** | Il fumo di legna e carbone in casa ha effetti sulla salute ben documentati (malattie respiratorie e cardiovascolari), soprattutto per donne e bambini. In più l'accesso si può misurare anno per anno, quindi l'impatto dell'intervento è monitorabile. |

La raccomandazione non si basa sulla correlazione (che non dimostra un rapporto di causa), ma sull'evidenza sanitaria sull'inquinamento domestico. I dati servono a dire **dove** l'intervento è più urgente.

## Limiti dell'analisi

- **Dati mancanti:** la quota di rinnovabili 2019 copre solo 72 Paesi su 176, con gran parte dell'Africa assente.
- **Anni diversi:** gli indicatori di `world_data` si riferiscono all'edizione 2023, quelli energetici al 2019.
- **Correlazione ≠ causalità:** i coefficienti descrivono relazioni tra Paesi, non effetti causali.
- **Classifiche "top 10":** sono sensibili alla soglia scelta. Un Paese all'11° posto non è molto diverso dal 10°.

## Struttura del repository

```
├── README.md
├── Progetto_SQL_Andrea_Zignani.sql      # tutte le query, commentate
├── Progetto_SQL_di_Andrea_Zignani.pdf   # presentazione completa
├── images/                              # slide dei risultati usate nel README
└── data/
    ├── world_data_2023_clean.csv
    └── global_data_on_sustainable_energy_clean.csv
```

## Come riprodurre l'analisi

1. Crea un database PostgreSQL.
2. Crea le tabelle `world_data` ed `energy_data` e importa i CSV della cartella `data/` (ad esempio con l'Import/Export di pgAdmin 4).
3. Aggiungi la colonna `id_country` per collegare le due tabelle.
4. Esegui le query di `Progetto_SQL_Andrea_Zignani.sql` una alla volta: ogni blocco ha nel commento il risultato atteso.

## Cosa ho imparato

- **Ogni numero in una slide deve avere una query alle spalle.** Ho ricontrollato tutti i valori della presentazione sui dati.
- **La scelta della metrica cambia la storia:** media semplice o ponderata, emissioni totali o pro capite, PIL lineare o logaritmico.
- **Una correlazione alta non basta per una raccomandazione.** Serve un argomento che spieghi il perché.
- **Leggere bene la definizione degli indicatori evita conclusioni sbagliate:** il "calo delle rinnovabili" in alcuni Paesi è in realtà un progresso.

---

**Andrea Zignani** · Studente di Fisica all'Università di Milano-Bicocca, in formazione come Data Analyst / Data Scientist