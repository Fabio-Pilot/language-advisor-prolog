% =====================================================================
%  main.pl
%  Entry point of the Programming Language Advisor (console version).
%
%  How to run it (in SWI-Prolog, from the project folder):
%      ?- [main].
%      ?- start.
% =====================================================================

:- consult(knowledge_base).
:- consult(rules).
:- consult(scoring).
:- consult(explanation).
:- consult(search_tree).
:- consult(questions).
:- consult(interface).


% ---------------------------------------------------------------------
%  start
%  Shows the title and runs consultations until the user wants to stop.
% ---------------------------------------------------------------------
start :-
    nl,
    write('=== PROGRAMMING LANGUAGE ADVISOR ==='), nl,
    consultation.


% ---------------------------------------------------------------------
%  consultation
%  One full consultation:
%    1. forget the answers of the previous consultation (retractall),
%    2. ask the questions,
%    3. show the compatibility ranking,
%    4. give the verdict (perfect matches, or the closest language),
%    5. offer to explain it ("why?"),
%    6. offer to explain other languages ("why not?"),
%    7. offer to show the search tree Prolog explored,
%    8. offer to start again.
% ---------------------------------------------------------------------
consultation :-
    retractall(answer(_, _)),
    ask_all,
    ranking(Ranking),
    show_ranking(Ranking),
    recommendations(Perfect),
    show_verdict(Perfect, Ranking),
    chosen(Perfect, Ranking, Chosen),
    offer_explanation(Chosen),
    offer_why_not,
    offer_search_tree,
    read_option('Do you want to start a new consultation?', [yes, no], Again),
    continue(Again).


% ---------------------------------------------------------------------
%  continue(Answer)
%  One clause per possible answer: Prolog picks the one that unifies.
% ---------------------------------------------------------------------
continue(yes) :-
    consultation.
continue(no) :-
    nl, write('Thank you for using the advisor. Goodbye!'), nl.


% ---------------------------------------------------------------------
%  show_ranking(Ranking)
%  Prints the 5 best languages with their compatibility percentage.
% ---------------------------------------------------------------------
show_ranking(Ranking) :-
    first_n(5, Ranking, Top),
    nl,
    write('>>> Compatibility ranking:'), nl,
    show_positions(Top, 1).

% show_positions(Pairs, Position): one line per pair, numbering them.
show_positions([], _).
show_positions([Percent-Language | Rest], Position) :-
    display_name(Language, Name),
    format('    ~w. ~w~t~20|~t~w%~5+~n', [Position, Name, Percent]),
    Next is Position + 1,
    show_positions(Rest, Next).


% ---------------------------------------------------------------------
%  show_verdict(Perfect, Ranking)
%  Perfect is the list of languages that match ALL the answers.
%  Three cases, depending on the shape of that list:
%    []        -> none is perfect: show the closest one (top of ranking),
%    [One]     -> exactly one perfect language,
%    [_, _|_]  -> several perfect languages.
% ---------------------------------------------------------------------
show_verdict([], [Percent-Best | _]) :-
    display_name(Best, Name),
    nl,
    write('>>> No language matches all your answers.'), nl,
    format('>>> The closest one is ~w (~w%).~n', [Name, Percent]).

show_verdict([Language], _) :-
    display_name(Language, Name),
    nl,
    format('>>> I recommend: ~w~n', [Name]).

show_verdict([First, Second | Rest], _) :-
    nl,
    write('>>> These languages match all your answers:'), nl,
    show_names([First, Second | Rest]).


% Prints one language name per line (recursion over the list).
show_names([]).
show_names([Language | Rest]) :-
    display_name(Language, Name),
    format('    - ~w~n', [Name]),
    show_names(Rest).


% ---------------------------------------------------------------------
%  chosen(Perfect, Ranking, Chosen)
%  The languages that the advisor recommends and will explain:
%  the perfect matches if there are any, otherwise the closest one.
% ---------------------------------------------------------------------
chosen([], [_-Best | _], [Best]).
chosen([First | Rest], _, [First | Rest]).


% ---------------------------------------------------------------------
%  offer_explanation(Languages)
%  Asks the user and, if they want, explains each recommended language.
% ---------------------------------------------------------------------
offer_explanation(Languages) :-
    read_option('Do you want to know why?', [yes, no], Wants),
    explain_if(Wants, Languages).

% One clause per answer, chosen by unification (like continue/1).
explain_if(no, _).
explain_if(yes, Languages) :-
    show_explanations(Languages).


% ---------------------------------------------------------------------
%  show_explanations(Languages)
%  For every language: the reasons in favour and, if it is not a
%  perfect match, the drawbacks (recursion over the list).
% ---------------------------------------------------------------------
show_explanations([]).
show_explanations([Language | Rest]) :-
    display_name(Language, Name),
    explanation(Language, Reasons),
    drawbacks(Language, Drawbacks),
    nl,
    format('Why ~w?~n', [Name]),
    show_reasons(Reasons),
    show_drawbacks(Drawbacks),
    show_explanations(Rest).

% Nothing to warn about when the list of drawbacks is empty.
show_drawbacks([]).
show_drawbacks([First | Rest]) :-
    write('  But keep in mind:'), nl,
    show_reasons([First | Rest]).

% Prints one reason per line, as a bullet list (recursion).
show_reasons([]).
show_reasons([Reason | Rest]) :-
    format('    - ~w~n', [Reason]),
    show_reasons(Rest).


% ---------------------------------------------------------------------
%  offer_why_not
%  Lets the user ask why any language was not recommended. It keeps
%  asking (recursion) until the user answers no.
% ---------------------------------------------------------------------
offer_why_not :-
    read_option('Do you want to know why another language was not recommended?',
                [yes, no], Wants),
    why_not_if(Wants).

why_not_if(no).
why_not_if(yes) :-
    findall(Language, language(Language), Languages),
    read_option('Which language?', Languages, Language),
    show_why_not(Language),
    offer_why_not.


% ---------------------------------------------------------------------
%  show_why_not(Language)
%  Shows the percentage of Language and the criteria it fails.
% ---------------------------------------------------------------------
show_why_not(Language) :-
    display_name(Language, Name),
    percentage(Language, Percent),
    drawbacks(Language, Drawbacks),
    nl,
    why_not_lines(Name, Percent, Drawbacks).

% An empty list of drawbacks means that the language matches everything.
why_not_lines(Name, _, []) :-
    format('~w matches all your answers (100%).~n', [Name]).
why_not_lines(Name, Percent, [First | Rest]) :-
    format('Why not ~w? (~w% compatible)~n', [Name, Percent]),
    show_reasons([First | Rest]).


% ---------------------------------------------------------------------
%  offer_search_tree
%  Asks the user and, if they want, prints the search tree.
% ---------------------------------------------------------------------
offer_search_tree :-
    read_option('Do you want to see how Prolog searched?', [yes, no], Wants),
    search_tree_if(Wants).

search_tree_if(no).
search_tree_if(yes) :-
    show_search_tree.


% ---------------------------------------------------------------------
%  show_search_tree
%  Prints the search tree of ?- recommend(X): one branch per candidate,
%  in the order Prolog tried them, with the criteria it checked.
%  It can also be called directly:  ?- show_search_tree.
% ---------------------------------------------------------------------
show_search_tree :-
    search_tree(Branches),
    nl,
    write('?- recommend(X).'), nl,
    show_branches(Branches).

% One line per branch (recursion over the list).
show_branches([]).
show_branches([branch(Language, Steps, Result) | Rest]) :-
    display_name(Language, Name),
    format('  |-- X = ~w~t~22|', [Name]),
    show_steps(Steps),
    show_branch_end(Result),
    show_branches(Rest).

% The criteria of a branch, e.g.  goal -> experience(fails)
show_steps([]).
show_steps([step(Criterion, Outcome, _) | Rest]) :-
    show_step(Criterion, Outcome),
    show_steps(Rest).

show_step(Criterion, pass) :-
    format('~w -> ', [Criterion]).
show_step(Criterion, fail) :-
    format('~w FAILS -> ', [Criterion]).

show_branch_end(success) :-
    write('SUCCESS'), nl.
show_branch_end(fail) :-
    write('backtrack'), nl.
