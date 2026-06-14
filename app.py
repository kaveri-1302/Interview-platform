import os
from flask import Flask, render_template, request, redirect, url_for, session, flash, jsonify
from werkzeug.security import generate_password_hash, check_password_hash
from werkzeug.utils import secure_filename
from datetime import datetime
import pandas as pd
from openpyxl import load_workbook

from db_config import get_db_connection
from modules.nlp_evaluator import evaluate_answer, get_topic_feedback
from modules.resume_parser import parse_resume
from modules.skill_gap_engine import predict_skill_gaps, generate_recommendations, calculate_readiness_score

def save_new_result(full_name, email, role, overall_score):

    data = pd.DataFrame(
        [[full_name, email, role, overall_score]],
        columns=["Name", "Email", "Role", "Score"]
    )

    file = "interview_results.xlsx"

    if not os.path.exists(file):
        data.to_excel(file, index=False)
    else:
        with pd.ExcelWriter(
            file,
            mode="a",
            engine="openpyxl",
            if_sheet_exists="overlay"
        ) as writer:

            sheet = writer.book.active

            data.to_excel(
                writer,
                index=False,
                header=False,
                startrow=sheet.max_row
            )
def export_all_results():

    conn = get_db_connection()

    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
        SELECT
            u.full_name,
            u.email,
            s.role,
            s.overall_score,
            s.completed_at
        FROM users u
        JOIN interview_sessions s
        ON u.user_id = s.user_id
        WHERE s.completed_at IS NOT NULL
        ORDER BY s.completed_at DESC
    """)

    data = cursor.fetchall()

    cursor.close()
    conn.close()

    df = pd.DataFrame(data)

    df.to_excel(
        "interview_results.xlsx",
        index=False
    )
app = Flask(__name__)
app.secret_key = os.environ.get('SECRET_KEY', 'change_this_secret_key_in_production')

UPLOAD_FOLDER = os.path.join(os.path.dirname(__file__), 'uploads')
ALLOWED_EXTENSIONS = {'pdf', 'docx', 'txt'}
app.config['UPLOAD_FOLDER'] = UPLOAD_FOLDER
os.makedirs(UPLOAD_FOLDER, exist_ok=True)

# All roles available for mock interview
ROLES = [
    'Software Engineer',
    'Data Analyst',
    'Frontend Developer',
    'Backend Developer',
    'DevOps Engineer',
    'Machine Learning Engineer',
    'Cybersecurity Analyst',
    'Product Manager',
    'UI/UX Designer',
    'Cloud Architect',
    'QA Engineer',
    'Business Analyst',
]

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS


def login_required(view_func):
    from functools import wraps
    @wraps(view_func)
    def wrapped(*args, **kwargs):
        if 'user_id' not in session:
            flash('Please log in to continue.', 'warning')
            return redirect(url_for('login'))
        return view_func(*args, **kwargs)
    return wrapped


# ===================== AUTH ROUTES =====================

@app.route('/')
def index():
    if 'user_id' in session:
        return redirect(url_for('dashboard'))
    return render_template('index.html', roles=ROLES)


@app.route('/register', methods=['GET', 'POST'])
def register():
    if request.method == 'POST':
        username = request.form['username'].strip()
        email = request.form['email'].strip()
        full_name = request.form['full_name'].strip()
        password = request.form['password']
        target_role = request.form.get('target_role', 'Software Engineer')

        if not username or not email or not password:
            flash('All fields are required.', 'danger')
            return redirect(url_for('register'))

        hashed_pw = generate_password_hash(password)
        conn = get_db_connection()
        if conn is None:
            flash('Database connection failed.', 'danger')
            return redirect(url_for('register'))

        cursor = conn.cursor()
        try:
            cursor.execute(
                "INSERT INTO users (username, email, password, full_name, target_role) VALUES (%s, %s, %s, %s, %s)",
                (username, email, hashed_pw, full_name, target_role)
            )
            conn.commit()
            flash('Registration successful! Please log in.', 'success')
            return redirect(url_for('login'))
        except Exception as e:
            conn.rollback()
            flash(f'Registration failed: {e}', 'danger')
        finally:
            cursor.close()
            conn.close()

    return render_template('register.html', roles=ROLES)


@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        username = request.form['username'].strip()
        password = request.form['password']

        conn = get_db_connection()
        if conn is None:
            flash('Database connection failed.', 'danger')
            return redirect(url_for('login'))

        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM users WHERE username = %s", (username,))
        user = cursor.fetchone()
        cursor.close()
        conn.close()

        if user and check_password_hash(user['password'], password):
            session['user_id'] = user['user_id']
            session['username'] = user['username']
            session['target_role'] = user['target_role']
            flash('Logged in successfully!', 'success')
            return redirect(url_for('dashboard'))
        else:
            flash('Invalid username or password.', 'danger')

    return render_template('login.html')


@app.route('/logout')
def logout():
    session.clear()
    flash('Logged out successfully.', 'info')
    return redirect(url_for('index'))


# ===================== DASHBOARD =====================

@app.route('/dashboard')
@login_required
def dashboard():
    user_id = session['user_id']
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
        SELECT session_id, role, overall_score, started_at, completed_at
        FROM interview_sessions
        WHERE user_id = %s ORDER BY started_at DESC LIMIT 5
    """, (user_id,))
    recent_sessions = cursor.fetchall()

    cursor.execute("""
        SELECT session_id, overall_score, started_at
        FROM interview_sessions
        WHERE user_id = %s AND completed_at IS NOT NULL
        ORDER BY started_at ASC
    """, (user_id,))
    trend_data = cursor.fetchall()

    cursor.execute("""
        SELECT topic, avg_score, total_attempts
        FROM performance_memory
        WHERE user_id = %s ORDER BY avg_score ASC LIMIT 5
    """, (user_id,))
    weak_topics = cursor.fetchall()

    cursor.execute("""
        SELECT COUNT(*) as total_sessions, AVG(overall_score) as avg_score
        FROM interview_sessions WHERE user_id = %s AND completed_at IS NOT NULL
    """, (user_id,))
    stats = cursor.fetchone()

    cursor.close()
    conn.close()

    return render_template('dashboard.html',
                           recent_sessions=recent_sessions,
                           trend_data=trend_data,
                           weak_topics=weak_topics,
                           stats=stats)


# ===================== INTERVIEW MODULE =====================

@app.route('/interview/start', methods=['GET', 'POST'])
@login_required
def start_interview():
    if request.method == 'POST':
        role = request.form['role']
        if role not in ROLES:
            flash('Invalid role selected.', 'danger')
            return redirect(url_for('start_interview'))

        user_id = session['user_id']
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute(
            "INSERT INTO interview_sessions (user_id, role) VALUES (%s, %s)",
            (user_id, role)
        )
        conn.commit()
        session_id = cursor.lastrowid
        cursor.close()
        conn.close()

        return redirect(url_for('take_interview', session_id=session_id))

    return render_template('start_interview.html', roles=ROLES)


@app.route('/interview/<int:session_id>', methods=['GET', 'POST'])
@login_required
def take_interview(session_id):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("SELECT * FROM interview_sessions WHERE session_id = %s AND user_id = %s",
                   (session_id, session['user_id']))
    interview_session = cursor.fetchone()

    if not interview_session:
        cursor.close()
        conn.close()
        flash('Invalid interview session.', 'danger')
        return redirect(url_for('dashboard'))

    if request.method == 'POST':
        question_ids = request.form.getlist('question_id')
        total_score = 0
        count = 0

        for qid in question_ids:
            cursor.execute("SELECT * FROM questions WHERE question_id = %s", (qid,))
            question = cursor.fetchone()
            if not question:
                continue

            q_type = question.get('question_type', 'text')

            if q_type == 'mcq':
                # Score MCQ: 100 if correct, 0 if wrong
                selected = request.form.get(f'mcq_{qid}', '')
                correct = question.get('correct_option', '')
                score = 100.0 if selected.upper() == correct.upper() else 0.0
                answer_text = f"Selected: {selected}"
                matched_kw = correct if selected.upper() == correct.upper() else ''
                missing_kw = '' if selected.upper() == correct.upper() else correct
            elif q_type == 'coding':
                # Score coding: keyword/concept match on their approach text
                answer_text = request.form.get(f'answer_{qid}', '')
                result = evaluate_answer(answer_text, question['keywords'])
                score = result['score']
                matched_kw = ','.join(result['matched'])
                missing_kw = ','.join(result['missing'])
            else:
                # Text question: NLP keyword match
                answer_text = request.form.get(f'answer_{qid}', '')
                result = evaluate_answer(answer_text, question['keywords'])
                score = result['score']
                matched_kw = ','.join(result['matched'])
                missing_kw = ','.join(result['missing'])

            total_score += score
            count += 1

            cursor.execute("""
                INSERT INTO responses (session_id, question_id, answer_text, score, matched_keywords, missing_keywords, topic, question_type)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
            """, (session_id, qid, answer_text, score, matched_kw, missing_kw, question['topic'], q_type))

            # Update performance memory
            cursor.execute("""
                INSERT INTO performance_memory (user_id, topic, total_attempts, total_score, avg_score)
                VALUES (%s, %s, 1, %s, %s)
                ON DUPLICATE KEY UPDATE
                    total_attempts = total_attempts + 1,
                    total_score = total_score + %s,
                    avg_score = (total_score + %s) / (total_attempts + 1)
            """, (session['user_id'], question['topic'], score, score, score, score))

        avg_score = round(total_score / count, 2) if count > 0 else 0

        cursor.execute("""
            UPDATE interview_sessions
            SET overall_score = %s, completed_at = %s
            WHERE session_id = %s
            """, (avg_score, datetime.now(), session_id))

        conn.commit()

        # Export all completed interviews to Excel
        export_all_results()

        cursor.close()
        conn.close()

        return redirect(url_for('interview_results', session_id=session_id))

    # GET: fetch questions (mix of text, MCQ, coding)
    # Get 3 text, 2 MCQ, 2 coding (or as available)
    questions = []

    cursor.execute("""
        SELECT * FROM questions WHERE role = %s AND question_type = 'text'
        ORDER BY RAND() LIMIT 4
    """, (interview_session['role'],))
    questions.extend(cursor.fetchall())

    cursor.execute("""
        SELECT * FROM questions WHERE role = %s AND question_type = 'mcq'
        ORDER BY RAND() LIMIT 3
    """, (interview_session['role'],))
    questions.extend(cursor.fetchall())

    cursor.execute("""
        SELECT * FROM questions WHERE role = %s AND question_type = 'coding'
        ORDER BY RAND() LIMIT 2
    """, (interview_session['role'],))
    questions.extend(cursor.fetchall())

    # Shuffle so types are mixed
    import random
    random.shuffle(questions)

    cursor.close()
    conn.close()

    return render_template('take_interview.html', questions=questions, session_id=session_id,
                           role=interview_session['role'])


@app.route('/interview/results/<int:session_id>')
@login_required
def interview_results(session_id):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("SELECT * FROM interview_sessions WHERE session_id = %s AND user_id = %s",
                   (session_id, session['user_id']))
    interview_session = cursor.fetchone()

    cursor.execute("""
        SELECT r.*, q.question_text, q.topic, q.question_type,
               q.option_a, q.option_b, q.option_c, q.option_d,
               q.correct_option, q.explanation, q.expected_output
        FROM responses r JOIN questions q ON r.question_id = q.question_id
        WHERE r.session_id = %s
    """, (session_id,))
    responses = cursor.fetchall()

    for r in responses:
        r['feedback'] = get_topic_feedback(r['score'])
        r['matched_list'] = [k for k in (r['matched_keywords'] or '').split(',') if k]
        r['missing_list'] = [k for k in (r['missing_keywords'] or '').split(',') if k]

    cursor.close()
    conn.close()

    return render_template('interview_results.html', session=interview_session, responses=responses)


@app.route('/interview/history')
@login_required
def interview_history():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("""
        SELECT * FROM interview_sessions
        WHERE user_id = %s AND completed_at IS NOT NULL
        ORDER BY started_at DESC
    """, (session['user_id'],))
    sessions_list = cursor.fetchall()
    cursor.close()
    conn.close()
    return render_template('interview_history.html', sessions=sessions_list)


# ===================== RESUME =====================

@app.route('/resume', methods=['GET', 'POST'])
@login_required
def resume_upload():
    if request.method == 'POST':
        if 'resume_file' not in request.files:
            flash('No file selected.', 'danger')
            return redirect(url_for('resume_upload'))

        file = request.files['resume_file']
        if file.filename == '' or not allowed_file(file.filename):
            flash('Please upload a valid PDF, DOCX, or TXT file.', 'danger')
            return redirect(url_for('resume_upload'))

        filename = secure_filename(f"user_{session['user_id']}_{file.filename}")
        filepath = os.path.join(app.config['UPLOAD_FOLDER'], filename)
        file.save(filepath)

        result = parse_resume(filepath)
        skills = result['skills']

        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("DELETE FROM resume_skills WHERE user_id = %s", (session['user_id'],))
        for skill in skills:
            cursor.execute(
                "INSERT INTO resume_skills (user_id, skill, source) VALUES (%s, %s, 'resume')",
                (session['user_id'], skill)
            )
        conn.commit()
        cursor.close()
        conn.close()

        flash(f'Resume processed! {len(skills)} skills extracted.', 'success')
        return render_template('resume_result.html', skills=skills, filename=file.filename)

    return render_template('resume_upload.html')


# ===================== SKILL GAP =====================

@app.route('/skill-gap')
@login_required
def skill_gap():
    user_id = session['user_id']
    role = session.get('target_role', 'Software Engineer')

    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("SELECT skill, importance FROM role_skills WHERE role = %s", (role,))
    role_requirements = cursor.fetchall()

    cursor.execute("SELECT skill FROM resume_skills WHERE user_id = %s", (user_id,))
    user_skills = [row['skill'] for row in cursor.fetchall()]

    cursor.execute("SELECT topic FROM performance_memory WHERE user_id = %s AND avg_score < 60", (user_id,))
    weak_topics = [row['topic'] for row in cursor.fetchall()]

    cursor.close()
    conn.close()

    if not role_requirements:
        flash(f'No skill data available for role: {role}', 'warning')
        gaps = []
        recommendations = []
        readiness = 0
    else:
        gaps = predict_skill_gaps(role_requirements, user_skills, weak_topics)
        recommendations = generate_recommendations(gaps)
        readiness = calculate_readiness_score(gaps)

        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("DELETE FROM recommendations WHERE user_id = %s", (user_id,))
        for rec in recommendations:
            cursor.execute("""
                INSERT INTO recommendations (user_id, skill, resource_title, resource_url, priority)
                VALUES (%s, %s, %s, %s, %s)
            """, (user_id, rec['skill'], rec['resource_title'], rec['resource_url'], rec['priority']))
        conn.commit()
        cursor.close()
        conn.close()

    return render_template('skill_gap.html', role=role, gaps=gaps,
                           recommendations=recommendations, readiness=readiness,
                           user_skills=user_skills)


# ===================== API ENDPOINTS =====================

@app.route('/api/performance-trend')
@login_required
def api_performance_trend():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("""
        SELECT overall_score, started_at FROM interview_sessions
        WHERE user_id = %s AND completed_at IS NOT NULL ORDER BY started_at ASC
    """, (session['user_id'],))
    data = cursor.fetchall()
    cursor.close()
    conn.close()

    labels = [row['started_at'].strftime('%Y-%m-%d %H:%M') for row in data]
    scores = [row['overall_score'] for row in data]
    return jsonify({'labels': labels, 'scores': scores})


@app.route('/api/topic-performance')
@login_required
def api_topic_performance():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("""
        SELECT topic, avg_score FROM performance_memory WHERE user_id = %s ORDER BY avg_score ASC
    """, (session['user_id'],))
    data = cursor.fetchall()
    cursor.close()
    conn.close()

    labels = [row['topic'] for row in data]
    scores = [round(row['avg_score'], 2) for row in data]
    return jsonify({'labels': labels, 'scores': scores})


if __name__ == '__main__':
    app.run(debug=True, port=5000)
