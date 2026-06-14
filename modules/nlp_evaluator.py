"""
NLP Evaluation Module
Performs keyword-based analysis of candidate answers using
text normalization, stemming, and semantic keyword matching.
"""
import re
import string

try:
    import nltk
    from nltk.stem import PorterStemmer
    from nltk.corpus import stopwords
    nltk.download('stopwords', quiet=True)
    STOPWORDS = set(stopwords.words('english'))
    stemmer = PorterStemmer()
    NLTK_AVAILABLE = True
except Exception:
    # Fallback if nltk data isn't available
    NLTK_AVAILABLE = False
    STOPWORDS = set([
        'the','is','at','which','on','a','an','and','or','of','to','in','for',
        'with','as','by','that','this','it','from','be','are','was','were',
        'has','have','had','but','not','can','will','would','should','could',
        'do','does','did','i','you','he','she','they','we','my','your'
    ])
    class SimpleStemmer:
        def stem(self, word):
            for suf in ['ing','ed','es','s','ly']:
                if word.endswith(suf) and len(word) - len(suf) > 2:
                    return word[:-len(suf)]
            return word
    stemmer = SimpleStemmer()


def clean_text(text):
    """Lowercase, remove punctuation, tokenize."""
    text = text.lower()
    text = text.translate(str.maketrans('', '', string.punctuation))
    tokens = text.split()
    return tokens


def normalize_tokens(tokens):
    """Remove stopwords and apply stemming."""
    result = []
    for tok in tokens:
        if tok in STOPWORDS or len(tok) < 2:
            continue
        result.append(stemmer.stem(tok))
    return set(result)


def evaluate_answer(answer_text, expected_keywords):
    """
    Compares the candidate's answer against expected keywords.

    Args:
        answer_text (str): candidate's raw answer
        expected_keywords (str): comma-separated keywords/phrases

    Returns:
        dict: {score, matched, missing, total_keywords}
    """
    if not answer_text or not answer_text.strip():
        keywords = [k.strip() for k in expected_keywords.split(',') if k.strip()]
        return {
            'score': 0.0,
            'matched': [],
            'missing': keywords,
            'total_keywords': len(keywords)
        }

    answer_tokens = normalize_tokens(clean_text(answer_text))
    keywords = [k.strip().lower() for k in expected_keywords.split(',') if k.strip()]

    matched = []
    missing = []

    for kw in keywords:
        kw_tokens = normalize_tokens(clean_text(kw))
        if not kw_tokens:
            continue
        # multi-word keyword: check if all tokens present, OR direct substring match
        if kw_tokens.issubset(answer_tokens) or kw.lower() in answer_text.lower():
            matched.append(kw)
        else:
            # partial match - any keyword token present counts as partial credit
            overlap = kw_tokens.intersection(answer_tokens)
            if overlap and len(overlap) >= len(kw_tokens) / 2:
                matched.append(kw)
            else:
                missing.append(kw)

    total = len(keywords)
    score = round((len(matched) / total) * 100, 2) if total > 0 else 0.0

    # Bonus for answer length / completeness (max +5)
    word_count = len(answer_tokens)
    length_bonus = min(word_count / 20 * 5, 5)
    score = min(round(score * 0.9 + length_bonus, 2), 100.0)

    return {
        'score': score,
        'matched': matched,
        'missing': missing,
        'total_keywords': total
    }


def get_topic_feedback(score):
    """Generate qualitative feedback based on score."""
    if score >= 80:
        return "Excellent! You have strong command of this topic."
    elif score >= 60:
        return "Good attempt, but some key concepts are missing."
    elif score >= 40:
        return "Needs improvement. Review the core concepts of this topic."
    else:
        return "Weak understanding. This topic needs focused study."
