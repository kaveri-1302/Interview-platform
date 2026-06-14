"""
Skill Gap Prediction Engine
Compares a user's existing skills (from resume + performance memory)
against role requirements and generates prioritized learning
recommendations.
"""

# Learning resource map - skill -> recommended resource
LEARNING_RESOURCES = {
    'data structures': ('Data Structures Crash Course', 'https://www.geeksforgeeks.org/data-structures/'),
    'algorithms': ('Algorithms Specialization', 'https://www.coursera.org/specializations/algorithms'),
    'oop': ('OOP Concepts Guide', 'https://www.geeksforgeeks.org/object-oriented-programming-oops-concept-in-java/'),
    'database': ('Database Design Fundamentals', 'https://www.khanacademy.org/computing/computer-programming/sql'),
    'system design': ('System Design Primer', 'https://github.com/donnemartin/system-design-primer'),
    'operating systems': ('OS Concepts Course', 'https://www.geeksforgeeks.org/operating-systems/'),
    'networking': ('Computer Networking Basics', 'https://www.coursera.org/learn/computer-networking'),
    'python': ('Python for Everybody', 'https://www.py4e.com/'),
    'java': ('Java Programming Masterclass', 'https://www.codecademy.com/learn/learn-java'),
    'sql': ('SQL for Data Analysis', 'https://mode.com/sql-tutorial/'),
    'git': ('Git & GitHub Crash Course', 'https://www.freecodecamp.org/news/git-and-github-for-beginners/'),
    'rest api': ('REST API Design', 'https://restfulapi.net/'),
    'statistics': ('Statistics Fundamentals', 'https://www.khanacademy.org/math/statistics-probability'),
    'visualization': ('Data Visualization with Python', 'https://www.kaggle.com/learn/data-visualization'),
    'excel': ('Excel Skills for Data Analysis', 'https://www.coursera.org/learn/excel-data-analysis'),
    'machine learning': ('Machine Learning Crash Course', 'https://developers.google.com/machine-learning/crash-course'),
    'power bi': ('Power BI for Beginners', 'https://learn.microsoft.com/en-us/power-bi/fundamentals/'),
    'data cleaning': ('Data Cleaning with Pandas', 'https://www.kaggle.com/learn/data-cleaning'),
}

DEFAULT_RESOURCE = ('General Topic Study Guide', 'https://www.geeksforgeeks.org/')


def predict_skill_gaps(role_requirements, user_skills, weak_topics=None):
    """
    Compare role requirements with user's current skills and weak topics.

    Args:
        role_requirements (list of dict): [{'skill': str, 'importance': int}, ...]
        user_skills (list of str): skills extracted from resume
        weak_topics (list of str): topics where user scored poorly in interviews

    Returns:
        list of dict: gap analysis sorted by priority
            [{'skill', 'status', 'importance', 'priority', 'reason'}]
    """
    user_skills_lower = set(s.lower() for s in user_skills)
    weak_topics_lower = set(t.lower() for t in (weak_topics or []))

    gaps = []
    for req in role_requirements:
        skill = req['skill']
        skill_lower = skill.lower()
        importance = req.get('importance', 5)

        has_skill = skill_lower in user_skills_lower
        is_weak = skill_lower in weak_topics_lower

        if not has_skill:
            status = 'Missing'
            reason = 'Not found in resume/profile'
        elif is_weak:
            status = 'Weak'
            reason = 'Low interview performance on this topic'
        else:
            status = 'Adequate'
            reason = 'Present in profile and good interview performance'

        # priority score: missing skills with high importance score highest
        if status == 'Missing':
            priority_score = importance * 2
        elif status == 'Weak':
            priority_score = importance * 1.5
        else:
            priority_score = 0

        gaps.append({
            'skill': skill,
            'status': status,
            'importance': importance,
            'priority_score': priority_score,
            'reason': reason
        })

    gaps.sort(key=lambda x: x['priority_score'], reverse=True)
    return gaps


def generate_recommendations(gaps, top_n=5):
    """
    Generate learning recommendations for top skill gaps.

    Returns:
        list of dict: [{'skill', 'resource_title', 'resource_url', 'priority'}]
    """
    recommendations = []
    actionable_gaps = [g for g in gaps if g['status'] != 'Adequate']

    for gap in actionable_gaps[:top_n]:
        skill_lower = gap['skill'].lower()
        title, url = LEARNING_RESOURCES.get(skill_lower, DEFAULT_RESOURCE)

        if gap['priority_score'] >= 14:
            priority = 'High'
        elif gap['priority_score'] >= 7:
            priority = 'Medium'
        else:
            priority = 'Low'

        recommendations.append({
            'skill': gap['skill'],
            'resource_title': title,
            'resource_url': url,
            'priority': priority
        })

    return recommendations


def calculate_readiness_score(gaps):
    """
    Calculate overall placement readiness percentage based on
    proportion of 'Adequate' skills vs total required skills.
    """
    if not gaps:
        return 0.0

    total_importance = sum(g['importance'] for g in gaps)
    adequate_importance = sum(g['importance'] for g in gaps if g['status'] == 'Adequate')

    if total_importance == 0:
        return 0.0

    readiness = round((adequate_importance / total_importance) * 100, 2)
    return readiness
