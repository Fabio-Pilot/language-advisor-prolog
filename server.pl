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
:- consult(api).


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

% Replies with the questions and their options (questions_json/1, api.pl).
questions_handler(_Request) :-
    questions_json(Json),
    reply_json(Json).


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
%
%  The server answers several requests at the same time (threads), but
%  answer/2 is shared by all of them. with_mutex/2 lets only one request
%  at a time run advise/2, so two users never mix their answers.
% ---------------------------------------------------------------------
recommend_handler(Request) :-
    http_read_json(Request, json(Answers)),
    (   valid_answers(Answers)
    ->  with_mutex(advisor, advise(Answers, Result))
    ;   error_json(Result)
    ),
    reply_json(Result).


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
