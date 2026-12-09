% =====================================================================
%  api.pl
%  The answers of the web interface, built as JSON terms.
%
%  A JSON object is the Prolog term  json([Key=Value, ...]), so the
%  answers are described with ordinary terms and unification.
%
%  This file has no input/output, so it is shared by:
%    - server.pl, which sends these terms over HTTP, and
%    - the published web page, which runs SWI-Prolog inside the browser
%      (WebAssembly) and calls these same predicates directly.
% =====================================================================


% ---------------------------------------------------------------------
%  questions_json(Json)
%  The list of questions, built from the question/3 and option_label/3
%  facts. The web page never has the questions written in its own code:
%  Prolog is the only source of knowledge.
% ---------------------------------------------------------------------
questions_json(json([questions=Questions])) :-
    findall(json([id=Id, text=Text, options=Options]),
            ( question(Id, Text, Values),
              options_json(Id, Values, Options) ),
            Questions).

% options_json(Question, Values, Options): one JSON object per option.
options_json(Question, Values, Options) :-
    findall(json([value=Value, label=Label]),
            ( member(Value, Values),
              option_label(Question, Value, Label) ),
            Options).


% ---------------------------------------------------------------------
%  valid_answers(Answers)
%  Answers is a list like [goal=games, experience=no, ...].
%  Every question has an answer, and that answer is one of its options
%  (the same check that read_option/3 does in the console).
% ---------------------------------------------------------------------
valid_answers(Answers) :-
    forall(question(Id, _, Options),
           ( member(Id = Value, Answers),
             member(Value, Options) )).


% ---------------------------------------------------------------------
%  advise(Answers, Result)
%  The same steps as one consultation in the console:
%    1. forget the previous answers (retractall),
%    2. store the new ones as facts (assert),
%    3. reason with the same rules: recommendations, ranking,
%       explanation, drawbacks and the search tree.
% ---------------------------------------------------------------------
advise(Answers, json([perfect=Perfect, ranking=Items, tree=Tree])) :-
    retractall(answer(_, _)),
    forall(member(Id = Value, Answers),
           assert(answer(Id, Value))),
    recommendations(Perfect),
    ranking(Ranking),
    findall(Item,
            ( member(Percent-Language, Ranking),
              language_json(Language, Percent, Item) ),
            Items),
    search_tree(Branches),
    findall(BranchJson,
            ( member(Branch, Branches),
              branch_json(Branch, BranchJson) ),
            Tree).


% ---------------------------------------------------------------------
%  language_json(Language, Percent, Json)
%  Everything the page needs to show one language of the ranking.
% ---------------------------------------------------------------------
language_json(Language, Percent,
              json([id=Language, name=Name, percent=Percent,
                    reasons=Reasons, drawbacks=Drawbacks])) :-
    display_name(Language, Name),
    explanation(Language, Reasons),
    drawbacks(Language, Drawbacks).


% ---------------------------------------------------------------------
%  branch_json(Branch, Json)
%  One branch of the search tree, e.g. for C++:
%    {"id": "cpp", "name": "C++", "result": "fail",
%     "steps": [{"criterion": "goal", "outcome": "pass", "text": ...},
%               {"criterion": "experience", "outcome": "fail", ...}]}
% ---------------------------------------------------------------------
branch_json(branch(Language, Steps, Result),
            json([id=Language, name=Name, result=Result, steps=StepsJson])) :-
    display_name(Language, Name),
    findall(json([criterion=Criterion, outcome=Outcome, text=Text]),
            member(step(Criterion, Outcome, Text), Steps),
            StepsJson).


% ---------------------------------------------------------------------
%  error_json(Json)
%  The answer when the answers sent are missing or invalid.
% ---------------------------------------------------------------------
error_json(json([error='Invalid or missing answers.'])).
