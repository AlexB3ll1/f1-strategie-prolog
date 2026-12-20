:- ensure_loaded('strategie.pl').
:- begin_tests(soste).

test(una_sosta) :-
    once(strategia(10, 4, soft, media, 24, T)),
    assertion(abs(T - 826.8) < 1e-8).

test(due_soste) :-
    once(strategiaDueSoste(50, 15, 35, soft, media, hard, 24, T)),
    assertion(T =:= 4229).

test(costo_negativo, [fail]) :- generaStrategie(5, -1, _).
test(costo_libero, [fail]) :- generaStrategieDiverse(5, _, _).
test(costo_zero) :- once(strategia(2, 1, soft, media, 0, 158.0)).
test(circuito_sconosciuto, [fail]) :- classificaCircuito(ignoto, _).

test(compatibilita) :-
    once((strategia(10, 4, soft, media, T), abs(T - 822.8) < 1e-8,
          strategiaDueSoste(50, 15, 35, soft, media, hard, D), D =:= 4221,
          tutteStrategie(10, 4, A), tutteStrategie(10, 4, 20, A),
          classificaStrategie(10, [P|_]), strategiaOttimale(10, P),
          classificaCompleta(10, L), classificaCompleta(10, 20, L),
          length(L, 918))).

test(distacchi) :-
    once(classificaCompleta(5, 24, L)),
    L = [[_,_,_,Best,Zero]|_], assertion(Zero =:= 0),
    forall(member(R,L), (reverse(R,[D,T|_]), assertion(D =:= T-Best))).

% Controllo indipendente con la somma di una progressione aritmetica.
stint(G, N, T) :-
    gomma(G, Base, Degrado, Max),
    N >= 1, N =< Max,
    T is N * Base + Degrado * N * (N-1) / 2.

verifica([A,G1,G2,T], N, C) :-
    stint(G1,A,X), stint(G2,N-A,Y),
    abs(T - (X+Y+C)) < 1e-7.
verifica([A,B,G1,G2,G3,T], N, C) :-
    stint(G1,A,X), stint(G2,B-A,Y), stint(G3,N-B,Z),
    abs(T - (X+Y+Z+2*C)) < 1e-7.

test(limiti, [forall(gomma(G,_,_,Max))]) :-
    once(tempoStint(G,Max,_)),
    Extra is Max+1,
    assertion(\+ tempoStint(G,Extra,_)).

test(impossibile) :-
    generaStrategie(86, []),
    generaStrategieDiverse(136, []),
    assertion(\+ piano(1,casuale,86,20,_)).

test(unico_intervallo) :-
    once(piano(1,casuale,85,20,[A,_,_,_])),
    assertion(memberchk(A,[35,50])).

% Oracolo indipendente: prova anche i giri che il generatore evita.
copertura(N, [A,X,Y]) :-
    gomma(X,_,_,M), gomma(Y,_,_,P), X \= Y,
    between(1,M,A), N-A >= 1, N-A =< P.
copertura(N, [A,B,X,Y,Z]) :-
    gomma(X,_,_,M), gomma(Y,_,_,P), gomma(Z,_,_,Q),
    [X,Y,Z] \= [X,X,X],
    between(1,M,A), between(1,P,D), B is A+D, N-B >= 1, N-B =< Q.

test(circuiti, [forall(circuito(Nome,N,C))]) :-
    once(classificaCircuito(Nome,L)),
    findall(P, copertura(N,P), Attese),
    findall(P, (member(Riga,L), append(P,[_],Riga)), Ottenute),
    msort(Attese, Riferimento), msort(Ottenute, Riferimento),
    forall((between(1,2,S),between(1,5,_)),
           (once(strategiaCasuale(Nome,S,Campione)), memberchk(Campione,L))),
    maplist(last,L,Tempi), msort(Tempi,Ordinati), assertion(Tempi == Ordinati),
    forall(member(R,L), verifica(R,N,C)).

:- end_tests(soste).
