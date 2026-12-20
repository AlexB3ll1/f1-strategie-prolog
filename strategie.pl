:- ensure_loaded('circuiti.pl').

costoSosta(20).

gomma(soft, 78, 0.8).
gomma(media, 80, 0.4).
gomma(hard, 82, 0.2).

tempoGiro(Mescola, Giro, Tempo) :-
    gomma(Mescola, TempoG, Degrado),
    integer(Giro),
    Giro > 0,
    Tempo is TempoG + ( Giro - 1 ) * Degrado.

tempoStint(_, 0, 0).

tempoStint(Mescola, NumeroGiri, TempoTotale) :-
    tempoGiro(Mescola, NumeroGiri, Tempo),
    GiriPrecedenti is NumeroGiri - 1,
    tempoStint(Mescola, GiriPrecedenti, TempoPrecedente),
    TempoTotale is Tempo + TempoPrecedente.


strategia(GiriTotali, GiroSosta, Gomma1, Gomma2, TempoTotale) :-
    integer(GiriTotali),
    integer(GiroSosta),
    GiroSosta > 0,
    GiroSosta < GiriTotali,
    dif(Gomma1, Gomma2),

    GiriStint2 is GiriTotali - GiroSosta,

    tempoStint(Gomma1, GiroSosta, Tempo1),
    tempoStint(Gomma2, GiriStint2, Tempo2),

    costoSosta(Costo),

    TempoTotale is Tempo1 + Tempo2 + Costo.

tutteStrategie(GiriTotali, GiroSosta, Lista) :-
    findall(
        [G1, G2, T],
        strategia(GiriTotali, GiroSosta, G1, G2, T),
        Lista
        ).

generaStrategie(GiriTotali, Lista) :-
    UltimoGiro is GiriTotali - 1,
    findall(
        [GiroSosta, G1, G2, T],
        (
            between(1, UltimoGiro, GiroSosta),
            strategia(GiriTotali, GiroSosta, G1, G2, T)
        ),
        Lista).

strategiaOttimale(GiriTotali, Migliore) :-
    generaStrategie(GiriTotali, Lista),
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
    generaStrategie(GiriTotali, Lista),
    mergeSort(Lista, Classifica).

% Due soste e tre stint con almeno due mescole diverse.
strategiaDueSoste(GiriTotali, Sosta1, Sosta2, Gomma1, Gomma2, Gomma3, TempoTotale) :-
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

    costoSosta(TempoSosta),

    TempoTotale is TempoStint1 +
                   TempoStint2 +
                   TempoStint3 +
                   TempoSosta * 2.

generaStrategieDiverse(GiriTotali, Lista) :-
    integer(GiriTotali),
    GiriTotali >= 3,
    UltimoGiro is GiriTotali - 1,
    Penultimo is UltimoGiro - 1,

    findall(
        [Sosta1, Sosta2, G1, G2, G3, T],
        (
            between(1, Penultimo, Sosta1),
            MinSeconda is Sosta1 + 1,
            between(MinSeconda, UltimoGiro, Sosta2),
            strategiaDueSoste( GiriTotali, Sosta1, Sosta2, G1, G2, G3, T )
        ),
        Lista
    ).

% Il tempo è l'ultimo campo di ogni strategia prima del calcolo dei distacchi.
ultimoElemento([T], T).
ultimoElemento([_ | Coda], T) :-
    ultimoElemento(Coda, T).

classificaGenerale(GiriTotali, Classifica) :-
    generaStrategieDiverse(GiriTotali, Lista2Soste),
    generaStrategie(GiriTotali, Lista1Sosta),
    append(Lista2Soste, Lista1Sosta, Strategie),
    mergeSort(Strategie, Classifica).

calcoloDistacchi([], _, []).
calcoloDistacchi([Testa | Coda], TempoMigliore, [NuovaTesta | Resto]) :-
    ultimoElemento(Testa, TempoTesta),
    Distacco is TempoTesta - TempoMigliore,
    append(Testa, [Distacco], NuovaTesta),
    calcoloDistacchi(Coda, TempoMigliore, Resto).

classificaCompleta(GiriTotali, Risultato) :-
    classificaGenerale(GiriTotali, Classifica),
    Classifica = [Testa | _],
    ultimoElemento(Testa, Tempo),
    calcoloDistacchi(Classifica, Tempo, Risultato).

% La classifica usa per ora il costo globale di costoSosta/1.
classificaCircuito(Nome, Classifica) :-
    circuito(Nome, NumeroGiri, _),
    classificaGenerale(NumeroGiri, Classifica).

circuitiLunghi(Soglia, Lista) :-
    findall(Nome, (circuito(Nome, Giri, _), Giri > Soglia), Lista).
