"""
Resume Parsing & Skill Extraction Module
Extracts text from PDF/DOCX resumes and identifies skills
by matching against a predefined skill dictionary.
"""
import re
import os

# Master skill dictionary - extend as needed
SKILL_DICTIONARY = [
    'python', 'java', 'c++', 'c', 'javascript', 'typescript', 'html', 'css',
    'sql', 'mysql', 'postgresql', 'mongodb', 'nosql', 'oracle',
    'flask', 'django', 'fastapi', 'spring', 'spring boot', 'node.js', 'express',
    'react', 'angular', 'vue', 'redux', 'bootstrap', 'tailwind',
    'data structures', 'algorithms', 'oop', 'system design', 'design patterns',
    'machine learning', 'deep learning', 'nlp', 'computer vision', 'tensorflow',
    'pytorch', 'scikit-learn', 'pandas', 'numpy', 'matplotlib', 'seaborn',
    'power bi', 'tableau', 'excel', 'data cleaning', 'data analysis',
    'statistics', 'probability', 'visualization',
    'git', 'github', 'docker', 'kubernetes', 'jenkins', 'ci/cd', 'aws',
    'azure', 'gcp', 'linux', 'rest api', 'graphql', 'microservices',
    'operating systems', 'networking', 'dbms', 'agile', 'scrum',
    'unit testing', 'pytest', 'junit', 'selenium', 'api testing',
    'hadoop', 'spark', 'kafka', 'redis', 'elasticsearch'
]


def extract_text_from_file(filepath):
    """Extract raw text from PDF, DOCX, or TXT resume."""
    ext = os.path.splitext(filepath)[1].lower()
    text = ""

    if ext == '.pdf':
        try:
            import pdfplumber
            with pdfplumber.open(filepath) as pdf:
                for page in pdf.pages:
                    page_text = page.extract_text()
                    if page_text:
                        text += page_text + "\n"
        except Exception as e:
            print(f"PDF extraction error: {e}")

    elif ext == '.docx':
        try:
            import docx
            doc = docx.Document(filepath)
            text = "\n".join([para.text for para in doc.paragraphs])
        except Exception as e:
            print(f"DOCX extraction error: {e}")

    elif ext == '.txt':
        with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
            text = f.read()

    return text


def extract_skills(text):
    """Match text against skill dictionary (case-insensitive, word boundary aware)."""
    if not text:
        return []

    text_lower = text.lower()
    found_skills = []

    for skill in SKILL_DICTIONARY:
        # build regex pattern, escape special chars like c++ and node.js
        pattern = r'(?<![a-z0-9])' + re.escape(skill) + r'(?![a-z0-9])'
        if re.search(pattern, text_lower):
            found_skills.append(skill.title())

    return sorted(set(found_skills))


def parse_resume(filepath):
    """Full pipeline: extract text -> extract skills."""
    text = extract_text_from_file(filepath)
    skills = extract_skills(text)
    return {
        'raw_text_length': len(text),
        'skills': skills
    }
