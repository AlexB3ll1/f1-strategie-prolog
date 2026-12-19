# Strategie di gara F1 in Prolog

**Stato del progetto** · Il simulatore a una sosta genera le strategie e seleziona automaticamente quella più veloce.

In una gara di 10 giri, quando conviene cambiare gomme? Il simulatore calcola il tempo di gara per ogni giro di sosta e ogni coppia di mescole diverse. Con tre mescole e nove giri di sosta possibili genera 54 strategie.

## Avvio

Dalla cartella del progetto, con SWI-Prolog installato, esegui

```sh
swipl strategie.pl
```

Per simulare quattro giri su soft e sei su media, inserisci questa query nel terminale Prolog.

```prolog
strategia(10, 4, soft, media, T).
```

Il primo stint dura 316,8 secondi e il secondo 486. Con i 20 secondi della sosta il totale è **822,8 secondi**.

## Trovare la strategia più veloce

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

## Modello

I parametri sono simulati. Ogni giro aggiunge un ritardo costante al tempo del giro precedente. Dopo il cambio gomme, il primo giro della nuova mescola riparte dal suo tempo base.

| Mescola | Primo giro | Incremento per giro |
| --- | ---: | ---: |
| soft | 78 s | 0,8 s |
| media | 80 s | 0,4 s |
| hard | 82 s | 0,2 s |

Il modello considera una sola sosta tra il primo e il penultimo giro. Per modificare i parametri, aggiorna i fatti `gomma/3` e `costoSosta/1` in [strategie.pl](strategie.pl).
