% =====================================================================
%  tests.pl
%  Automatic tests (plunit) for the logic of the advisor.
%
%  How to run them (in SWI-Prolog, from the project folder):
%      ?- [tests].
%      ?- run_tests.
%
%  Each dot (.) printed is a test that passed. A failing test prints
%  its name and line number.
%
%  Some tests are marked "nondet": the predicate gives the right answer
%  but leaves a choice point open (another clause that Prolog could
%  still try on backtracking). That is expected, because we do not use
%  the cut (!) to prune those branches.
% =====================================================================

:- use_module(library(plunit)).
:- consult(main).


% ---------------------------------------------------------------------
%  set_profile(Goal, Experience, Preference, Jobs, Typing)
%  Helper: simulates the user's answers (what ask_all would store).
% ---------------------------------------------------------------------
set_profile(Goal, Experience, Preference, Jobs, Typing) :-
    retractall(answer(_, _)),
    assert(answer(goal, Goal)),
    assert(answer(experience, Experience)),
    assert(answer(preference, Preference)),
    assert(answer(jobs, Jobs)),
    assert(answer(typing, Typing)).

% exactly_one(Goal): Goal has exactly one solution.
exactly_one(Goal) :-
    findall(x, Goal, Solutions),
    length(Solutions, 1).


% =====================================================================
%  1. Consistency of the knowledge base.
%     Because of the closed world assumption, a missing fact does not
%     raise an error: a query just fails. These tests catch that.
% =====================================================================
:- begin_tests(knowledge_base).

test(every_language_has_one_display_name) :-
    forall(language(L), exactly_one(display_name(L, _))).

test(every_language_has_one_difficulty) :-
    forall(language(L), exactly_one(difficulty(L, _))).

test(every_language_has_one_typing) :-
    forall(language(L), exactly_one(typing(L, _))).

test(every_language_has_one_highlight) :-
    forall(language(L), exactly_one(known_for(L, _))).

test(every_language_has_an_area) :-
    forall(language(L), used_for(L, _)).

test(every_area_option_has_a_label) :-
    question(goal, _, Areas),
    forall(member(Area, Areas), area_label(Area, _)).

test(every_used_area_is_a_valid_option) :-
    question(goal, _, Areas),
    forall(used_for(_, Area), member(Area, Areas)).

test(every_option_has_a_label) :-
    forall(( question(Q, _, Options), member(O, Options) ),
           option_label(Q, O, _)).

test(every_criterion_has_a_question_and_a_weight) :-
    criteria(Criteria),
    forall(member(C, Criteria), ( question(C, _, _), weight(C, _) )).

:- end_tests(knowledge_base).


% =====================================================================
%  2. Rules (rules.pl)
% =====================================================================
:- begin_tests(rules).

test(language_used_in_chosen_area, [nondet]) :-
    set_profile(games, no, easy, no, any),
    matches(csharp, goal).

test(language_not_used_in_chosen_area, [fail]) :-
    set_profile(games, no, easy, no, any),
    matches(python, goal).

test(beginner_needs_beginner_friendly_language, [fail]) :-
    set_profile(games, no, easy, no, any),
    matches(cpp, experience).

test(experienced_user_accepts_any_language) :-
    set_profile(games, yes, easy, no, any),
    forall(language(L), matches(L, experience)).

test(typing_any_accepts_every_language) :-
    set_profile(web, yes, easy, no, any),
    forall(language(L), matches(L, typing)).

test(job_demand_required_when_jobs_matter, [fail]) :-
    set_profile(games, no, easy, yes, any),
    matches(lua, jobs).

% Example from the project proposal.
test(games_beginner_easy, L == [csharp]) :-
    set_profile(games, no, easy, yes, any),
    recommendations(L).

test(web_beginner_easy_dynamic, L == [python, javascript]) :-
    set_profile(web, no, easy, yes, dynamic),
    recommendations(L).

test(mobile_beginner_easy_static, L == [kotlin, swift, dart]) :-
    set_profile(mobile, no, easy, no, static),
    recommendations(L).

% A contradictory profile: no language is perfect.
test(systems_beginner_powerful_has_no_perfect_match, L == []) :-
    set_profile(systems, no, powerful, yes, any),
    recommendations(L).

:- end_tests(rules).


% =====================================================================
%  3. Scoring (scoring.pl)
% =====================================================================
:- begin_tests(scoring).

test(total_of_empty_list, S == 0) :-
    total([], S).

test(total_of_list, S == 8) :-
    total([4, 3, 1], S).

test(max_score, M == 12) :-
    max_score(M).

test(perfect_match_is_100_percent, P == 100) :-
    set_profile(games, no, easy, yes, any),
    percentage(csharp, P).

test(partial_match_percentage, P == 83) :-
    set_profile(games, no, easy, yes, any),
    percentage(lua, P).

test(sort_highest_first, [nondet, true(S == [100-csharp, 60-python, 50-cpp])]) :-
    sort_by_score([60-python, 100-csharp, 50-cpp], S).

test(sort_keeps_order_of_ties, [nondet, true(S == [80-go, 80-rust, 10-php])]) :-
    sort_by_score([80-go, 10-php, 80-rust], S).

test(first_n_shorter_list, [nondet, true(P == [a, b])]) :-
    first_n(5, [a, b], P).

test(first_n, [nondet, true(P == [a, b])]) :-
    first_n(2, [a, b, c], P).

test(ranking_contains_every_language, [nondet]) :-
    set_profile(web, no, easy, no, any),
    ranking(R),
    findall(L, language(L), Ls),
    length(R, N),
    length(Ls, N).

test(closest_language_when_nothing_is_perfect, [nondet, true(Best == go)]) :-
    set_profile(systems, no, powerful, yes, any),
    ranking([_-Best | _]).

:- end_tests(scoring).


% =====================================================================
%  4. Explanations (explanation.pl)
% =====================================================================
:- begin_tests(explanation).

test(perfect_match_has_no_drawbacks, D == []) :-
    set_profile(games, no, easy, yes, any),
    drawbacks(csharp, D).

test(drawback_of_rust_for_a_beginner, D == ['You are new to programming, and Rust is not beginner-friendly.']) :-
    set_profile(systems, no, powerful, no, any),
    drawbacks(rust, D).

% Every criterion must produce EITHER a reason OR a drawback, for every
% language and many different profiles. This checks that a text exists
% for every possible case (reasons also include the highlight, + 1).
test(every_criterion_is_explained) :-
    criteria(Criteria),
    length(Criteria, NumCriteria),
    forall(( member(G, [web, games, data, mobile, systems, desktop]),
             member(E, [yes, no]),
             member(P, [easy, powerful]),
             member(J, [yes, no]),
             member(T, [static, dynamic, any]) ),
           ( set_profile(G, E, P, J, T),
             forall(language(L),
                    ( explanation(L, Reasons),
                      drawbacks(L, Drawbacks),
                      length(Reasons, R),
                      length(Drawbacks, D),
                      R + D =:= NumCriteria + 1 )) )).

:- end_tests(explanation).


% =====================================================================
%  5. Search tree (search_tree.pl)
% =====================================================================
:- begin_tests(search_tree).

test(one_branch_per_language) :-
    set_profile(games, no, easy, yes, any),
    search_tree(Branches),
    findall(L, language(L), Languages),
    findall(L, member(branch(L, _, _), Branches), Tried),
    Tried == Languages.

test(branch_stops_at_first_failing_criterion, [nondet, true(Steps == [goal-pass, experience-fail])]) :-
    set_profile(games, no, easy, yes, any),
    search_tree(Branches),
    member(branch(cpp, S, fail), Branches),
    findall(C-O, member(step(C, O, _), S), Steps).

% For every possible profile, the successful branches of the tree are
% exactly the languages that recommend/1 finds.
test(success_branches_are_the_recommendations) :-
    forall(( member(G, [web, games, data, mobile, systems, desktop]),
             member(E, [yes, no]),
             member(P, [easy, powerful]),
             member(J, [yes, no]),
             member(T, [static, dynamic, any]) ),
           ( set_profile(G, E, P, J, T),
             search_tree(Branches),
             findall(L, member(branch(L, _, success), Branches), Successes),
             recommendations(Successes) )).

:- end_tests(search_tree).
