% =====================================================================
%  scoring.pl
%  Compatibility SCORE of each language and the RANKING of all of them.
%
%  rules.pl answers a yes/no question: "does the language match ALL the
%  answers?". Here we measure HOW MUCH it matches, so the advisor can
%  always suggest the closest languages, even when none is perfect.
% =====================================================================


% ---------------------------------------------------------------------
%  weight(Criterion, Weight)
%  How important each criterion is. What the user wants to build
%  matters most; the type system matters least.
% ---------------------------------------------------------------------
weight(goal,       4).
weight(experience, 3).
weight(preference, 2).
weight(jobs,       2).
weight(typing,     1).


% ---------------------------------------------------------------------
%  total(Numbers, Sum)
%  Sum of a list of numbers (recursion + arithmetic with is/2).
% ---------------------------------------------------------------------
total([], 0).
total([Number | Rest], Sum) :-
    total(Rest, RestSum),
    Sum is Number + RestSum.


% ---------------------------------------------------------------------
%  max_score(Max)
%  The score of a language that matches every criterion.
% ---------------------------------------------------------------------
max_score(Max) :-
    criteria(Criteria),
    findall(W, ( member(C, Criteria), weight(C, W) ), Weights),
    total(Weights, Max).


% ---------------------------------------------------------------------
%  score(Language, Score)
%  Sum of the weights of the criteria that Language matches.
%  It reuses matches/2 from rules.pl.
% ---------------------------------------------------------------------
score(Language, Score) :-
    criteria(Criteria),
    findall(W,
            ( member(C, Criteria),
              matches(Language, C),
              weight(C, W) ),
            Weights),
    total(Weights, Score).


% ---------------------------------------------------------------------
%  percentage(Language, Percent)
%  The score as a whole percentage (0..100). // is integer division.
% ---------------------------------------------------------------------
percentage(Language, Percent) :-
    score(Language, Score),
    max_score(Max),
    Percent is Score * 100 // Max.


% ---------------------------------------------------------------------
%  ranking(Ranking)
%  Every language with its percentage, from best to worst.
%  Each element is a pair  Percent-Language  (for example 100-csharp).
%  The '-' does not subtract anything here: it is just a way of
%  grouping two values in one term, like a tuple in C#.
% ---------------------------------------------------------------------
ranking(Ranking) :-
    findall(Percent-Language,
            ( language(Language),
              percentage(Language, Percent) ),
            Pairs),
    sort_by_score(Pairs, Ranking).


% ---------------------------------------------------------------------
%  sort_by_score(Pairs, Sorted)
%  Insertion sort, from the highest percentage to the lowest.
%  Sorting the empty list gives the empty list; otherwise we sort the
%  rest and insert the first pair in its place.
% ---------------------------------------------------------------------
sort_by_score([], []).
sort_by_score([Pair | Rest], Sorted) :-
    sort_by_score(Rest, SortedRest),
    insert_by_score(Pair, SortedRest, Sorted).


% ---------------------------------------------------------------------
%  insert_by_score(Pair, SortedList, Result)
%  Inserts Pair in a list that is already sorted (highest first).
%  The conditions P > Q and P =< Q exclude each other, so for every
%  case exactly one clause can succeed. When two scores are equal the
%  new pair goes first, which keeps the order of the knowledge base.
% ---------------------------------------------------------------------
insert_by_score(Pair, [], [Pair]).
insert_by_score(P-L, [Q-M | Rest], [P-L, Q-M | Rest]) :-
    P >= Q.
insert_by_score(P-L, [Q-M | Rest], [Q-M | Result]) :-
    P < Q,
    insert_by_score(P-L, Rest, Result).


% ---------------------------------------------------------------------
%  first_n(N, List, Prefix)
%  Prefix holds the first N elements of List (or all of them if the
%  list is shorter).
% ---------------------------------------------------------------------
first_n(0, _, []).
first_n(N, [], []) :-
    N > 0.
first_n(N, [X | Rest], [X | Prefix]) :-
    N > 0,
    N1 is N - 1,
    first_n(N1, Rest, Prefix).
