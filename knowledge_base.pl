% =====================================================================
%  knowledge_base.pl
%  Knowledge base: FACTS about programming languages.
%
%  A fact is something we declare to be true, with no conditions.
%  The rest of the program never "computes" this information: it only
%  asks questions about it, and Prolog finds the answers.
% =====================================================================


% ---------------------------------------------------------------------
%  language(Language)
%  The languages the advisor knows about.
% ---------------------------------------------------------------------
language(python).
language(javascript).
language(java).
language(csharp).
language(cpp).
language(kotlin).
language(swift).
language(go).
language(php).
language(rust).


% ---------------------------------------------------------------------
%  display_name(Language, Name)
%  How each language is shown to the user (atoms cannot contain '#'
%  or '+' without quotes, so we keep simple atoms inside the program).
% ---------------------------------------------------------------------
display_name(python,     'Python').
display_name(javascript, 'JavaScript').
display_name(java,       'Java').
display_name(csharp,     'C#').
display_name(cpp,        'C++').
display_name(kotlin,     'Kotlin').
display_name(swift,      'Swift').
display_name(go,         'Go').
display_name(php,        'PHP').
display_name(rust,       'Rust').


% ---------------------------------------------------------------------
%  used_for(Language, Area)
%  Areas where the language is commonly used.
%  Areas: web, games, data, mobile, systems.
%  A language can appear in several areas (one fact per area).
% ---------------------------------------------------------------------
used_for(python,     data).
used_for(python,     web).
used_for(javascript, web).
used_for(java,       mobile).
used_for(java,       web).
used_for(csharp,     games).
used_for(csharp,     web).
used_for(cpp,        games).
used_for(cpp,        systems).
used_for(kotlin,     mobile).
used_for(swift,      mobile).
used_for(go,         systems).
used_for(go,         web).
used_for(php,        web).
used_for(rust,       systems).


% ---------------------------------------------------------------------
%  difficulty(Language, Level)
%  Level: easy     -> quick to learn, simple syntax.
%         powerful -> steeper learning curve, more control/performance.
% ---------------------------------------------------------------------
difficulty(python,     easy).
difficulty(javascript, easy).
difficulty(java,       powerful).
difficulty(csharp,     easy).
difficulty(cpp,        powerful).
difficulty(kotlin,     easy).
difficulty(swift,      easy).
difficulty(go,         easy).
difficulty(php,        easy).
difficulty(rust,       powerful).


% ---------------------------------------------------------------------
%  beginner_friendly(Language)
%  Languages that are a good first choice for someone with no
%  programming experience. If a language is NOT listed here, Prolog
%  considers it false ("closed world assumption").
% ---------------------------------------------------------------------
beginner_friendly(python).
beginner_friendly(javascript).
beginner_friendly(csharp).
beginner_friendly(kotlin).
beginner_friendly(swift).
beginner_friendly(go).
beginner_friendly(php).


% ---------------------------------------------------------------------
%  typing(Language, Kind)
%  Kind: static  -> types are checked before running (like C#).
%        dynamic -> types are checked while running (more flexible).
% ---------------------------------------------------------------------
typing(python,     dynamic).
typing(javascript, dynamic).
typing(java,       static).
typing(csharp,     static).
typing(cpp,        static).
typing(kotlin,     static).
typing(swift,      static).
typing(go,         static).
typing(php,        dynamic).
typing(rust,       static).


% ---------------------------------------------------------------------
%  known_for(Language, Text)
%  One highlight per language, used later to explain the recommendation.
% ---------------------------------------------------------------------
known_for(python,     'It is the reference language for data science and AI.').
known_for(javascript, 'It is the only language that runs natively in web browsers.').
known_for(java,       'It powers Android apps and large enterprise systems.').
known_for(csharp,     'It is the language of Unity, one of the most popular game engines.').
known_for(cpp,        'It is used in game engines like Unreal and in high-performance software.').
known_for(kotlin,     'It is the official language recommended by Google for Android.').
known_for(swift,      'It is the official language for iPhone and Mac apps.').
known_for(go,         'It was created by Google for fast, simple servers and tools.').
known_for(php,        'It runs a large part of the web, including WordPress.').
known_for(rust,       'It gives C++-level performance with strong memory safety.').
