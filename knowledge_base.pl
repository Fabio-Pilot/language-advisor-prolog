% =====================================================================
%  knowledge_base.pl
%  Knowledge base: FACTS about programming languages.
% =====================================================================


% ---------------------------------------------------------------------
%  language(Language)
%  The languages the advisor knows about.
% ---------------------------------------------------------------------
language(python).
language(javascript).
language(typescript).
language(java).
language(csharp).
language(cpp).
language(kotlin).
language(swift).
language(dart).
language(go).
language(rust).
language(php).
language(ruby).
language(r).
language(lua).


% ---------------------------------------------------------------------
%  display_name(Language, Name)
%  How each language is shown to the user (atoms cannot contain '#'
%  or '+' without quotes, so we keep simple atoms inside the program).
% ---------------------------------------------------------------------
display_name(python,     'Python').
display_name(javascript, 'JavaScript').
display_name(typescript, 'TypeScript').
display_name(java,       'Java').
display_name(csharp,     'C#').
display_name(cpp,        'C++').
display_name(kotlin,     'Kotlin').
display_name(swift,      'Swift').
display_name(dart,       'Dart').
display_name(go,         'Go').
display_name(rust,       'Rust').
display_name(php,        'PHP').
display_name(ruby,       'Ruby').
display_name(r,          'R').
display_name(lua,        'Lua').


% ---------------------------------------------------------------------
%  used_for(Language, Area)
%  Areas where the language is commonly used.
%  Areas: web, games, data, mobile, systems, desktop.
%  A language can appear in several areas (one fact per area).
% ---------------------------------------------------------------------
used_for(python,     data).
used_for(python,     web).
used_for(javascript, web).
used_for(javascript, mobile).
used_for(typescript, web).
used_for(java,       mobile).
used_for(java,       web).
used_for(java,       desktop).
used_for(csharp,     games).
used_for(csharp,     web).
used_for(csharp,     desktop).
used_for(cpp,        games).
used_for(cpp,        systems).
used_for(cpp,        desktop).
used_for(kotlin,     mobile).
used_for(swift,      mobile).
used_for(swift,      desktop).
used_for(dart,       mobile).
used_for(go,         systems).
used_for(go,         web).
used_for(rust,       systems).
used_for(php,        web).
used_for(ruby,       web).
used_for(r,          data).
used_for(lua,        games).


% ---------------------------------------------------------------------
%  difficulty(Language, Level)
%  Level: easy     -> quick to learn, simple syntax.
%         powerful -> steeper learning curve, more control/performance.
% ---------------------------------------------------------------------
difficulty(python,     easy).
difficulty(javascript, easy).
difficulty(typescript, easy).
difficulty(java,       powerful).
difficulty(csharp,     easy).
difficulty(cpp,        powerful).
difficulty(kotlin,     easy).
difficulty(swift,      easy).
difficulty(dart,       easy).
difficulty(go,         easy).
difficulty(rust,       powerful).
difficulty(php,        easy).
difficulty(ruby,       easy).
difficulty(r,          easy).
difficulty(lua,        easy).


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
beginner_friendly(dart).
beginner_friendly(go).
beginner_friendly(php).
beginner_friendly(ruby).
beginner_friendly(r).
beginner_friendly(lua).


% ---------------------------------------------------------------------
%  typing(Language, Kind)
%  Kind: static  -> types are checked before running (like C#).
%        dynamic -> types are checked while running (more flexible).
% ---------------------------------------------------------------------
typing(python,     dynamic).
typing(javascript, dynamic).
typing(typescript, static).
typing(java,       static).
typing(csharp,     static).
typing(cpp,        static).
typing(kotlin,     static).
typing(swift,      static).
typing(dart,       static).
typing(go,         static).
typing(rust,       static).
typing(php,        dynamic).
typing(ruby,       dynamic).
typing(r,          dynamic).
typing(lua,        dynamic).


% ---------------------------------------------------------------------
%  high_demand(Language)
%  Languages with many job offers in the industry. Like
%  beginner_friendly/1, a language that is not listed is considered
%  NOT to be in high demand (closed world assumption).
% ---------------------------------------------------------------------
high_demand(python).
high_demand(javascript).
high_demand(typescript).
high_demand(java).
high_demand(csharp).
high_demand(cpp).
high_demand(go).


% ---------------------------------------------------------------------
%  known_for(Language, Text)
%  One highlight per language, used to explain the recommendation.
% ---------------------------------------------------------------------
known_for(python,     'It is the reference language for data science and AI.').
known_for(javascript, 'It is the only language that runs natively in web browsers.').
known_for(typescript, 'It is JavaScript with static types, the standard for large web projects.').
known_for(java,       'It powers Android apps and large enterprise systems.').
known_for(csharp,     'It is the language of Unity, one of the most popular game engines.').
known_for(cpp,        'It is used in game engines like Unreal and in high-performance software.').
known_for(kotlin,     'It is the official language recommended by Google for Android.').
known_for(swift,      'It is the official language for iPhone and Mac apps.').
known_for(dart,       'It is the language of Flutter: one code base for Android and iPhone.').
known_for(go,         'It was created by Google for fast, simple servers and tools.').
known_for(rust,       'It gives C++-level performance with strong memory safety.').
known_for(php,        'It runs a large part of the web, including WordPress.').
known_for(ruby,       'It was designed to make programmers happy; Ruby on Rails is famous for web apps.').
known_for(r,          'It was made by statisticians for data analysis and charts.').
known_for(lua,        'It is the scripting language of Roblox and many game engines.').
