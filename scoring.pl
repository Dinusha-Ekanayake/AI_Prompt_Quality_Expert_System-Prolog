% ============================================================
%  scoring.pl
%  AI Prompt Quality Analyzer
%  CM2520 - Deductive Reasoning and Logic Programming
%  Author: Fernando P S R
%
%  Scoring engine: awards points for positive signals,
%  deducts for negatives, then classifies into quality tiers.
% ============================================================

% --- calculate_score(+Text, -Score) ---
% Awards points based on positive signals; deducts for negatives.
% Maximum possible score is 100.
calculate_score(Text, Score) :-
    ( sufficient_length(Text, 5)     -> P1 is 20 ; P1 is 0 ),
    ( sufficient_length(Text, 10)    -> P2 is 10 ; P2 is 0 ),
    ( has_context_keyword(Text)      -> P3 is 25 ; P3 is 0 ),
    ( has_persona_directive(Text)    -> P4 is 20 ; P4 is 0 ),
    ( \+ contains_vague_phrase(Text) -> P5 is 15 ; P5 is 0 ),
    ( \+ contains_spam(Text)         -> P6 is 10 ; P6 is 0 ),
    Raw is P1 + P2 + P3 + P4 + P5 + P6,
    Score is min(100, Raw).

% --- quality_tier(+Score, -Tier) ---
% Classifies a numeric score into a quality tier.
quality_tier(Score, excellent) :- Score >= 80, !.
quality_tier(Score, good)      :- Score >= 55, !.
quality_tier(Score, fair)      :- Score >= 30, !.
quality_tier(_,     poor).

% --- Tier display colours (CSS hex strings) ---
tier_color(excellent, '#155724').
tier_color(good,      '#1e4d1e').
tier_color(fair,      '#856404').
tier_color(poor,      '#721c24').

tier_bg(excellent, '#d4edda').
tier_bg(good,      '#c3e6cb').
tier_bg(fair,      '#fff3cd').
tier_bg(poor,      '#f8d7da').
