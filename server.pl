% =====================================================================
%  server.pl
%  Entry point of the WEB version of the advisor.
%
%  It loads the same logic as the console version and offers it as a
%  small JSON API, plus the files of the React page (web/dist).
%
%  How to run it (in SWI-Prolog, from the project folder):
%      ?- [server].
%  It starts automatically on http://localhost:8080
%  (to use another port: ?- server(Port).)
%
%  API:
%      GET  /api/questions   -> the questions and their options
%      POST /api/recommend   -> receives the answers, returns the ranking
%                               with the reasons and drawbacks of every
%                               language
% =====================================================================

:- use_module(library(http/thread_httpd)).   % the HTTP server
:- use_module(library(http/http_dispatch)).  % URL -> handler predicate
:- use_module(library(http/http_json)).      % read and write JSON

% The same logic as the console version (no interface.pl here).
:- consult(knowledge_base).
:- consult(rules).
:- consult(scoring).
:- consult(explanation).
:- consult(search_tree).
:- consult(questions).


% ---------------------------------------------------------------------
%  Routes: which predicate handles each URL.
% ---------------------------------------------------------------------
:- http_handler('/api/questions', questions_handler, []).
:- http_handler('/api/recommend', recommend_handler, []).
:- http_handler('/',              index_handler,     []).
:- http_handler('/assets/',       asset_handler,     [prefix]).


% ---------------------------------------------------------------------
%  server / server(Port)
%  Starts the HTTP server. Each request is handled in its own thread.
% ---------------------------------------------------------------------
server :-
    server(8080).

server(Port) :-
    http_server(http_dispatch, [port(Port)]),
    format('~nLanguage Advisor running on http://localhost:~w~n', [Port]).

:- initialization(server).


% =====================================================================
%  GET /api/questions
% =====================================================================

% ---------------------------------------------------------------------
%  questions_handler(Request)
%  Replies with the list of questions, built from the question/3 and
%  option_label/3 facts. The web page never has the questions written
%  in its own code: Prolog is the only source of knowledge.
% ---------------------------------------------------------------------
questions_handler(_Request) :-
    findall(json([id=Id, text=Text, options=Options]),
            ( question(Id, Text, Values),
              options_json(Id, Values, Options) ),
            Questions),
    reply_json(json([questions=Questions])).

% options_json(Question, Values, Options): one JSON object per option.
options_json(Question, Values, Options) :-
    findall(json([value=Value, label=Label]),
            ( member(Value, Values),
              option_label(Question, Value, Label) ),
            Options).


% =====================================================================
%  POST /api/recommend
% =====================================================================

% ---------------------------------------------------------------------
%  recommend_handler(Request)
%  Reads the answers sent by the page, for example
%      {"goal": "games", "experience": "no", ...}
%  which http_read_json/2 turns into the Prolog term
%      json([goal=games, experience=no, ...])
%  If every answer is valid it replies with the result; otherwise with
%  an error message.
% ---------------------------------------------------------------------
recommend_handler(Request) :-
    http_read_json(Request, json(Answers)),
    (   valid_answers(Answers)
    ->  with_mutex(advisor, advise(Answers, Result)),
        reply_json(Result)
    ;   reply_json(json([error='Invalid or missing answers.']))
    ).


% ---------------------------------------------------------------------
%  valid_answers(Answers)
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
%
%  The server answers several requests at the same time (threads), but
%  answer/2 is shared by all of them. with_mutex/2 (in the handler)
%  lets only one request at a time run advise/2, so two users never
%  mix their answers.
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


% =====================================================================
%  The files of the React page (built into web/dist with npm run build)
% =====================================================================

% The folder of this file, saved when it is loaded, so the server finds
% web/dist no matter which folder SWI-Prolog was started from.
:- dynamic project_dir/1.
:- prolog_load_context(directory, Dir),
   retractall(project_dir(_)),
   assert(project_dir(Dir)).

% dist_file(Relative, Path): full path of a file inside web/dist.
% http_reply_file/3 refuses absolute paths unless the option
% unsafe(true) is given; we use it because these paths are always built
% here, inside web/dist, and '..' is rejected below.
dist_file(Relative, Path) :-
    project_dir(Dir),
    atomic_list_concat([Dir, '/web/dist/', Relative], Path).

% GET /  -> the page itself.
index_handler(Request) :-
    dist_file('index.html', Path),
    (   exists_file(Path)
    ->  http_reply_file(Path, [unsafe(true)], Request)
    ;   format('Content-type: text/plain~n~n'),
        write('The web page has not been built yet. Run "npm run build" in the web folder.'), nl
    ).

% GET /assets/...  -> JavaScript and CSS of the page.
% Paths with '..' are rejected so nobody can read files outside web/dist.
asset_handler(Request) :-
    memberchk(path_info(File), Request),
    memberchk(path(UrlPath), Request),
    atom_concat('assets/', File, Relative),
    dist_file(Relative, Path),
    (   \+ sub_atom(File, _, _, _, '..'),
        exists_file(Path)
    ->  http_reply_file(Path, [unsafe(true)], Request)
    ;   throw(http_reply(not_found(UrlPath)))
    ).
