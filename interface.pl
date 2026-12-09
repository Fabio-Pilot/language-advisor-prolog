% =====================================================================
%  interface.pl
%  Console interface: the questions, reading the user's input and
%  validating it.
% =====================================================================

:- use_module(library(readutil)).   % provides read_line_to_codes/2


% ---------------------------------------------------------------------
%  question(Id, Text, Options)
%  The questions are FACTS too. To add a new question we only add a
%  fact here (and a matches/2 rule in rules.pl): the code that asks
%  them does not change.
%  The order of the facts is the order in which they are asked.
% ---------------------------------------------------------------------
question(goal,
         'What would you like to build?',
         [web, games, data, mobile, systems, desktop]).
question(experience,
         'Do you have programming experience?',
         [yes, no]).
question(preference,
         'Do you prefer something easy to learn or something more powerful?',
         [easy, powerful]).
question(jobs,
         'Is finding a job quickly important for you?',
         [yes, no]).
question(typing,
         'Do you prefer strict types (static), flexible types (dynamic) or do you not mind (any)?',
         [static, dynamic, any]).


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
