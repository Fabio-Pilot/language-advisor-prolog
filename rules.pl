% =====================================================================
%  rules.pl
%  RULES that decide which languages to recommend.
%
%  A rule has the form   Head :- Body.
%  Read it as: "Head is true IF Body is true".
%  Inside the body, a comma (,) means AND.
%  Several clauses for the same head mean OR (Prolog tries them in order).
% =====================================================================


% ---------------------------------------------------------------------
%  answer(Question, Value)
%  The user's answers. They are NOT written in this file: they are added
%  at runtime with assert/1 and removed with retract/1 / retractall/1.
%  Declaring the predicate as dynamic tells Prolog that it will change
%  while the program runs (and that it exists even when it has no facts).
%
%  Questions and their possible values:
%    goal       -> web | games | data | mobile | systems | desktop
%    experience -> yes | no
%    preference -> easy | powerful
%    jobs       -> yes | no
%    typing     -> static | dynamic | any
% ---------------------------------------------------------------------
:- dynamic answer/2.


% ---------------------------------------------------------------------
%  criteria(List)
%  The criteria a language must satisfy, one per question.
% ---------------------------------------------------------------------
criteria([goal, experience, preference, jobs, typing]).


% ---------------------------------------------------------------------
%  matches(Language, Criterion)
%  True if Language satisfies Criterion according to the user's answers.
% ---------------------------------------------------------------------

% The language is used in the area the user wants to work in.
matches(Language, goal) :-
    answer(goal, Area),
    used_for(Language, Area).

% A user with experience can learn any language...
matches(_, experience) :- answer(experience, yes).

% ...but a user without experience needs a beginner-friendly one.
matches(Language, experience) :-  
    answer(experience, no),
    beginner_friendly(Language).

% The language has the difficulty level the user prefers.
matches(Language, preference) :- 
    answer(preference, Level),
    difficulty(Language, Level).

% If finding a job quickly is not important, every language matches...
matches(_, jobs) :-
    answer(jobs, no).

% ...otherwise the language must be in high demand.
matches(Language, jobs) :-
    answer(jobs, yes),
    high_demand(Language).

% If the user does not care about typing, every language matches...
matches(_, typing) :-
    answer(typing, any).

% ...otherwise the language must have the typing the user chose.
matches(Language, typing) :-
    answer(typing, Kind),
    typing(Language, Kind).


% ---------------------------------------------------------------------
%  satisfies_all(Language, Criteria)
%  True if Language matches EVERY criterion in the list.
%  Recursive definition over the list:
%    - Base case: an empty list is always satisfied.
%    - Recursive case: the first criterion must match, and the rest of
%      the list must be satisfied too.
% ---------------------------------------------------------------------
satisfies_all(_, []).
satisfies_all(Language, [Criterion | Rest]) :-
    matches(Language, Criterion),
    satisfies_all(Language, Rest).


% ---------------------------------------------------------------------
%  recommend(Language)
%  A language is recommended if it is a known language and it satisfies
%  all the criteria. On backtracking it returns every valid language.
% ---------------------------------------------------------------------
recommend(Language) :-
    language(Language),
    criteria(Criteria),
    satisfies_all(Language, Criteria).


% ---------------------------------------------------------------------
%  recommendations(Languages)
%  Collects ALL recommended languages in a list.
%  findall(Template, Goal, List) finds every solution of Goal and
%  stores the corresponding Template in List.
% ---------------------------------------------------------------------
recommendations(Languages) :-
    findall(Language, recommend(Language), Languages).
