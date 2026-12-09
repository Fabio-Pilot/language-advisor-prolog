% =====================================================================
%  search_tree.pl
%  Builds the SEARCH TREE that Prolog explores to answer ?- recommend(X).
%
%  recommend(Language) :-
%      language(Language),                  <- generates a candidate
%      criteria(Criteria),
%      satisfies_all(Language, Criteria).   <- tests it, left to right
%
%  Prolog tries the candidates in the order of the language/1 facts
%  (depth-first search). For each one it checks the criteria from left
%  to right; at the first criterion that fails the branch fails and
%  Prolog backtracks to the next candidate (chronological backtracking).
%
%  Here we describe that same tree as data, so the interfaces can show
%  it. It reuses matches/2, so it is the real search, not a drawing.
% =====================================================================


% ---------------------------------------------------------------------
%  search_tree(Branches)
%  One branch per candidate, in the order Prolog tries them:
%      branch(Language, Steps, Result)
%  Steps:  the criteria checked, each one  step(Criterion, Outcome, Text)
%          with Outcome = pass or fail.
%  Result: success if every criterion passed, fail otherwise.
% ---------------------------------------------------------------------
search_tree(Branches) :-
    criteria(Criteria),
    findall(branch(Language, Steps, Result),
            ( language(Language),
              trace_criteria(Language, Criteria, Steps, Result) ),
            Branches).


% ---------------------------------------------------------------------
%  trace_criteria(Language, Criteria, Steps, Result)
%  The same recursion as satisfies_all/2, but it also records each step.
%    - No criteria left: the branch ends in success.
%    - The first criterion matches: record it and go on with the rest.
%    - The first criterion does not match: record it and stop; this is
%      where Prolog would backtrack.
%  The last two clauses exclude each other (matches/2 vs \+ matches/2),
%  so every candidate gives exactly one branch.
% ---------------------------------------------------------------------
trace_criteria(_, [], [], success).

trace_criteria(Language, [Criterion | Rest], [step(Criterion, pass, Text) | Steps], Result) :-
    matches(Language, Criterion),
    reason_text(Language, Criterion, Text),
    trace_criteria(Language, Rest, Steps, Result).

trace_criteria(Language, [Criterion | _], [step(Criterion, fail, Text)], fail) :-
    \+ matches(Language, Criterion),
    drawback_text(Language, Criterion, Text).
