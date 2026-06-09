% ============================================================
%  feedback.pl
%  AI Prompt Quality Analyzer
%  CM2520 - Deductive Reasoning and Logic Programming
%  Author: Fernando P S R
%
%  Feedback generator: collects all applicable improvement
%  tips into a list using findall/3 over feedback_rule/2.
% ============================================================

% --- generate_feedback(+Text, -FeedbackList) ---
% Collects all applicable improvement tips into a list.
generate_feedback(Text, Feedback) :-
    findall(Msg, feedback_rule(Text, Msg), Feedback).

% --- feedback_rule(+Text, -Message) ---
% Each clause fires when a specific quality issue is detected.

feedback_rule(Text, "Low word count - use at least 5 words for clarity.") :-
    \+ sufficient_length(Text, 5).

feedback_rule(Text, "Prompt is short - adding more detail improves responses.") :-
    sufficient_length(Text, 5),
    \+ sufficient_length(Text, 10).

feedback_rule(Text, "Spam keywords detected - remove promotional or low-effort phrases.") :-
    contains_spam(Text).

feedback_rule(Text, "Vague phrase detected - be more specific about what you need.") :-
    contains_vague_phrase(Text).

feedback_rule(Text, "No context keyword found - add words like 'explain', 'compare', or 'summarize'.") :-
    \+ has_context_keyword(Text).

feedback_rule(Text, "Tip: adding a persona directive (e.g. 'act as a teacher') improves output quality.") :-
    \+ has_persona_directive(Text).
