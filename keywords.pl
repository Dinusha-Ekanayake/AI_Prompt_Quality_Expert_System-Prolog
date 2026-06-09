% ============================================================
%  keywords.pl
%  AI Prompt Quality Analyzer
%  CM2520 - Deductive Reasoning and Logic Programming
%
%  Knowledge base: spam keywords, vague phrases,
%  persona directives, and context-enriching keywords.
% ============================================================

% --- Spam / low-effort trigger words ---
spam_keyword("click here").
spam_keyword("follow me").
spam_keyword("subscribe").
spam_keyword("buy now").
spam_keyword("free money").
spam_keyword("make money").
spam_keyword("check out my").

% --- Vague, low-quality phrases ---
vague_phrase("tell me something").
vague_phrase("explain everything").
vague_phrase("write something").
vague_phrase("just do it").
vague_phrase("whatever").
vague_phrase("idk").
vague_phrase("help me").
vague_phrase("i need help").

% --- Persona / role-play directives that add quality context ---
persona_directive("act as").
persona_directive("you are a").
persona_directive("pretend you are").
persona_directive("play the role of").
persona_directive("behave like").
persona_directive("respond as").

% --- Context-enriching keywords that improve prompt quality ---
context_keyword("explain").
context_keyword("summarize").
context_keyword("compare").
context_keyword("analyse").
context_keyword("analyze").
context_keyword("describe").
context_keyword("list").
context_keyword("define").
context_keyword("generate").
context_keyword("create").
context_keyword("write").
context_keyword("step by step").
context_keyword("in detail").
context_keyword("with examples").
context_keyword("for a beginner").
context_keyword("in simple terms").

% --- Example high-quality prompt structures ---
good_example("act as a python tutor and explain list comprehension with examples").
good_example("compare supervised and unsupervised learning in simple terms").
good_example("summarize the key differences between tcp and udp step by step").
