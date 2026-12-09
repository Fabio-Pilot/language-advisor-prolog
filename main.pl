% =====================================================================
%  main.pl
%  Entry point of the Programming Language Advisor.
%
%  How to run it (in SWI-Prolog, from the project folder):
%      ?- [main].
%      ?- start.
% =====================================================================

:- consult(knowledge_base).
:- consult(rules).
:- consult(interface).
:- consult(explanation).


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
%    3. show the recommendation,
%    4. offer to explain it,
%    5. offer to start again.
% ---------------------------------------------------------------------
consultation :-
    retractall(answer(_, _)),
    ask_all,
    recommendations(Languages),
    show_result(Languages),
    offer_explanation(Languages),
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
%  show_result(Languages)
%  Three cases, depending on the shape of the list:
%    []        -> no language matches every answer,
%    [One]     -> exactly one language,
%    [_, _|_]  -> two or more languages.
% ---------------------------------------------------------------------
show_result([]) :-
    nl,
    write('>>> I could not find a language that matches all your answers.'), nl.

show_result([Language]) :-
    display_name(Language, Name),
    nl,
    format('>>> I recommend: ~w~n', [Name]).

show_result([First, Second | Rest]) :-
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
%  offer_explanation(Languages)
%  If there is nothing to explain (empty list) it does nothing.
%  Otherwise it asks the user and explains each language if they want.
% ---------------------------------------------------------------------
offer_explanation([]).
offer_explanation([First | Rest]) :-
    read_option('Do you want to know why?', [yes, no], Wants),
    explain_if(Wants, [First | Rest]).

% One clause per answer, chosen by unification (like continue/1).
explain_if(no, _).
explain_if(yes, Languages) :-
    show_explanations(Languages).


% ---------------------------------------------------------------------
%  show_explanations(Languages)
%  Prints the reasons for every language in the list (recursion).
% ---------------------------------------------------------------------
show_explanations([]).
show_explanations([Language | Rest]) :-
    display_name(Language, Name),
    explanation(Language, Reasons),
    nl,
    format('Why ~w?~n', [Name]),
    show_reasons(Reasons),
    show_explanations(Rest).

% Prints one reason per line, as a bullet list (recursion).
show_reasons([]).
show_reasons([Reason | Rest]) :-
    format('    - ~w~n', [Reason]),
    show_reasons(Rest).
