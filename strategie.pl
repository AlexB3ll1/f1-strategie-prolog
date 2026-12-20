:- use_module(library(random), [random_between/3, random_member/2]).
:- use_module(library(pairs), [pairs_values/2]).
:- ensure_loaded('circuiti.pl').

% Le query senza costo esplicito usano il valore predefinito.
costoSosta(20).

costoValido(Costo) :-
    number(Costo),
    Costo >= 0.

% gomma(Mescola, TempoBase, Degrado, DurataMassimaSimulata).
gomma(soft, 78, 0.8, 20).
gomma(media, 80, 0.4, 35).
gomma(hard, 82, 0.2, 50).

gomma(G, Base, Degrado) :- gomma(G, Base, Degrado, _).

tempoGiro(Mescola, Giro, Tempo) :-
    gomma(Mescola, TempoG, Degrado, Max),
    integer(Giro),
    Giro > 0, Giro =< Max,
    Tempo is TempoG + ( Giro - 1 ) * Degrado.

tempoStint(_, 0, 0).

tempoStint(Mescola, NumeroGiri, TempoTotale) :-
    tempoGiro(Mescola, NumeroGiri, Tempo),
    GiriPrecedenti is NumeroGiri - 1,
    tempoStint(Mescola, GiriPrecedenti, TempoPrecedente),
    TempoTotale is Tempo + TempoPrecedente.


strategia(GiriTotali, GiroSosta, Gomma1, Gomma2, TempoTotale) :-
    costoSosta(CostoSosta),
    strategia(GiriTotali, GiroSosta, Gomma1, Gomma2, CostoSosta, TempoTotale).

strategia(GiriTotali, GiroSosta, Gomma1, Gomma2, CostoSosta, TempoTotale) :-
    costoValido(CostoSosta),
    integer(GiriTotali),
    integer(GiroSosta),
    GiroSosta > 0,
    GiroSosta < GiriTotali,
    dif(Gomma1, Gomma2),

    GiriStint2 is GiriTotali - GiroSosta,

    tempoStint(Gomma1, GiroSosta, Tempo1),
    tempoStint(Gomma2, GiriStint2, Tempo2),

    TempoTotale is Tempo1 + Tempo2 + CostoSosta.

tutteStrategie(GiriTotali, GiroSosta, Lista) :-
    costoSosta(CostoSosta),
    tutteStrategie(GiriTotali, GiroSosta, CostoSosta, Lista).

tutteStrategie(GiriTotali, GiroSosta, CostoSosta, Lista) :-
    costoValido(CostoSosta),
    findall(
        [G1, G2, T],
        strategia(GiriTotali, GiroSosta, G1, G2, CostoSosta, T),
        Lista
        ).

generaStrategie(GiriTotali, Lista) :-
    costoSosta(CostoSosta),
    generaStrategie(GiriTotali, CostoSosta, Lista).

generaStrategie(GiriTotali, CostoSosta, Lista) :-
    costoValido(CostoSosta),
    integer(GiriTotali),
    findall(A-[A,G1,G2,T],
            piano(1, tutti, GiriTotali, CostoSosta, [A,G1,G2,T]),
            Coppie),
    ordinaPerSoste(Coppie, Lista).

% A parità di tempo conserva la precedenza dei giri di sosta più bassi.
ordinaPerSoste(Coppie, Lista) :-
    keysort(Coppie, Ordinate),
    pairs_values(Ordinate, Lista).

strategiaOttimale(GiriTotali, Migliore) :-
    costoSosta(CostoSosta),
    strategiaOttimale(GiriTotali, CostoSosta, Migliore).

strategiaOttimale(GiriTotali, CostoSosta, Migliore) :-
    generaStrategie(GiriTotali, CostoSosta, Lista),
    trovaOttimale(Lista, Migliore).

trovaOttimale([], []).
trovaOttimale([Strategia], Strategia).

% A parità di tempo conserva la prima strategia generata.
trovaOttimale([Testa, Seconda | Resto], Migliore) :-
    trovaOttimale([Seconda | Resto], MiglioreCoda),
    ultimoElemento(Testa, TempoTesta),
    ultimoElemento(MiglioreCoda, TempoCoda),
    ( TempoTesta =< TempoCoda ->
        Migliore = Testa
    ;
        Migliore = MiglioreCoda
    ).

len([], 0).

len([ _ | Resto] , N) :-
    len(Resto, N1),
    N is N1 + 1.

dividiLista(Lista, 0 , [], Lista).

dividiLista([Head | Tail], Giro, [Head | Prima], Dopo) :-
    Giro > 0,
    NuovoGiro is Giro - 1,
    dividiLista(Tail, NuovoGiro, Prima, Dopo).

dividiMeta(Lista, Sinistra, Destra) :-
    len(Lista, X),
    Meta is X // 2,
    dividiLista(Lista, Meta, Sinistra, Destra).

merge([], L, L).

merge([H | T], [], [H | T]).

merge([H1 | T1], [H2 | T2], [H1 | Resto]) :-
    ultimoElemento(H1, Tempo1),
    ultimoElemento(H2, Tempo2),
    Tempo1 =< Tempo2,
    merge(T1, [H2 | T2], Resto).

merge([H1 | T1], [H2 | T2], [H2 | Resto]) :-
    ultimoElemento(H1, Tempo1),
    ultimoElemento(H2, Tempo2),
    Tempo1 > Tempo2,
    merge([H1 | T1], T2, Resto).


mergeSort([], []).

mergeSort([X], [X]).

mergeSort([A, B | Resto], Ordinata) :-
    dividiMeta([A, B | Resto], Sinistra, Destra),

    mergeSort(Sinistra, OrdinataS),
    mergeSort(Destra, OrdinataD),

    merge(OrdinataS, OrdinataD, Ordinata).


classificaStrategie(GiriTotali, Classifica) :-
    costoSosta(CostoSosta),
    classificaStrategie(GiriTotali, CostoSosta, Classifica).

classificaStrategie(GiriTotali, CostoSosta, Classifica) :-
    generaStrategie(GiriTotali, CostoSosta, Lista),
    mergeSort(Lista, Classifica).

% Due soste e tre stint con almeno due mescole diverse.
strategiaDueSoste(GiriTotali, Sosta1, Sosta2, Gomma1, Gomma2, Gomma3, TempoTotale) :-
    costoSosta(CostoSosta),
    strategiaDueSoste(GiriTotali, Sosta1, Sosta2, Gomma1, Gomma2, Gomma3, CostoSosta, TempoTotale).

strategiaDueSoste(GiriTotali, Sosta1, Sosta2, Gomma1, Gomma2, Gomma3, CostoSosta, TempoTotale) :-
    costoValido(CostoSosta),
    integer(GiriTotali),
    integer(Sosta1),
    integer(Sosta2),
    Sosta1 > 0,
    Sosta2 > Sosta1,
    Sosta2 < GiriTotali,
    dif([Gomma1, Gomma2, Gomma3],
        [Gomma1, Gomma1, Gomma1]),

    GiriStint2 is Sosta2 - Sosta1,
    GiriStint3 is GiriTotali - Sosta2,

    tempoStint(Gomma1, Sosta1, TempoStint1),
    tempoStint(Gomma2, GiriStint2, TempoStint2),
    tempoStint(Gomma3, GiriStint3, TempoStint3),

    TempoTotale is TempoStint1 +
                   TempoStint2 +
                   TempoStint3 +
                   CostoSosta * 2.

generaStrategieDiverse(GiriTotali, Lista) :-
    costoSosta(CostoSosta),
    generaStrategieDiverse(GiriTotali, CostoSosta, Lista).

generaStrategieDiverse(GiriTotali, CostoSosta, Lista) :-
    costoValido(CostoSosta),
    integer(GiriTotali),
    GiriTotali >= 3,
    findall((A-B)-[A,B,G1,G2,G3,T],
            piano(2, tutti, GiriTotali, CostoSosta, [A,B,G1,G2,G3,T]),
            Coppie),
    ordinaPerSoste(Coppie, Lista).

% Prima si scelgono le gomme che possono coprire la distanza.
mescole(1, N, [G1,G2], [M1,M2]) :-
    N >= 2,
    gomma(G1, _, _, M1), gomma(G2, _, _, M2),
    dif(G1, G2),
    N =< M1 + M2.
mescole(2, N, [G1,G2,G3], [M1,M2,M3]) :-
    N >= 3,
    gomma(G1, _, _, M1), gomma(G2, _, _, M2), gomma(G3, _, _, M3),
    dif([G1,G2,G3], [G1,G1,G1]),
    N =< M1 + M2 + M3.

scelta(tutti, K, N, G, M) :- mescole(K, N, G, M).
scelta(casuale, K, N, G, M) :-
    findall(Gomme-Limiti, mescole(K, N, Gomme, Limiti), Possibili),
    random_member(G-M, Possibili).

% Lascia almeno un giro per ogni stint successivo, senza eccederne la capacità.
durata(Modo, Rimasti, Max, LimitiDopo, Giri) :-
    sum_list(LimitiDopo, Capacita),
    length(LimitiDopo, StintDopo),
    Minimo is max(1, Rimasti - Capacita),
    Massimo is min(Max, Rimasti - StintDopo),
    Minimo =< Massimo,
    scegliGiri(Modo, Minimo, Massimo, Giri).

scegliGiri(tutti, Min, Max, Giri) :- between(Min, Max, Giri).
scegliGiri(casuale, Min, Max, Giri) :- random_between(Min, Max, Giri).

piano(1, Modo, N, Costo, [A,G1,G2,T]) :-
    scelta(Modo, 1, N, [G1,G2], [M1,M2]),
    durata(Modo, N, M1, [M2], A),
    strategia(N, A, G1, G2, Costo, T).
piano(2, Modo, N, Costo, [A,B,G1,G2,G3,T]) :-
    scelta(Modo, 2, N, [G1,G2,G3], [M1,M2,M3]),
    durata(Modo, N, M1, [M2,M3], A),
    Rimasti is N - A,
    durata(Modo, Rimasti, M2, [M3], Secondo),
    B is A + Secondo,
    strategiaDueSoste(N, A, B, G1, G2, G3, Costo, T).

strategiaCasuale(Nome, Soste, Strategia) :-
    circuito(Nome, N, Costo),
    piano(Soste, casuale, N, Costo, Strategia).

% Il tempo è l'ultimo campo di ogni strategia prima del calcolo dei distacchi.
ultimoElemento([T], T).
ultimoElemento([_ | Coda], T) :-
    ultimoElemento(Coda, T).

classificaGenerale(GiriTotali, Classifica) :-
    costoSosta(CostoSosta),
    classificaGenerale(GiriTotali, CostoSosta, Classifica).

classificaGenerale(GiriTotali, CostoSosta, Classifica) :-
    generaStrategieDiverse(GiriTotali, CostoSosta, Lista2Soste),
    generaStrategie(GiriTotali, CostoSosta, Lista1Sosta),
    append(Lista2Soste, Lista1Sosta, Strategie),
    mergeSort(Strategie, Classifica).

calcoloDistacchi([], _, []).
calcoloDistacchi([Testa | Coda], TempoMigliore, [NuovaTesta | Resto]) :-
    ultimoElemento(Testa, TempoTesta),
    Distacco is TempoTesta - TempoMigliore,
    append(Testa, [Distacco], NuovaTesta),
    calcoloDistacchi(Coda, TempoMigliore, Resto).

classificaCompleta(GiriTotali, Risultato) :-
    costoSosta(CostoSosta),
    classificaCompleta(GiriTotali, CostoSosta, Risultato).

classificaCompleta(GiriTotali, CostoSosta, Risultato) :-
    classificaGenerale(GiriTotali, CostoSosta, Classifica),
    Classifica = [Testa | _],
    ultimoElemento(Testa, Tempo),
    calcoloDistacchi(Classifica, Tempo, Risultato).

classificaCircuito(Nome, Classifica) :-
    circuito(Nome, NumeroGiri, CostoSosta),
    classificaGenerale(NumeroGiri, CostoSosta, Classifica).

circuitiLunghi(Soglia, Lista) :-
    findall(Nome, (circuito(Nome, Giri, _), Giri > Soglia), Lista).
