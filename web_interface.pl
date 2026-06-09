% ============================================================
%  web_interface.pl
%  AI Prompt Quality Analyzer - Web Interface
%  CM2520 - Deductive Reasoning and Logic Programming
%  Author: Fernando P S R
%
%  Main entry point. Starts a SWI-Prolog HTTP server on
%  port 8080 and serves all pages of the web application.
%
%  Run with:  swipl -s web_interface.pl
%  Then open: http://localhost:8080/
% ============================================================

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_parameters)).
:- use_module(library(http/html_write)).
:- use_module(library(http/http_redirect)).

% --- Load knowledge base files ---
:- [keywords].
:- [rules].
:- [scoring].
:- [feedback].
:- [prompt_log].

:- discontiguous diagnosis_page/1.

% ============================================================
%  HTTP ROUTE HANDLERS
% ============================================================

:- http_handler(root(.),        home_page,     []).
:- http_handler(root(analyze),  analyze_page,  []).
:- http_handler(root(history),  history_page,  []).
:- http_handler(root(clear),    clear_page,    []).

start_server(Port) :-
    http_server(http_dispatch, [port(Port)]).


% ============================================================
%  CORE ANALYSIS PREDICATE
% ============================================================

% analyze_prompt(+Text, -Result)
% Result = result(Score, Tier, Feedback)
analyze_prompt(Text, result(Score, Tier, Feedback)) :-
    string_lower(Text, Lower),
    calculate_score(Lower, Score),
    quality_tier(Score, Tier),
    generate_feedback(Lower, Feedback).


% ============================================================
%  DYNAMIC LOGGING HELPERS
% ============================================================

next_id(ID) :-
    aggregate_all(count, prompt_log(_, _, _), N),
    ID is N + 1.

save_prompt(ID, Text, Tier) :-
    assertz(prompt_log(ID, Text, Tier)).

clear_history :-
    retractall(prompt_log(_, _, _)).


% ============================================================
%  PAGE: HOME
% ============================================================

home_page(_Request) :-
    reply_html_page(title('AI Prompt Quality Analyzer'), [
        \page_style,
        \navbar(home),
        div([class('hero')], [
            h1('AI Prompt Quality Analyzer'),
            p([class('subtitle')], 'CM2520 \u00b7 Deductive Reasoning and Logic Programming'),
            div([class('hero-body')], [
                p('This tool evaluates the quality of prompts written for AI systems using a rule-based expert system built in Prolog.'),
                p('It checks for spam keywords, vague phrases, context enrichment, and persona directives.'),
                p('Each prompt receives a score out of 100 and is classified into one of four quality tiers: Excellent, Good, Fair, or Poor.'),
                p('Detailed feedback is generated to help you write better, more effective AI prompts.')
            ]),
            a([href('/analyze'), class('btn-primary')], 'Analyze a Prompt')
        ]),
        div([class('examples-section')], [
            h2('Example high-quality prompts'),
            \example_list
        ])
    ]).

example_list -->
    { findall(E, good_example(E), Examples) },
    html(ul([class('example-list')], \render_examples(Examples))).

render_examples([]) --> [].
render_examples([Ex|Rest]) -->
    html(li([class('example-item')], [
        span([class('quote-icon')], '\u201c'),
        Ex,
        span([class('quote-icon')], '\u201d')
    ])),
    render_examples(Rest).


% ============================================================
%  PAGE: ANALYZE (GET = form, POST = result)
% ============================================================

analyze_page(Request) :-
    member(method(post), Request), !,
    http_parameters(Request, [
        prompt(PromptText, [default("")])
    ]),
    ( PromptText = "" ->
        reply_html_page(title('Analyze Prompt'), [
            \page_style,
            \navbar(analyze),
            \alert_script('Please enter a prompt before submitting!'),
            \analyze_form
        ])
    ;
        analyze_prompt(PromptText, result(Score, Tier, Feedback)),
        next_id(ID),
        save_prompt(ID, PromptText, Tier),
        tier_color(Tier, TColor),
        tier_bg(Tier, TBg),
        reply_html_page(title('Analysis Result'), [
            \page_style,
            \navbar(analyze),
            \result_view(PromptText, Score, Tier, TColor, TBg, Feedback)
        ])
    ).

analyze_page(_Request) :-
    reply_html_page(title('Analyze Prompt'), [
        \page_style,
        \navbar(analyze),
        \analyze_form
    ]).

analyze_form -->
    html([
        div([class('form-container')], [
            h2('Analyze Your Prompt'),
            form([action('/analyze'), method('POST'), class('analyze-form')], [
                div([class('form-group')], [
                    label([for('prompt')], 'Enter your AI prompt:'),
                    textarea([name(prompt), id(prompt), rows('6'),
                              placeholder('e.g. Act as a Python tutor and explain list comprehension with examples step by step...')], '')
                ]),
                div([class('form-actions')], [
                    input([type(submit), value('Analyze Prompt'), class('btn-primary')]),
                    button([type('button'), class('btn-secondary'),
                            onclick('document.getElementById("prompt").value=""')],
                           'Clear')
                ])
            ]),
            div([class('tip-box')], [
                h3('Tips for a high-quality prompt:'),
                ul([
                    li('Use at least 10 words for sufficient context.'),
                    li('Include a context keyword: explain, compare, summarize, analyze...'),
                    li('Add a persona directive: "Act as a [role]..."'),
                    li('Avoid vague phrases like "help me" or "idk".'),
                    li('Do not include spam keywords like "subscribe" or "free money".')
                ])
            ])
        ])
    ]).


% ============================================================
%  PAGE: RESULT VIEW
% ============================================================

result_view(PromptText, Score, Tier, TColor, TBg, Feedback) -->
    html(
        div([class('result-container')], [
            h2('Analysis Result'),
            div([class('result-card')], [

                div([class('prompt-display')], [
                    span([class('label')], 'Prompt:'),
                    p([class('prompt-text')], PromptText)
                ]),

                div([class('score-row')], [
                    div([class('score-box'),
                         style(['background:', TBg, '; border-color:', TColor])], [
                        span([class('score-num'), style(['color:', TColor])], Score),
                        span([class('score-label')], '/ 100')
                    ]),
                    div([class('tier-box'),
                         style(['background:', TBg, '; border-color:', TColor,
                                '; color:', TColor])], [
                        span([class('tier-label')], 'Tier: '),
                        span([class('tier-val')], Tier)
                    ])
                ]),

                div([class('score-bar-wrap')], [
                    div([class('score-bar-bg')], [
                        div([class('score-bar-fill'),
                             style(['width:', Score, '%; background:', TColor])], [])
                    ]),
                    div([class('tier-labels')], [
                        span('0 \u00b7 poor'),
                        span('30 \u00b7 fair'),
                        span('55 \u00b7 good'),
                        span('80 \u00b7 excellent')
                    ])
                ]),

                \render_feedback(Feedback),

                div([class('form-actions'), style('margin-top:1.5rem;')], [
                    a([href('/analyze'), class('btn-primary')], 'Analyze Another'),
                    a([href('/history'), class('btn-secondary')], 'View History')
                ])
            ])
        ])
    ).

render_feedback([]) -->
    html(div([class('feedback-ok')], [
        span([class('ok-icon')], '\u2713'),
        ' No issues found \u2014 this is a well-structured prompt!'
    ])).
render_feedback(Feedback) -->
    html(div([class('feedback-section')], [
        h3('Suggestions to improve:'),
        ul([class('feedback-list')], \feedback_items(Feedback))
    ])).

feedback_items([]) --> [].
feedback_items([Msg|Rest]) -->
    html(li([class('feedback-item')], [
        span([class('arrow')], '\u2192 '),
        Msg
    ])),
    feedback_items(Rest).


% ============================================================
%  PAGE: HISTORY
% ============================================================

history_page(_Request) :-
    findall(row(ID, Text, Tier), prompt_log(ID, Text, Tier), Rows),
    reply_html_page(title('Prompt History'), [
        \page_style,
        \navbar(history),
        div([class('history-container')], [
            div([class('history-header')], [
                h2('Prompt History'),
                a([href('/clear'), class('btn-danger'),
                   onclick('return confirm("Clear all history?");')],
                  'Clear All')
            ]),
            \render_history(Rows)
        ])
    ]).

render_history([]) -->
    html(div([class('empty-state')], [
        p('No prompts analyzed yet.'),
        a([href('/analyze'), class('btn-primary')], 'Analyze your first prompt')
    ])).
render_history(Rows) -->
    html(table([class('history-table')], [
        thead(tr([th('#'), th('Prompt'), th('Tier'), th('Action')])),
        tbody(\history_rows(Rows))
    ])).

history_rows([]) --> [].
history_rows([row(ID, Text, Tier)|Rest]) -->
    {
        tier_color(Tier, TColor),
        tier_bg(Tier, TBg),
        ( string_length(Text, Len), Len > 80
          -> sub_string(Text, 0, 80, _, Short), atom_concat(Short, '...', Display)
          ;  Display = Text )
    },
    html(tr([
        td(ID),
        td([class('prompt-cell')], Display),
        td(span([class('tier-badge'),
                 style(['background:', TBg, '; color:', TColor,
                        '; border:1px solid ', TColor])],
                Tier)),
        td(a([href('/analyze'), class('btn-small')], 'New'))
    ])),
    history_rows(Rest).


% ============================================================
%  PAGE: CLEAR HISTORY
% ============================================================

clear_page(_Request) :-
    clear_history,
    reply_html_page(title('History Cleared'), [
        \page_style,
        \navbar(history),
        \alert_script('History cleared!'),
        \redirect_script('/history')
    ]).

redirect_script(URL) -->
    html(script(type('text/javascript'),
        ['window.location.href = "', URL, '";'])).


% ============================================================
%  SHARED COMPONENTS
% ============================================================

alert_script(Message) -->
    html(script(type('text/javascript'),
        ['alert("', Message, '");'])).

navbar(Active) -->
    html(nav([class('navbar')], [
        \nav_link('/',        'Home',           Active, home),
        \nav_link('/analyze', 'Analyze Prompt', Active, analyze),
        \nav_link('/history', 'History',        Active, history)
    ])).

nav_link(Href, Label, Active, Key) -->
    { ( Active = Key -> Class = 'nav-btn active' ; Class = 'nav-btn' ) },
    html(a([href(Href), class(Class)], Label)).


% ============================================================
%  GLOBAL CSS
% ============================================================

page_style -->
    html(style([type('text/css')], ['
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: "Segoe UI", Arial, sans-serif;
            background: #f4f4f4;
            color: #2c3e50;
            line-height: 1.6;
        }

        .navbar {
            background: #fff;
            padding: 12px 24px;
            display: flex;
            align-items: center;
            gap: 10px;
            border-bottom: 1px solid #ddd;
            box-shadow: 0 2px 4px rgba(0,0,0,0.06);
        }
        .nav-btn {
            text-decoration: none;
            color: #fff;
            background: #2196f3;
            padding: 8px 18px;
            border-radius: 4px;
            font-size: 0.95rem;
            border: 1px solid #2196f3;
            transition: background 0.2s;
        }
        .nav-btn:hover  { background: #1976d2; border-color: #1976d2; }
        .nav-btn.active { background: #0d47a1; border-color: #0d47a1; }

        .hero {
            text-align: center;
            padding: 60px 24px 40px;
            max-width: 820px;
            margin: 0 auto;
        }
        .hero h1 { font-size: 2.2rem; color: #1a237e; margin-bottom: 0.4rem; }
        .subtitle {
            color: #2196f3;
            font-size: 0.95rem;
            margin-bottom: 1.5rem;
            font-weight: bold;
        }
        .hero-body p {
            font-size: 1.05rem;
            color: #003366;
            font-weight: bold;
            margin-bottom: 0.6rem;
        }

        .btn-primary {
            display: inline-block;
            margin-top: 1.5rem;
            background: #2196f3;
            color: #fff;
            padding: 12px 28px;
            border-radius: 5px;
            text-decoration: none;
            border: none;
            font-size: 1rem;
            cursor: pointer;
            transition: background 0.2s;
        }
        .btn-primary:hover { background: #1976d2; }

        .btn-secondary {
            display: inline-block;
            margin-top: 1.5rem;
            background: #fff;
            color: #2196f3;
            padding: 12px 28px;
            border-radius: 5px;
            text-decoration: none;
            border: 1px solid #2196f3;
            font-size: 1rem;
            cursor: pointer;
            margin-left: 10px;
            transition: background 0.2s;
        }
        .btn-secondary:hover { background: #e3f2fd; }

        .btn-danger {
            display: inline-block;
            background: #e53935;
            color: #fff;
            padding: 8px 18px;
            border-radius: 4px;
            text-decoration: none;
            border: none;
            font-size: 0.9rem;
            cursor: pointer;
        }
        .btn-danger:hover { background: #b71c1c; }

        .btn-small {
            background: #2196f3;
            color: #fff;
            padding: 4px 12px;
            border-radius: 4px;
            text-decoration: none;
            font-size: 0.85rem;
        }
        .btn-small:hover { background: #1976d2; }

        .examples-section {
            max-width: 820px;
            margin: 0 auto 40px;
            padding: 0 24px;
        }
        .examples-section h2 {
            color: #1a237e;
            margin-bottom: 1rem;
            font-size: 1.3rem;
        }
        .example-list { list-style: none; padding: 0; }
        .example-item {
            background: #fff;
            border: 1px solid #ddd;
            border-left: 4px solid #2196f3;
            border-radius: 4px;
            padding: 12px 16px;
            margin-bottom: 10px;
            font-size: 0.97rem;
            color: #003366;
        }
        .quote-icon { color: #2196f3; font-weight: bold; }

        .form-container {
            max-width: 700px;
            margin: 40px auto;
            padding: 0 24px;
        }
        .form-container h2 {
            color: #1a237e;
            margin-bottom: 1.5rem;
            font-size: 1.6rem;
            text-align: center;
        }
        .analyze-form .form-group { margin-bottom: 1.2rem; }
        .analyze-form label {
            display: block;
            font-weight: bold;
            color: #2c3e50;
            margin-bottom: 6px;
        }
        .analyze-form textarea {
            width: 100%;
            padding: 12px;
            border: 1px solid #ccc;
            border-radius: 5px;
            font-size: 1rem;
            font-family: "Segoe UI", Arial, sans-serif;
            resize: vertical;
        }
        .analyze-form textarea:focus {
            outline: none;
            border-color: #2196f3;
            box-shadow: 0 0 0 2px rgba(33,150,243,0.15);
        }
        .form-actions { margin-top: 1rem; }

        .tip-box {
            background: #e3f2fd;
            border: 1px solid #90caf9;
            border-radius: 6px;
            padding: 16px 20px;
            margin-top: 1.5rem;
        }
        .tip-box h3 {
            color: #0d47a1;
            margin-bottom: 0.6rem;
            font-size: 1rem;
            text-align: left;
        }
        .tip-box ul { padding-left: 20px; }
        .tip-box li { color: #003366; font-size: 0.95rem; margin-bottom: 4px; }

        .result-container {
            max-width: 700px;
            margin: 40px auto;
            padding: 0 24px;
        }
        .result-container h2 {
            color: #1a237e;
            margin-bottom: 1.2rem;
            font-size: 1.6rem;
            text-align: center;
        }
        .result-card {
            background: #fff;
            border-radius: 8px;
            border: 1px solid #ddd;
            padding: 28px 32px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.07);
        }
        .prompt-display {
            background: #f8f9fa;
            border-left: 4px solid #2196f3;
            border-radius: 4px;
            padding: 12px 16px;
            margin-bottom: 1.5rem;
        }
        .prompt-display .label {
            font-weight: bold;
            color: #2c3e50;
            font-size: 0.85rem;
            display: block;
            margin-bottom: 4px;
        }
        .prompt-text { color: #003366; font-size: 1rem; margin: 0; }

        .score-row {
            display: flex;
            align-items: center;
            gap: 16px;
            margin-bottom: 1.2rem;
            flex-wrap: wrap;
        }
        .score-box {
            border: 2px solid;
            border-radius: 8px;
            padding: 12px 24px;
            text-align: center;
            min-width: 110px;
        }
        .score-num {
            font-size: 2.4rem;
            font-weight: bold;
            display: block;
        }
        .score-label { font-size: 0.85rem; color: #555; }
        .tier-box {
            border: 2px solid;
            border-radius: 8px;
            padding: 12px 24px;
            font-size: 1.2rem;
            font-weight: bold;
            text-transform: capitalize;
            min-width: 140px;
            text-align: center;
        }
        .tier-label { font-size: 0.85rem; font-weight: normal; display: block; }
        .tier-val   { font-size: 1.4rem; }

        .score-bar-wrap  { margin-bottom: 1.5rem; }
        .score-bar-bg    { height: 10px; background: #e0e0e0; border-radius: 5px; overflow: hidden; margin-bottom: 4px; }
        .score-bar-fill  { height: 100%; border-radius: 5px; }
        .tier-labels     { display: flex; justify-content: space-between; font-size: 0.75rem; color: #888; }

        .feedback-ok {
            background: #d4edda;
            border: 1px solid #28a745;
            border-radius: 5px;
            padding: 12px 16px;
            color: #155724;
            font-size: 0.97rem;
            margin-bottom: 1rem;
        }
        .feedback-section { margin-bottom: 1rem; }
        .feedback-section h3 {
            color: #2c3e50;
            margin-bottom: 0.6rem;
            font-size: 1rem;
            text-align: left;
        }
        .feedback-list  { list-style: none; padding: 0; }
        .feedback-item {
            background: #f8f9fa;
            border: 1px solid #dee2e6;
            border-radius: 5px;
            padding: 10px 14px;
            margin-bottom: 8px;
            font-size: 0.95rem;
            color: #2c3e50;
        }
        .arrow { color: #2196f3; font-weight: bold; }

        .history-container {
            max-width: 900px;
            margin: 40px auto;
            padding: 0 24px;
        }
        .history-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.2rem;
        }
        .history-header h2 { color: #1a237e; font-size: 1.6rem; }

        .history-table {
            width: 100%;
            border-collapse: collapse;
            background: #fff;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 6px rgba(0,0,0,0.07);
        }
        .history-table th,
        .history-table td {
            padding: 12px 16px;
            text-align: left;
            border-bottom: 1px solid #f0f0f0;
            font-size: 0.95rem;
        }
        .history-table thead { background: #1a237e; color: #fff; }
        .history-table thead th { font-weight: bold; }
        .history-table tbody tr:hover { background: #f5f5f5; }
        .prompt-cell { max-width: 400px; color: #003366; }

        .tier-badge {
            padding: 3px 12px;
            border-radius: 12px;
            font-size: 0.85rem;
            font-weight: bold;
            text-transform: capitalize;
        }
        .empty-state { text-align: center; padding: 60px 0; color: #888; }
        .empty-state p { font-size: 1.2rem; margin-bottom: 1rem; }

        h2 { text-align: center; }

        @media (max-width: 600px) {
            .score-row { flex-direction: column; }
            .result-card { padding: 18px 14px; }
            .navbar { flex-wrap: wrap; }
        }
    '])).


% ============================================================
%  SERVER STARTUP
% ============================================================

:- initialization(start).

start :-
    Port = 8080,
    format('~n=============================================~n'),
    format('  AI Prompt Quality Analyzer~n'),
    format('  CM2520 - Logic Programming~n'),
    format('  Server running on port ~w~n', [Port]),
    format('  Open: http://localhost:~w/~n', [Port]),
    format('=============================================~n~n'),
    start_server(Port).
