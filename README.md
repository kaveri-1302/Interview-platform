# AI-Powered Interview Preparation Platform

A full-stack Flask web app for mock interview practice, NLP-based answer evaluation,
performance tracking, resume parsing, and skill gap prediction.

## Tech Stack
- Backend: Python, Flask
- Database: MySQL
- Frontend: HTML, CSS, JavaScript (Chart.js for dashboards)
- NLP: keyword/stem-based answer evaluation (NLTK)
- Resume parsing: pdfplumber, python-docx

## Project Structure
```
interview_platform/
├── app.py                  # Main Flask application & routes
├── db_config.py            # MySQL connection config
├── database.sql            # Schema + seed data
├── requirements.txt
├── modules/
│   ├── nlp_evaluator.py    # Keyword-based NLP scoring
│   ├── resume_parser.py    # Resume text & skill extraction
│   └── skill_gap_engine.py # Skill gap prediction & recommendations
├── templates/              # Jinja2 HTML templates
├── static/css/style.css
├── static/js/main.js
└── uploads/                # Uploaded resumes
```

## Setup Instructions

### 1. Install MySQL and create the database
```bash
mysql -u root -p < database.sql
```

### 2. Configure database credentials
Edit `db_config.py` and set your MySQL password:
```python
DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': 'YOUR_MYSQL_PASSWORD',
    'database': 'interview_platform'
}
```

### 3. Install Python dependencies
```bash
pip install -r requirements.txt
```

### 4. Run the application
```bash
python app.py
```

Visit `http://localhost:5000` in your browser.

## Features
1. **Authentication** — Register/login with hashed passwords (Werkzeug).
2. **Mock Interview** — Pick a role (Software Engineer / Data Analyst), answer 5
   random questions, get NLP keyword-matched scores instantly.
3. **Performance Memory** — Per-topic average scores tracked across all sessions
   (`performance_memory` table), surfacing recurring weak areas on the dashboard.
4. **Resume Upload & Parsing** — Upload PDF/DOCX/TXT resumes; skills are extracted
   via a skill dictionary and saved to `resume_skills`.
5. **Skill Gap Prediction** — Compares `resume_skills` + weak topics against
   `role_skills` requirements, producing a gap table, priority recommendations,
   and a placement readiness percentage.
6. **Dashboards** — Chart.js line chart for score trends, tables for weak topics,
   skill gaps, and recommendations.

## Extending
- Add more questions/roles in `database.sql` (`questions`, `role_skills` tables).
- Add more skills to `SKILL_DICTIONARY` in `modules/resume_parser.py`.
- Add more learning resources in `LEARNING_RESOURCES` in `modules/skill_gap_engine.py`.
- Swap keyword-based NLP for embeddings (e.g., sentence-transformers) in
  `modules/nlp_evaluator.py` for semantic scoring.
