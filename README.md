# AI Prompt Quality Analyzer (Prolog-based Web Application)

This is a web-based AI Prompt Quality Analyzer developed using SWI-Prolog. It uses a rule-based expert system to evaluate the quality of prompts written for AI systems and provides a score, tier, and actionable feedback.

## 🔧 Features

- 📝 **Prompt Analysis**: Enter any AI prompt and receive an instant quality score out of 100.
- 🏆 **Quality Tiers**: Prompts are classified into four tiers — **Excellent**, **Good**, **Fair**, or **Poor**.
- 💡 **Feedback Generator**: Detailed improvement suggestions are generated based on which Prolog rules fired.
- 📜 **Prompt History**: All analyzed prompts are stored at runtime using a dynamic knowledge base (`assertz/1`).

---

## 📁 Project Structure

| File | Description |
|---|---|
| `web_interface.pl` | Main file — starts the HTTP server and contains all page handlers |
| `keywords.pl` | Knowledge base — spam keywords, vague phrases, persona directives, context keywords |
| `rules.pl` | Detection rules — 5 Prolog rules that evaluate a prompt |
| `scoring.pl` | Scoring engine — calculates score out of 100 and classifies into quality tiers |
| `feedback.pl` | Feedback generator — produces improvement tips using `findall/3` |
| `prompt_log.pl` | Dynamic knowledge base — stores prompt history at runtime |

---

## 🧠 Scoring Breakdown

| Rule | Points |
|---|---|
| Prompt has 5+ words (`sufficient_length/2`) | +20 |
| Prompt has 10+ words (`sufficient_length/2`) | +10 |
| Contains a context keyword (`has_context_keyword/1`) | +25 |
| Contains a persona directive (`has_persona_directive/1`) | +20 |
| No vague phrases (`\+contains_vague_phrase/1`) | +15 |
| No spam keywords (`\+contains_spam/1`) | +10 |
| **Maximum** | **100** |

| Score | Tier |
|---|---|
| 80 – 100 | Excellent |
| 55 – 79  | Good |
| 30 – 54  | Fair |
| 0  – 29  | Poor |

---

## 🚀 Getting Started

### 🛠 Prerequisites

- Install [SWI-Prolog](https://www.swi-prolog.org/Download.html) on your system.

### ▶️ Running the Application

1. Open your terminal or command prompt.
2. Navigate to the directory containing the Prolog files.
3. Run the following command:

   ```bash
   swipl -s web_interface.pl
   ```

4. Once the server has started, open your web browser and go to:

   ```
   http://localhost:8080/
   ```

---

## 🤖 UI

![Homepage Screenshot](screenshots/1.png)
![Analyze Page Screenshot](screenshots/2.png)
![Result Page Screenshot](screenshots/3.png)
