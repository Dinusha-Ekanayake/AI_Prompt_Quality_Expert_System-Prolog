% ============================================================
%  rules.pl
%  AI Prompt Quality Analyzer
%  CM2520 - Deductive Reasoning and Logic Programming
%  Author: Fernando P S R
%
%  Rule-based detection predicates that evaluate a prompt.
%  All rules operate on a lowercased string of the prompt.
% ============================================================

% --- Rule 1: Spam keyword detection ---
% Succeeds if the prompt contains at least one spam keyword.
contains_spam(Text) :-
    spam_keyword(Keyword),
    sub_string(Text, _, _, _, Keyword), !.

% --- Rule 2: Vague phrase detection ---
% Succeeds if the prompt contains at least one vague phrase.
contains_vague_phrase(Text) :-
    vague_phrase(Phrase),
    sub_string(Text, _, _, _, Phrase), !.

% --- Rule 3: Minimum word length check ---
% Succeeds if the word count meets the minimum threshold.
sufficient_length(Text, MinWords) :-
    split_string(Text, " \t", " \t", Words),
    include(non_empty_string, Words, Filtered),
    length(Filtered, N),
    N >= MinWords.

non_empty_string(S) :- S \= "".

% --- Rule 4: Persona directive check ---
% Succeeds if the prompt includes a role-play / persona directive.
has_persona_directive(Text) :-
    persona_directive(Directive),
    sub_string(Text, _, _, _, Directive), !.

% --- Rule 5: Context keyword check ---
% Succeeds if the prompt contains at least one context-enriching keyword.
has_context_keyword(Text) :-
    context_keyword(KW),
    sub_string(Text, _, _, _, KW), !.
