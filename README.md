# Python for Data Analysts : A Self-Practice Course

Built for someone starting from zero code and aiming to become a data analyst.

## How this course works

Each of the 14 folders is one lesson. Every lesson folder has the same 3 files:

| File | What it's for |
|---|---|
| `lesson.md` | Plain-language explanation of the concept, with examples. Read this first. |
| `exercises.py` | Questions to answer. Each question is a function with a `# TODO` — you write code inside it. Don't rename the functions. |
| `check.py` | Run this AFTER you finish exercises.py. It automatically tests your answers and tells you PASS/FAIL for each question, plus a score. |
| `solutions.py` | The answer key. Only open this if you're stuck or want to compare your approach after checking. |

## How to practice (do this every day)

1. Open the lesson folder in PyCharm or VS Code.
2. Read `lesson.md`.
3. Open `exercises.py`, fill in each function.
4. Run `check.py` in that same folder. Fix anything marked FAIL, re-run, until everything PASSES.
5. Only then peek at `solutions.py` — compare style, not just answers.
6. Move to the next numbered folder.

Do NOT skip ahead — lesson 5 assumes you're comfortable with lessons 1–4. If you get stuck for more than 20–30 minutes on one question, look at the solution, understand it, then close it and retype it yourself from memory.

## Setup (one-time)

1. Install Python 3.11+ from python.org if you haven't already.
2. Open this whole `python_course` folder as a Project in PyCharm, or as a Folder in VS Code.
3. Open a terminal inside the editor and run:
   ```
   pip install numpy pandas matplotlib seaborn
   ```
4. To run any file: right-click it → Run (PyCharm), or open it and press the Run triangle (VS Code).

## Course map

**Part A — Python Fundamentals**
1. Variables & Data Types
2. Operators, Input & Output
3. Control Flow (if / elif / else)
4. Loops (for / while)
5. Lists & Tuples
6. Dictionaries & Sets
7. Functions
8. Files & Error Handling

**Part B — Data Analysis**
9. NumPy Basics
10. Pandas — Series & DataFrames
11. Data Cleaning
12. Data Manipulation (filter, group, merge, pivot)
13. Data Visualization
14. Capstone Project — a small synthetic health-survey dataset, styled like your research work, to analyze end-to-end

Pace suggestion: 1 lesson every 1–3 days for Part A, 2–4 days for Part B (they're denser). That's roughly 6–8 weeks to finish the whole course at a relaxed pace.

## A note on how these checkers work
`check.py` imports your `exercises.py` and calls each function with test inputs, comparing the output to the correct answer. It never modifies your file. If a check errors out instead of showing PASS/FAIL, it usually means the function is still empty (has `pass` in it) — that's expected until you write code.
