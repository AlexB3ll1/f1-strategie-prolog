# Strategie di gara F1 in Prolog

**Stato del progetto** · Il simulatore confronta strategie a una e due soste, le ordina con Merge Sort e calcola il distacco dalla prima.

In una gara di 10 giri, quando conviene cambiare gomme? Con una sola sosta, il simulatore calcola il tempo di gara per ogni giro di sosta e ogni coppia di mescole diverse. Con tre mescole e nove giri di sosta possibili genera 54 strategie.

## Avvio

Installa [SWI-Prolog](https://www.swi-prolog.org/Download.html) e [scarica il progetto](https://github.com/AlexB3ll1/f1-strategie-prolog/archive/refs/heads/feature/soste-per-circuito.zip). Estrai lo ZIP, apri il terminale nella cartella che contiene `strategie.pl` ed esegui

```sh
swipl strategie.pl
```

Al prompt di Prolog incolla solo la query, incluso il punto finale. Per vedere le prime tre strategie su 10 giri, prova

```prolog
classificaStrategie(10, [Prima, Seconda, Terza | _]).
```

| Sosta dopo il giro | Partenza | Secondo stint | Tempo | Distacco |
| ---: | --- | --- | ---: | ---: |
| 5 | soft | media | 822,0 s | 0,0 s |
| 5 | media | soft | 822,0 s | 0,0 s |
| 4 | media | soft | 822,4 s | +0,4 s |

La query restituisce tre liste nel formato `[GiroSosta, Gomma1, Gomma2, TempoTotale]`. La tabella mostra anche il distacco calcolato rispetto alla prima. Per ottenere tutte le strategie usa `classificaStrategie(10, Classifica).` A parità di tempo il Merge Sort mantiene l’ordine di generazione.

Per simulare quattro giri su soft e sei su media, inserisci questa query nel terminale Prolog.

```prolog
strategia(10, 4, soft, media, T).
```

Il primo stint dura 316,8 secondi e il secondo 486. Con i 20 secondi della sosta il totale è **822,8 secondi**.

## Classifica generale con distacchi

Per confrontare una e due soste servono almeno tre giri. Prova

```prolog
classificaCompleta(10, [Prima, Seconda, Terza | _]).
```

Su 10 giri la classifica comprende 54 strategie a una sosta e 864 a due soste. Le prime due chiudono in 822 secondi a pari merito. La terza è a circa 0,4 secondi. I decimali possono mostrare piccole differenze dovute all'aritmetica in virgola mobile.

- `classificaGenerale/2` ordina le strategie per tempo totale. A parità di tempo quelle a due soste precedono quelle a una sosta perché vengono concatenate per prime.
- `classificaCompleta/2` aggiunge il distacco in secondi dopo il tempo totale. Usa queste righe per la visualizzazione. Per `trovaOttimale/2` e `mergeSort/2` usa le strategie senza distacco, perché leggono il tempo dall'ultimo campo.

## Trovare la strategia più veloce a una sosta

```prolog
strategiaOttimale(10, Migliore).
```

La risposta è `Migliore = [5, soft, media, 822.0]`. Il simulatore sceglie di partire con le soft e passare alle medie dopo cinque giri. Il tempo totale include la sosta.

Anche la sequenza media → soft al quinto giro richiede 822 secondi. A parità di tempo, `trovaOttimale/2` conserva la prima strategia nell’ordine di generazione. Se la gara dura un solo giro, manca un giro di sosta valido e il risultato è `[]`.

## Confrontare le alternative

| Query | Risultato |
| --- | --- |
| `tempoGiro(soft, 3, T).` | 79,6 secondi al terzo giro dello stint |
| `tempoStint(soft, 5, T).` | 398 secondi per cinque giri |
| `tutteStrategie(10, 4, L).` | Sei combinazioni di mescole per la sosta al quarto giro |
| `generaStrategie(10, L), length(L, N).` | 54 combinazioni, ciascuna nel formato `[GiroSosta, Gomma1, Gomma2, TempoTotale]` |

## Due soste

Per una gara di 50 giri con soste dopo il giro 15 e il giro 35, prova

```prolog
strategiaDueSoste(50, 15, 35, soft, media, hard, T).
```

I tre stint durano 15, 20 e 15 giri. Il risultato è `T = 4221.0` secondi, inclusi 40 secondi ai box.

Per contare le strategie e verificare che tutti i campi abbiano un valore, esegui

```prolog
generaStrategieDiverse(5, Lista), length(Lista, N), ground(Lista).
```

Su 5 giri ci sono 6 coppie di soste e 24 sequenze di gomme per coppia, quindi **144 strategie**. Ogni elemento ha la forma `[Sosta1, Sosta2, G1, G2, G3, TempoTotale]`.

Servono almeno 3 giri, due soste in ordine crescente prima del traguardo e almeno due mescole diverse. È possibile montare un set nuovo della stessa mescola in due stint consecutivi.

## Circuiti

[circuiti.pl](circuiti.pl) contiene i 24 circuiti del calendario originario 2026, inclusi Sakhir e Jeddah. Ogni fatto `circuito(Nome, Giri, CostoSosta)` indica i giri nominali e un costo simulato in secondi. Il file viene caricato automaticamente da `strategie.pl`.

```prolog
circuito(monza, Giri, Costo).
circuitiLunghi(70, Nomi).
classificaCircuito(monza, [Prima | _]).
```

Il filtro restituisce i circuiti con più di 70 giri. La classifica di Monza confronta una e due soste su 53 giri. Il simulatore aggiunge 24 secondi per ogni sosta a Monza e 23 a Suzuka. Su entrambi i circuiti la prima strategia prevede due soste, ai giri 16 e 32, con media, media e hard. Il tempo totale è di 4468 secondi a Monza e 4466 a Suzuka.

Per ottenere anche i distacchi, passa giri e costo a `classificaCompleta/3`.

```prolog
circuito(monza, Giri, Costo), classificaCompleta(Giri, Costo, [Prima | _]).
```

Per simulare un costo personalizzato, inserisci il costo in secondi prima del risultato. Deve essere un numero maggiore o uguale a zero.

```prolog
strategia(10, 4, soft, media, 24, T).
strategiaDueSoste(50, 15, 35, soft, media, hard, 24, T).
```

## Durata degli stint e simulazione casuale

I limiti per set sono simulati. Soft 20 giri, media 35 e hard 50. Il quarto campo di `gomma/4` permette di modificarli. La vecchia query `gomma/3` continua a funzionare.

```prolog
strategiaCasuale(monza, 1, Strategia).
strategiaCasuale(monza, 2, Strategia).
```

Per ogni query il simulatore estrae una sequenza di mescole tra quelle capaci di coprire la gara, poi una durata per ogni stint entro i limiti ancora possibili. L’ultimo stint copre i giri rimasti. Le singole strategie non sono tutte equiprobabili. Se nessuna combinazione è possibile, la query fallisce.

Per esempio, su 53 giri con soft e media, il primo stint deve durare da 18 a 20 giri. Fermandosi prima del giro 18 si supererebbe il limite di 35 giri delle medie.

La classifica esplora tutti gli intervalli validi in modo deterministico. A Monza restano 17.136 strategie a una o due soste.

## Modello

I parametri sono simulati. Ogni giro aggiunge un ritardo costante al tempo del giro precedente. Dopo il cambio gomme, il primo giro della nuova mescola riparte dal suo tempo base.

| Mescola | Primo giro | Incremento per giro |
| --- | ---: | ---: |
| soft | 78 s | 0,8 s |
| media | 80 s | 0,4 s |
| hard | 82 s | 0,2 s |

Le query per numero di giri senza costo esplicito mantengono il valore predefinito di 20 secondi. Per modificare i parametri, aggiorna i fatti `gomma/4` e `costoSosta/1` in [strategie.pl](strategie.pl).


## Test

Dalla cartella del progetto, esegui

```sh
swipl -s test.pl -g run_tests -t halt
```

I test controllano conteggio, ordinamento e tempi delle strategie su tutti i circuiti. Per verificare la somma ricorsiva dei giri usano la formula della progressione aritmetica.
