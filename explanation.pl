% =====================================================================
%  explanation.pl
%  The "why?" module: explains a recommendation.
%
%  Key idea: the explanation REUSES the same matches/2 rules that made
%  the decision. A reason is only shown if its rule actually succeeded,
%  so the system explains its real reasoning, not an invented one.
%
%  This file only builds the reasons as text (a list of atoms). It does
%  not print anything, so any interface (console or web) can use it.
% =====================================================================


% ---------------------------------------------------------------------
%  explanation(Language, Reasons)
%  Reasons is the list of sentences that justify recommending Language:
%  one per criterion that Language satisfies, plus its highlight.
%
%  findall/3 collects a sentence for every criterion C such that
%  C is one of the criteria AND Language matches C.
% ---------------------------------------------------------------------
explanation(Language, Reasons) :-
    criteria(Criteria),
    findall(Text,
            ( member(Criterion, Criteria),
              matches(Language, Criterion),
              reason_text(Language, Criterion, Text) ),
            CriteriaReasons),
    known_for(Language, Highlight),
    append(CriteriaReasons, [Highlight], Reasons).


% ---------------------------------------------------------------------
%  reason_text(Language, Criterion, Text)
%  The sentence that describes why Language satisfies Criterion.
%  It is only called after matches/2 succeeded, so here we only need
%  to choose the right words according to the user's answers.
%
%  format(atom(Text), Format, Args) works like format/2, but instead
%  of printing the result it stores it in the atom Text.
% ---------------------------------------------------------------------
reason_text(Language, goal, Text) :-
    answer(goal, Area),
    display_name(Language, Name),
    area_label(Area, Label),
    format(atom(Text), 'You want to build ~w, and ~w is used for that.', [Label, Name]).

reason_text(Language, experience, Text) :-
    answer(experience, yes),
    display_name(Language, Name),
    format(atom(Text), 'You already have experience, so the learning curve of ~w is not a problem.', [Name]).

reason_text(Language, experience, Text) :-
    answer(experience, no),
    display_name(Language, Name),
    format(atom(Text), 'You are new to programming, and ~w is beginner-friendly.', [Name]).

reason_text(Language, preference, Text) :-
    answer(preference, Level),
    display_name(Language, Name),
    level_label(Level, Label),
    format(atom(Text), 'You prefer ~w, and ~w is exactly that.', [Label, Name]).

reason_text(_, jobs, 'Finding a job quickly is not a priority for you, so job demand does not limit the choice.') :-
    answer(jobs, no).

reason_text(Language, jobs, Text) :-
    answer(jobs, yes),
    display_name(Language, Name),
    format(atom(Text), 'You want to find a job quickly, and ~w is in high demand.', [Name]).

reason_text(_, typing, 'You do not mind the type system, so it does not limit the choice.') :-
    answer(typing, any).

reason_text(Language, typing, Text) :-
    answer(typing, Kind),
    typing(Language, Kind),
    display_name(Language, Name),
    format(atom(Text), 'You prefer ~w typing, and ~w uses ~w typing.', [Kind, Name, Kind]).


% ---------------------------------------------------------------------
%  area_label(Area, Label) and level_label(Level, Label)
%  Human-friendly words for the answer values.
% ---------------------------------------------------------------------
area_label(web,     'web applications').
area_label(games,   'video games').
area_label(data,    'data science and AI').
area_label(mobile,  'mobile apps').
area_label(systems, 'systems software').
area_label(desktop, 'desktop applications').

level_label(easy,     'a language that is easy to learn').
level_label(powerful, 'a powerful language').


% =====================================================================
%  "Why not?": the criteria a language does NOT satisfy.
% =====================================================================

% ---------------------------------------------------------------------
%  drawbacks(Language, Drawbacks)
%  Drawbacks is the list of sentences for every criterion that
%  Language does NOT match. An empty list means a perfect match.
%
%  \+ Goal is NEGATION AS FAILURE: it succeeds when Goal cannot be
%  proved. Language and Criterion already have a value when \+ is
%  reached, which is the safe way to use it.
% ---------------------------------------------------------------------
drawbacks(Language, Drawbacks) :-
    criteria(Criteria),
    findall(Text,
            ( member(Criterion, Criteria),
              \+ matches(Language, Criterion),
              drawback_text(Language, Criterion, Text) ),
            Drawbacks).


% ---------------------------------------------------------------------
%  drawback_text(Language, Criterion, Text)
%  The sentence that describes why Language fails Criterion.
%  (With experience = yes or jobs = no every language matches, so those
%  cases never need a sentence.)
% ---------------------------------------------------------------------
drawback_text(Language, goal, Text) :-
    answer(goal, Area),
    display_name(Language, Name),
    area_label(Area, Label),
    format(atom(Text), 'You want to build ~w, but ~w is not commonly used for that.', [Label, Name]).

drawback_text(Language, experience, Text) :-
    answer(experience, no),
    display_name(Language, Name),
    format(atom(Text), 'You are new to programming, and ~w is not beginner-friendly.', [Name]).

drawback_text(Language, preference, Text) :-
    answer(preference, Wanted),
    difficulty(Language, Actual),
    display_name(Language, Name),
    level_label(Wanted, WantedLabel),
    level_label(Actual, ActualLabel),
    format(atom(Text), 'You prefer ~w, but ~w is ~w.', [WantedLabel, Name, ActualLabel]).

drawback_text(Language, jobs, Text) :-
    answer(jobs, yes),
    display_name(Language, Name),
    format(atom(Text), 'You want to find a job quickly, but ~w has fewer job offers.', [Name]).

drawback_text(Language, typing, Text) :-
    answer(typing, Wanted),
    typing(Language, Actual),
    display_name(Language, Name),
    format(atom(Text), 'You prefer ~w typing, but ~w uses ~w typing.', [Wanted, Name, Actual]).
