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
    Testa = [_, _, _, TempoTesta],
    MiglioreCoda = [_, _, _, TempoCoda],
    ( TempoTesta =< TempoCoda ->
        Migliore = Testa
    ;
        Migliore = MiglioreCoda
    ).
