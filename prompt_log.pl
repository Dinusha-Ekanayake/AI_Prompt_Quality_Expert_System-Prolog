% ============================================================
%  prompt_log.pl
%  AI Prompt Quality Analyzer
%  CM2520 - Deductive Reasoning and Logic Programming
%
%  Dynamic knowledge base: stores the history of all
%  analyzed prompts at runtime using assertz/1.
%  Format: prompt_log(ID, Text, Tier)
% ============================================================

:- dynamic prompt_log/3.
