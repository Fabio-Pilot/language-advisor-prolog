% =====================================================================
%  questions.pl
%  The questions of the advisor, shared by both interfaces (console
%  and web). They are FACTS: to add a new question we only add a fact
%  here (and its rules in rules.pl); the code that asks them does not
%  change.
% =====================================================================


% ---------------------------------------------------------------------
%  question(Id, Text, Options)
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
%  option_label(Question, Option, Label)
%  A friendly text for each option, used by the web interface buttons.
%  For the goal question we reuse area_label/2 (explanation.pl).
% ---------------------------------------------------------------------
option_label(goal, Area, Label) :-
    area_label(Area, Label).

option_label(experience, yes, 'Yes, I already know how to program').
option_label(experience, no,  'No, I am a beginner').

option_label(preference, easy,     'Easy to learn').
option_label(preference, powerful, 'Powerful, even if it is harder').

option_label(jobs, yes, 'Yes, it is a priority').
option_label(jobs, no,  'No, not really').

option_label(typing, static,  'Static: strict, checked before running').
option_label(typing, dynamic, 'Dynamic: flexible, checked while running').
option_label(typing, any,     'I do not mind').
