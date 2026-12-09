% =====================================================================
%  interface.pl
%  Console interface: reading the user's input and validating it.
% =====================================================================

:- use_module(library(readutil)).   % provides read_line_to_codes/2


% The questions themselves (question/3) are facts in questions.pl,
% shared with the web interface.


% ---------------------------------------------------------------------
%  ask_all
%  Asks every question, in order, and stores each answer.
%  findall/3 collects the ids of all questions into a list.
% ---------------------------------------------------------------------
ask_all :-
    findall(Id, question(Id, _, _), Ids),
    ask_list(Ids).

% Recursion over the list of questions: ask the first, then the rest.
ask_list([]).
ask_list([Id | Rest]) :-
    ask(Id),
    ask_list(Rest).


% ---------------------------------------------------------------------
%  ask(Id)
%  Asks one question and saves the answer in the dynamic knowledge
%  base with assert/1, e.g.  answer(goal, games).
% ---------------------------------------------------------------------
ask(Id) :-
    question(Id, Text, Options),
    read_option(Text, Options, Answer),
    assert(answer(Id, Answer)).


% ---------------------------------------------------------------------
%  read_option(Text, Options, Answer)
%  Shows Text with its Options, reads a line and checks that it is one
%  of the Options. If it is not, it explains the error and asks again
%  (recursively) until the user types a valid option.
% ---------------------------------------------------------------------
read_option(Text, Options, Answer) :-
    show_question(Text, Options),
    read_user_atom(Input),
    (   member(Input, Options)
    ->  Answer = Input
    ;   format('  "~w" is not a valid option. Please try again.~n', [Input]),
        read_option(Text, Options, Answer)
    ).


% ---------------------------------------------------------------------
%  show_question(Text, Options)
%  Prints:   Text (option1 / option2 / ...)
% ---------------------------------------------------------------------
show_question(Text, Options) :-
    nl,
    format('~w (', [Text]),
    show_options(Options),
    write(')'), nl.

% Prints the options separated by " / " (recursion over the list).
show_options([]).
show_options([Last]) :-
    write(Last).
show_options([First, Second | Rest]) :-
    format('~w / ', [First]),
    show_options([Second | Rest]).


% ---------------------------------------------------------------------
%  read_user_atom(Atom)
%  Reads a whole line typed by the user and turns it into a clean atom:
%  surrounding spaces removed and all letters in lowercase.
%  Example: "  Games " -> games
%  (read_line_to_codes/2 gives a list of character codes, so we first
%  convert it to an atom with atom_codes/2.)
% ---------------------------------------------------------------------
read_user_atom(Atom) :-
    prompt(_, '> '),
    read_line_to_codes(user_input, Codes),
    atom_codes(Raw, Codes),
    normalize_space(atom(Trimmed), Raw),
    downcase_atom(Trimmed, Atom).
