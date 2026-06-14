-- AI-Powered Interview Preparation Platform - Enhanced Database Schema
CREATE DATABASE IF NOT EXISTS interview_platform;
USE interview_platform;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(150),
    target_role VARCHAR(150) DEFAULT 'Software Engineer',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Questions bank (type: 'text', 'mcq', 'coding')
CREATE TABLE IF NOT EXISTS questions (
    question_id INT AUTO_INCREMENT PRIMARY KEY,
    role VARCHAR(150) NOT NULL,
    topic VARCHAR(150) NOT NULL,
    question_text TEXT NOT NULL,
    keywords TEXT NOT NULL,
    difficulty VARCHAR(50) DEFAULT 'Medium',
    question_type VARCHAR(20) DEFAULT 'text',
    -- For MCQ
    option_a TEXT,
    option_b TEXT,
    option_c TEXT,
    option_d TEXT,
    correct_option CHAR(1),
    explanation TEXT,
    -- For coding
    starter_code TEXT,
    expected_output TEXT
);

-- Interview sessions
CREATE TABLE IF NOT EXISTS interview_sessions (
    session_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    role VARCHAR(150) NOT NULL,
    overall_score FLOAT DEFAULT 0,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Individual responses
CREATE TABLE IF NOT EXISTS responses (
    response_id INT AUTO_INCREMENT PRIMARY KEY,
    session_id INT NOT NULL,
    question_id INT NOT NULL,
    answer_text TEXT,
    score FLOAT DEFAULT 0,
    matched_keywords TEXT,
    missing_keywords TEXT,
    topic VARCHAR(150),
    question_type VARCHAR(20) DEFAULT 'text',
    FOREIGN KEY (session_id) REFERENCES interview_sessions(session_id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE
);

-- Performance memory
CREATE TABLE IF NOT EXISTS performance_memory (
    memory_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    topic VARCHAR(150) NOT NULL,
    total_attempts INT DEFAULT 0,
    total_score FLOAT DEFAULT 0,
    avg_score FLOAT DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_user_topic (user_id, topic),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Role required skills
CREATE TABLE IF NOT EXISTS role_skills (
    id INT AUTO_INCREMENT PRIMARY KEY,
    role VARCHAR(150) NOT NULL,
    skill VARCHAR(150) NOT NULL,
    importance INT DEFAULT 5
);

-- Extracted resume skills
CREATE TABLE IF NOT EXISTS resume_skills (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    skill VARCHAR(150) NOT NULL,
    source VARCHAR(50) DEFAULT 'resume',
    extracted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Learning recommendations
CREATE TABLE IF NOT EXISTS recommendations (
    rec_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    skill VARCHAR(150) NOT NULL,
    resource_title VARCHAR(255),
    resource_url VARCHAR(500),
    priority VARCHAR(20) DEFAULT 'Medium',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ===================== SEED: ROLE SKILLS =====================

INSERT INTO role_skills (role, skill, importance) VALUES
-- Software Engineer
('Software Engineer', 'Data Structures', 9), ('Software Engineer', 'Algorithms', 9),
('Software Engineer', 'OOP', 8), ('Software Engineer', 'Database', 8),
('Software Engineer', 'System Design', 7), ('Software Engineer', 'Operating Systems', 7),
('Software Engineer', 'Networking', 6), ('Software Engineer', 'Python', 8),
('Software Engineer', 'Java', 7), ('Software Engineer', 'SQL', 7),
('Software Engineer', 'Git', 6), ('Software Engineer', 'REST API', 6),
-- Data Analyst
('Data Analyst', 'SQL', 9), ('Data Analyst', 'Statistics', 9),
('Data Analyst', 'Python', 8), ('Data Analyst', 'Visualization', 8),
('Data Analyst', 'Excel', 7), ('Data Analyst', 'Machine Learning', 6),
('Data Analyst', 'Power BI', 6), ('Data Analyst', 'Data Cleaning', 7),
-- Frontend Developer
('Frontend Developer', 'HTML/CSS', 9), ('Frontend Developer', 'JavaScript', 9),
('Frontend Developer', 'React', 8), ('Frontend Developer', 'TypeScript', 7),
('Frontend Developer', 'Responsive Design', 8), ('Frontend Developer', 'REST APIs', 7),
('Frontend Developer', 'Git', 6), ('Frontend Developer', 'Testing', 6),
-- Backend Developer
('Backend Developer', 'REST API Design', 9), ('Backend Developer', 'Database Design', 9),
('Backend Developer', 'Authentication', 8), ('Backend Developer', 'System Design', 8),
('Backend Developer', 'Python/Node.js', 8), ('Backend Developer', 'Caching', 7),
('Backend Developer', 'Microservices', 7), ('Backend Developer', 'Docker', 6),
-- DevOps Engineer
('DevOps Engineer', 'Linux', 9), ('DevOps Engineer', 'Docker', 9),
('DevOps Engineer', 'Kubernetes', 8), ('DevOps Engineer', 'CI/CD', 9),
('DevOps Engineer', 'AWS/GCP/Azure', 8), ('DevOps Engineer', 'Terraform', 7),
('DevOps Engineer', 'Networking', 7), ('DevOps Engineer', 'Monitoring', 7),
-- Machine Learning Engineer
('Machine Learning Engineer', 'Python', 9), ('Machine Learning Engineer', 'Statistics', 9),
('Machine Learning Engineer', 'Deep Learning', 8), ('Machine Learning Engineer', 'NLP', 7),
('Machine Learning Engineer', 'Feature Engineering', 8), ('Machine Learning Engineer', 'SQL', 6),
('Machine Learning Engineer', 'TensorFlow/PyTorch', 8), ('Machine Learning Engineer', 'MLOps', 7),
-- Cybersecurity Analyst
('Cybersecurity Analyst', 'Networking', 9), ('Cybersecurity Analyst', 'Ethical Hacking', 8),
('Cybersecurity Analyst', 'Cryptography', 8), ('Cybersecurity Analyst', 'SIEM Tools', 7),
('Cybersecurity Analyst', 'Incident Response', 8), ('Cybersecurity Analyst', 'Linux', 7),
('Cybersecurity Analyst', 'Risk Assessment', 7), ('Cybersecurity Analyst', 'Compliance', 6),
-- Product Manager
('Product Manager', 'Product Strategy', 9), ('Product Manager', 'User Research', 8),
('Product Manager', 'Agile/Scrum', 8), ('Product Manager', 'Data Analysis', 7),
('Product Manager', 'Roadmapping', 8), ('Product Manager', 'Stakeholder Management', 7),
('Product Manager', 'A/B Testing', 6), ('Product Manager', 'Market Analysis', 7),
-- UI/UX Designer
('UI/UX Designer', 'User Research', 9), ('UI/UX Designer', 'Wireframing', 9),
('UI/UX Designer', 'Prototyping', 8), ('UI/UX Designer', 'Figma', 8),
('UI/UX Designer', 'Usability Testing', 8), ('UI/UX Designer', 'Design Systems', 7),
('UI/UX Designer', 'Typography', 6), ('UI/UX Designer', 'Accessibility', 7),
-- Cloud Architect
('Cloud Architect', 'AWS/GCP/Azure', 9), ('Cloud Architect', 'Networking', 8),
('Cloud Architect', 'Security', 8), ('Cloud Architect', 'Cost Optimization', 7),
('Cloud Architect', 'Microservices', 8), ('Cloud Architect', 'Terraform', 8),
('Cloud Architect', 'Kubernetes', 7), ('Cloud Architect', 'Disaster Recovery', 7),
-- QA Engineer
('QA Engineer', 'Manual Testing', 9), ('QA Engineer', 'Automation Testing', 9),
('QA Engineer', 'Selenium', 8), ('QA Engineer', 'API Testing', 8),
('QA Engineer', 'Test Planning', 8), ('QA Engineer', 'Bug Reporting', 7),
('QA Engineer', 'CI/CD', 6), ('QA Engineer', 'Performance Testing', 7),
-- Business Analyst
('Business Analyst', 'Requirements Gathering', 9), ('Business Analyst', 'Process Modeling', 8),
('Business Analyst', 'SQL', 7), ('Business Analyst', 'Stakeholder Communication', 9),
('Business Analyst', 'Data Analysis', 7), ('Business Analyst', 'Agile', 7),
('Business Analyst', 'Documentation', 8), ('Business Analyst', 'Excel', 7);


-- ===================== SEED: QUESTIONS =====================

-- ==================== SOFTWARE ENGINEER ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('Software Engineer', 'Data Structures', 'Explain the difference between an array and a linked list.', 'array,linked list,memory,contiguous,pointer,insertion,deletion,traversal,index', 'Easy', 'text'),
('Software Engineer', 'Data Structures', 'What is a hash table and how does it handle collisions?', 'hash table,hashing,collision,chaining,open addressing,key,value,bucket,load factor', 'Medium', 'text'),
('Software Engineer', 'Data Structures', 'Explain the difference between a stack and a queue with real-world examples.', 'stack,queue,LIFO,FIFO,push,pop,enqueue,dequeue,call stack,printer', 'Easy', 'text'),
('Software Engineer', 'Data Structures', 'What is a binary tree and what are its types?', 'binary tree,BST,balanced,AVL,heap,root,leaf,node,traversal,inorder,preorder,postorder', 'Medium', 'text'),
('Software Engineer', 'Algorithms', 'Explain the time complexity of binary search and how it works.', 'binary search,log n,sorted array,divide and conquer,mid,complexity', 'Medium', 'text'),
('Software Engineer', 'Algorithms', 'What is dynamic programming? Give an example.', 'dynamic programming,memoization,overlapping subproblems,optimal substructure,fibonacci,knapsack,top-down,bottom-up', 'Hard', 'text'),
('Software Engineer', 'Algorithms', 'Explain quicksort and its average time complexity.', 'quicksort,pivot,partition,O(n log n),divide,conquer,worst case,O(n^2)', 'Medium', 'text'),
('Software Engineer', 'OOP', 'Explain the four pillars of object-oriented programming.', 'encapsulation,inheritance,polymorphism,abstraction,class,object,interface', 'Easy', 'text'),
('Software Engineer', 'OOP', 'What is the difference between an abstract class and an interface?', 'abstract class,interface,implementation,multiple inheritance,method,contract,instantiate', 'Medium', 'text'),
('Software Engineer', 'Database', 'What is database normalization and why is it important?', 'normalization,redundancy,normal form,1NF,2NF,3NF,functional dependency,integrity', 'Medium', 'text'),
('Software Engineer', 'Database', 'Explain ACID properties in DBMS.', 'acid,atomicity,consistency,isolation,durability,transaction,database', 'Medium', 'text'),
('Software Engineer', 'System Design', 'How would you design a URL shortening service?', 'hashing,database,scalability,load balancer,encoding,base62,cache,api,redirect', 'Hard', 'text'),
('Software Engineer', 'System Design', 'How do you design a rate limiter?', 'rate limiter,token bucket,sliding window,fixed window,Redis,API gateway,throttling,counter', 'Hard', 'text'),
('Software Engineer', 'Operating Systems', 'Explain the difference between a process and a thread.', 'process,thread,memory,context switching,concurrency,parallelism,lightweight,resources', 'Medium', 'text'),
('Software Engineer', 'Networking', 'Explain the TCP three-way handshake.', 'tcp,syn,ack,handshake,connection,reliable,three-way,syn-ack', 'Medium', 'text'),
('Software Engineer', 'Python', 'What are Python decorators and how do they work?', 'decorator,function,wrapper,higher order function,syntax,@,python,closure', 'Medium', 'text'),
('Software Engineer', 'Python', 'Explain list comprehensions in Python with an example.', 'list comprehension,iterable,expression,filter,map,concise,python,loop', 'Easy', 'text');

-- Software Engineer MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('Software Engineer', 'Data Structures', 'What is the time complexity of searching in a balanced BST?', 'BST,search,O(log n)', 'Medium', 'mcq',
 'O(1)', 'O(log n)', 'O(n)', 'O(n^2)', 'B',
 'A balanced BST has height log(n), so searching requires at most log(n) comparisons.'),

('Software Engineer', 'Algorithms', 'Which sorting algorithm has the best average-case time complexity?', 'sorting,merge sort,quicksort,O(n log n)', 'Medium', 'mcq',
 'Bubble Sort - O(n^2)', 'Merge Sort - O(n log n)', 'Selection Sort - O(n^2)', 'Insertion Sort - O(n^2)', 'B',
 'Merge Sort guarantees O(n log n) in all cases. Quicksort averages O(n log n) but worst case is O(n^2).'),

('Software Engineer', 'OOP', 'Which OOP concept allows a child class to provide its own implementation of a parent method?', 'polymorphism,overriding,inheritance', 'Easy', 'mcq',
 'Encapsulation', 'Abstraction', 'Method Overriding', 'Method Overloading', 'C',
 'Method Overriding lets a subclass provide a specific implementation of a method already defined in its parent class.'),

('Software Engineer', 'Database', 'Which SQL clause is used to filter groups returned by GROUP BY?', 'SQL,HAVING,GROUP BY,WHERE', 'Easy', 'mcq',
 'WHERE', 'FILTER', 'HAVING', 'ORDER BY', 'C',
 'HAVING is used to filter groups after GROUP BY, while WHERE filters individual rows before grouping.'),

('Software Engineer', 'Networking', 'What does DNS stand for and what does it do?', 'DNS,domain,IP,resolution', 'Easy', 'mcq',
 'Data Network Service - transfers files', 'Domain Name System - translates domain names to IP addresses', 'Dynamic Network Standard - routes packets', 'Distributed Node Service - manages nodes', 'B',
 'DNS (Domain Name System) translates human-readable domain names like google.com into IP addresses.'),

('Software Engineer', 'Operating Systems', 'What is a deadlock in operating systems?', 'deadlock,mutual exclusion,hold and wait,circular wait', 'Medium', 'mcq',
 'When a process runs too fast', 'When two or more processes wait indefinitely for resources held by each other', 'When the CPU is idle', 'When memory is full', 'B',
 'Deadlock occurs when processes are blocked forever, each waiting for a resource held by another process in the cycle.');

-- Software Engineer Coding Questions
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, starter_code, expected_output) VALUES
('Software Engineer', 'Algorithms', 'Write a function to reverse a string without using built-in reverse methods.', 'reverse,string,loop,index,two-pointer', 'Easy', 'coding',
'def reverse_string(s):\n    # Write your solution here\n    pass\n\nprint(reverse_string("hello"))  # Expected: "olleh"\nprint(reverse_string("Python")) # Expected: "nohtyP"',
'olleh\nnohtyP'),

('Software Engineer', 'Data Structures', 'Implement a function to check if a string is a palindrome.', 'palindrome,string,reverse,two-pointer,check', 'Easy', 'coding',
'def is_palindrome(s):\n    # Write your solution here\n    # Should return True or False\n    pass\n\nprint(is_palindrome("racecar"))  # True\nprint(is_palindrome("hello"))    # False\nprint(is_palindrome("madam"))    # True',
'True\nFalse\nTrue'),

('Software Engineer', 'Algorithms', 'Write a function that finds the two numbers in a list that add up to a target sum. Return their indices.', 'two sum,hash map,dictionary,indices,target', 'Medium', 'coding',
'def two_sum(nums, target):\n    # Write your solution here\n    # Return list of two indices\n    pass\n\nprint(two_sum([2, 7, 11, 15], 9))   # [0, 1]\nprint(two_sum([3, 2, 4], 6))         # [1, 2]',
'[0, 1]\n[1, 2]'),

('Software Engineer', 'Data Structures', 'Implement a stack using a Python list with push, pop, and peek operations.', 'stack,push,pop,peek,LIFO,list', 'Medium', 'coding',
'class Stack:\n    def __init__(self):\n        # Initialize your stack here\n        pass\n    \n    def push(self, item):\n        pass\n    \n    def pop(self):\n        pass\n    \n    def peek(self):\n        pass\n    \n    def is_empty(self):\n        pass\n\ns = Stack()\ns.push(1)\ns.push(2)\ns.push(3)\nprint(s.peek())  # 3\nprint(s.pop())   # 3\nprint(s.peek())  # 2',
'3\n3\n2');


-- ==================== DATA ANALYST ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('Data Analyst', 'SQL', 'Explain the difference between INNER JOIN and LEFT JOIN.', 'inner join,left join,sql,table,matching rows,null,query', 'Easy', 'text'),
('Data Analyst', 'SQL', 'What is a window function in SQL? Give an example.', 'window function,OVER,PARTITION BY,ROW_NUMBER,RANK,LEAD,LAG,aggregate', 'Hard', 'text'),
('Data Analyst', 'Statistics', 'What is the difference between mean, median, and mode?', 'mean,median,mode,average,central tendency,distribution,statistics', 'Easy', 'text'),
('Data Analyst', 'Statistics', 'Explain p-value and statistical significance.', 'p-value,significance,null hypothesis,hypothesis testing,alpha,0.05,reject', 'Medium', 'text'),
('Data Analyst', 'Statistics', 'What is the Central Limit Theorem?', 'central limit theorem,sample,distribution,normal,mean,large sample,population', 'Medium', 'text'),
('Data Analyst', 'Python', 'How do you handle missing data in a pandas DataFrame?', 'pandas,missing data,dropna,fillna,nan,imputation,dataframe', 'Medium', 'text'),
('Data Analyst', 'Python', 'What is the difference between merge and join in pandas?', 'merge,join,pandas,dataframe,key,axis,inner,outer,left,right', 'Medium', 'text'),
('Data Analyst', 'Visualization', 'When would you use a bar chart vs a histogram?', 'bar chart,histogram,categorical,continuous,distribution,visualization,frequency', 'Easy', 'text'),
('Data Analyst', 'Visualization', 'What is a heatmap and when is it useful?', 'heatmap,correlation,matrix,color,intensity,pattern,bivariate', 'Easy', 'text'),
('Data Analyst', 'Excel', 'Explain VLOOKUP and its limitations.', 'vlookup,lookup,excel,index match,column,limitation,error', 'Easy', 'text');

-- Data Analyst MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('Data Analyst', 'SQL', 'Which SQL function is used to count the number of rows in a result set?', 'COUNT,SQL,aggregate', 'Easy', 'mcq',
 'SUM()', 'TOTAL()', 'COUNT()', 'NUMBER()', 'C',
 'COUNT() is the standard SQL aggregate function that counts the number of rows matching a condition.'),

('Data Analyst', 'Statistics', 'What does a correlation coefficient of -1 indicate?', 'correlation,negative,perfect,relationship', 'Medium', 'mcq',
 'No relationship between variables', 'Perfect positive linear relationship', 'Perfect negative linear relationship', 'Random relationship', 'C',
 'A correlation coefficient of -1 means a perfect negative linear relationship — as one variable increases, the other decreases proportionally.'),

('Data Analyst', 'Python', 'Which pandas method is used to get summary statistics of a DataFrame?', 'pandas,describe,statistics,summary', 'Easy', 'mcq',
 'df.summary()', 'df.stats()', 'df.describe()', 'df.info()', 'C',
 'df.describe() returns count, mean, std, min, quartiles, and max for numeric columns.'),

('Data Analyst', 'Visualization', 'Which chart type is best for showing the relationship between two continuous variables?', 'scatter plot,correlation,continuous,relationship', 'Easy', 'mcq',
 'Bar Chart', 'Pie Chart', 'Scatter Plot', 'Line Chart', 'C',
 'A scatter plot displays two continuous variables on X and Y axes, making it ideal for showing correlations and distributions.');

-- Data Analyst Coding
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, starter_code, expected_output) VALUES
('Data Analyst', 'Python', 'Given a list of numbers, write a function that returns the mean, median and mode.', 'mean,median,mode,statistics,list,calculation', 'Medium', 'coding',
'from statistics import mean, median, mode\n\ndef get_stats(numbers):\n    # Return a dict with mean, median, mode\n    pass\n\nresult = get_stats([1, 2, 2, 3, 4, 5, 5, 5])\nprint(f"Mean: {result[''mean'']}")    # Mean: 3.375\nprint(f"Median: {result[''median'']}") # Median: 3.5\nprint(f"Mode: {result[''mode'']}")    # Mode: 5',
'Mean: 3.375\nMedian: 3.5\nMode: 5'),

('Data Analyst', 'SQL', 'Write a SQL query to find the top 3 customers by total purchase amount from a table called orders (columns: customer_id, amount).', 'SQL,GROUP BY,ORDER BY,LIMIT,aggregate,SUM', 'Medium', 'coding',
'-- Write your SQL query below\n-- Table: orders(customer_id INT, amount DECIMAL)\n-- Expected: top 3 customers by total spend\n\nSELECT \n    -- your query here\nFROM orders\n-- add your clauses',
'SELECT customer_id, SUM(amount) as total_spent\nFROM orders\nGROUP BY customer_id\nORDER BY total_spent DESC\nLIMIT 3;');


-- ==================== FRONTEND DEVELOPER ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('Frontend Developer', 'JavaScript', 'Explain the difference between var, let, and const in JavaScript.', 'var,let,const,scope,hoisting,block,function,reassign,redeclare', 'Easy', 'text'),
('Frontend Developer', 'JavaScript', 'What is the event loop in JavaScript and how does async work?', 'event loop,call stack,callback queue,async,await,promise,non-blocking,single-threaded', 'Hard', 'text'),
('Frontend Developer', 'JavaScript', 'Explain closures in JavaScript with an example.', 'closure,function,scope,lexical,inner,outer,variable,access', 'Medium', 'text'),
('Frontend Developer', 'React', 'What are React hooks and why were they introduced?', 'hooks,useState,useEffect,functional component,class component,lifecycle,state,side effects', 'Medium', 'text'),
('Frontend Developer', 'React', 'Explain the virtual DOM and how React uses it.', 'virtual DOM,real DOM,reconciliation,diffing,render,performance,update,fiber', 'Medium', 'text'),
('Frontend Developer', 'HTML/CSS', 'Explain the CSS box model.', 'box model,margin,padding,border,content,width,height,CSS', 'Easy', 'text'),
('Frontend Developer', 'HTML/CSS', 'What is CSS specificity and how is it calculated?', 'specificity,selector,ID,class,element,inline,!important,cascade,weight', 'Medium', 'text'),
('Frontend Developer', 'Responsive Design', 'What is the difference between em, rem, px, and % in CSS?', 'em,rem,px,percent,relative,absolute,root,font-size,responsive', 'Medium', 'text'),
('Frontend Developer', 'REST APIs', 'How do you handle API calls in React? Explain with fetch or axios.', 'fetch,axios,API,async,await,useEffect,promise,error handling,loading state', 'Medium', 'text'),
('Frontend Developer', 'Testing', 'What is the difference between unit testing and integration testing?', 'unit test,integration test,Jest,React Testing Library,mock,component,isolation', 'Medium', 'text');

-- Frontend MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('Frontend Developer', 'JavaScript', 'What does "=== " do differently from "==" in JavaScript?', 'strict equality,type coercion,comparison', 'Easy', 'mcq',
 'They are identical', 'Checks value only', 'Checks value AND type (no type coercion)', 'Checks type only', 'C',
 '=== is strict equality — it checks both value and type without type coercion. == performs type coercion before comparing.'),

('Frontend Developer', 'React', 'Which hook is used to perform side effects in a functional React component?', 'useEffect,hook,side effect,lifecycle', 'Easy', 'mcq',
 'useState', 'useContext', 'useEffect', 'useReducer', 'C',
 'useEffect runs after every render (or conditionally) and is used for side effects like data fetching, subscriptions, and DOM mutations.'),

('Frontend Developer', 'HTML/CSS', 'What CSS property is used to make a flex container wrap its items?', 'flexbox,flex-wrap,CSS,layout', 'Easy', 'mcq',
 'flex-direction: wrap', 'flex-wrap: wrap', 'flex: wrap', 'display: wrap', 'B',
 'flex-wrap: wrap allows flex items to wrap onto multiple lines when there isn''t enough space on a single row.'),

('Frontend Developer', 'JavaScript', 'What is the output of: console.log(typeof null)?', 'typeof,null,JavaScript,quirk', 'Medium', 'mcq',
 '"null"', '"undefined"', '"object"', '"boolean"', 'C',
 'typeof null === "object" is a well-known JavaScript bug that has existed since the language was created and is kept for backward compatibility.');

-- Frontend Coding
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, starter_code, expected_output) VALUES
('Frontend Developer', 'JavaScript', 'Write a debounce function that delays invoking a function until after a specified wait time has elapsed since the last time it was called.', 'debounce,closure,setTimeout,clearTimeout,delay,performance', 'Hard', 'coding',
'function debounce(func, wait) {\n  // Write your implementation here\n  // Should return a function that delays calling func\n}\n\n// Test\nconst log = debounce((msg) => console.log(msg), 300);\nlog("Hello"); // Only this fires after 300ms\nlog("Hello"); // Previous cancelled\nlog("Hello World"); // Fires after 300ms',
'Hello World'),

('Frontend Developer', 'JavaScript', 'Write a function that flattens a nested array to a single level.', 'flatten,array,recursion,reduce,spread,nested', 'Medium', 'coding',
'function flattenArray(arr) {\n  // Flatten nested array to single level\n  // e.g. [1,[2,[3,[4]]]] => [1,2,3,4]\n}\n\nconsole.log(flattenArray([1, [2, 3], [4, [5, 6]]]));\n// [1, 2, 3, 4, 5, 6]\nconsole.log(flattenArray([1, [2, [3, [4]]]]));\n// [1, 2, 3, 4]',
'[1, 2, 3, 4, 5, 6]\n[1, 2, 3, 4]');


-- ==================== BACKEND DEVELOPER ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('Backend Developer', 'REST API Design', 'What are RESTful principles? Explain with examples.', 'REST,stateless,client-server,uniform interface,HTTP,GET,POST,PUT,DELETE,resource,endpoint', 'Medium', 'text'),
('Backend Developer', 'REST API Design', 'What is the difference between PUT and PATCH in HTTP?', 'PUT,PATCH,idempotent,partial update,full update,HTTP,resource', 'Medium', 'text'),
('Backend Developer', 'Authentication', 'Explain JWT authentication and how it works.', 'JWT,JSON Web Token,header,payload,signature,stateless,token,bearer,secret key,expire', 'Medium', 'text'),
('Backend Developer', 'Authentication', 'What is OAuth 2.0 and what problem does it solve?', 'OAuth,authorization,access token,refresh token,scope,client,server,third-party', 'Hard', 'text'),
('Backend Developer', 'Database Design', 'Explain indexing in databases and when to use it.', 'index,B-tree,query performance,search,scan,compound index,covering index,trade-off', 'Medium', 'text'),
('Backend Developer', 'Caching', 'What is Redis and how is it used for caching?', 'Redis,cache,in-memory,key-value,TTL,invalidation,performance,session,pub-sub', 'Medium', 'text'),
('Backend Developer', 'Microservices', 'What are microservices and how do they differ from monoliths?', 'microservices,monolith,service,API,independent,deployment,scalability,fault isolation', 'Medium', 'text'),
('Backend Developer', 'System Design', 'How would you design a scalable notification system?', 'message queue,Kafka,RabbitMQ,producer,consumer,async,webhook,push,email,SMS,scalable', 'Hard', 'text'),
('Backend Developer', 'Docker', 'What is Docker and what problem does it solve?', 'Docker,container,image,dockerfile,environment,isolation,portability,deployment,dependency', 'Easy', 'text');

-- Backend MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('Backend Developer', 'REST API Design', 'Which HTTP status code means "Resource Not Found"?', 'HTTP,404,status code', 'Easy', 'mcq',
 '200', '401', '404', '500', 'C',
 '404 Not Found is returned when the server cannot find the requested resource.'),

('Backend Developer', 'Authentication', 'Where should JWTs be stored on the client side for maximum security?', 'JWT,storage,cookie,localStorage,security', 'Medium', 'mcq',
 'localStorage', 'sessionStorage', 'HttpOnly Cookie', 'URL parameter', 'C',
 'HttpOnly cookies are inaccessible to JavaScript, protecting against XSS attacks. localStorage and sessionStorage are vulnerable to XSS.'),

('Backend Developer', 'Database Design', 'What type of database relationship is "one order can have many items"?', 'one-to-many,relationship,foreign key', 'Easy', 'mcq',
 'One-to-One', 'One-to-Many', 'Many-to-Many', 'Self-referencing', 'B',
 'One-to-Many: one order can contain multiple items, but each item belongs to one order. Represented by a foreign key in the "many" table.');

-- Backend Coding
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, starter_code, expected_output) VALUES
('Backend Developer', 'REST API Design', 'Write a simple Flask API endpoint that accepts a POST request with JSON body {"name": "Alice", "age": 25} and returns a greeting response.', 'Flask,REST,POST,JSON,endpoint,route,request,response', 'Medium', 'coding',
'from flask import Flask, request, jsonify\n\napp = Flask(__name__)\n\n@app.route("/greet", methods=["POST"])\ndef greet():\n    # Parse JSON body and return greeting\n    # Expected: {"message": "Hello, Alice! You are 25 years old."}\n    pass\n\nif __name__ == "__main__":\n    app.run(debug=True)',
'{"message": "Hello, Alice! You are 25 years old."}');


-- ==================== DEVOPS ENGINEER ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('DevOps Engineer', 'CI/CD', 'What is CI/CD and what are its benefits?', 'continuous integration,continuous delivery,deployment,pipeline,automated testing,build,release,Jenkins,GitHub Actions', 'Easy', 'text'),
('DevOps Engineer', 'Docker', 'Explain the difference between a Docker image and a container.', 'docker,image,container,layer,dockerfile,run,build,immutable,instance', 'Easy', 'text'),
('DevOps Engineer', 'Kubernetes', 'What is Kubernetes and what problems does it solve?', 'Kubernetes,orchestration,pod,node,cluster,deployment,service,scaling,self-healing,load balancing', 'Medium', 'text'),
('DevOps Engineer', 'Linux', 'Explain common Linux commands used in DevOps.', 'grep,awk,sed,tail,chmod,systemctl,ps,netstat,curl,ssh,cron,bash,pipeline', 'Easy', 'text'),
('DevOps Engineer', 'Monitoring', 'What is observability in DevOps? Explain logs, metrics, and traces.', 'observability,logs,metrics,traces,Prometheus,Grafana,ELK,alerting,SLO,SLI', 'Medium', 'text'),
('DevOps Engineer', 'AWS/GCP/Azure', 'Explain the difference between IaaS, PaaS, and SaaS.', 'IaaS,PaaS,SaaS,infrastructure,platform,software,EC2,Heroku,AWS,cloud,managed', 'Easy', 'text'),
('DevOps Engineer', 'Terraform', 'What is Infrastructure as Code (IaC) and why is Terraform popular?', 'Terraform,IaC,infrastructure as code,declarative,state,provider,resource,plan,apply,idempotent', 'Medium', 'text'),
('DevOps Engineer', 'Networking', 'Explain what a load balancer does and its types.', 'load balancer,round robin,least connections,IP hash,layer 4,layer 7,nginx,HAProxy,sticky session', 'Medium', 'text');

-- DevOps MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('DevOps Engineer', 'Docker', 'Which Docker command is used to build an image from a Dockerfile?', 'docker build,Dockerfile,image,command', 'Easy', 'mcq',
 'docker run', 'docker build', 'docker create', 'docker start', 'B',
 'docker build -t imagename . builds a Docker image from a Dockerfile in the current directory.'),

('DevOps Engineer', 'Kubernetes', 'What is the smallest deployable unit in Kubernetes?', 'Kubernetes,pod,container,unit', 'Easy', 'mcq',
 'Container', 'Pod', 'Node', 'Cluster', 'B',
 'A Pod is the smallest deployable unit in Kubernetes. It can contain one or more containers that share network and storage.'),

('DevOps Engineer', 'CI/CD', 'Which tool is NOT a CI/CD platform?', 'CI/CD,Jenkins,GitHub Actions,Terraform', 'Easy', 'mcq',
 'Jenkins', 'GitHub Actions', 'Terraform', 'CircleCI', 'C',
 'Terraform is an Infrastructure as Code tool, not a CI/CD platform. Jenkins, GitHub Actions, and CircleCI are CI/CD platforms.');

-- DevOps Coding
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, starter_code, expected_output) VALUES
('DevOps Engineer', 'Linux', 'Write a bash script that checks if a service (e.g., nginx) is running and restarts it if it is not.', 'bash,script,systemctl,service,check,restart,conditonal', 'Medium', 'coding',
'#!/bin/bash\n# Write a script to check if nginx is running\n# and restart it if it is not\n\nSERVICE="nginx"\n\n# Check if service is running\n# If not, restart it and log the action\n# Hint: use systemctl is-active or pgrep\n\n# Your code here',
'Service nginx is running.\n# OR if not running:\nService nginx is NOT running. Restarting...\nnginx started successfully.');


-- ==================== MACHINE LEARNING ENGINEER ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('Machine Learning Engineer', 'Statistics', 'Explain bias-variance tradeoff in machine learning.', 'bias,variance,tradeoff,overfitting,underfitting,model complexity,generalization,error', 'Medium', 'text'),
('Machine Learning Engineer', 'Statistics', 'What is the difference between supervised, unsupervised, and reinforcement learning?', 'supervised,unsupervised,reinforcement,labeled,unlabeled,reward,classification,clustering', 'Easy', 'text'),
('Machine Learning Engineer', 'Feature Engineering', 'What is feature engineering and why is it important?', 'feature engineering,transformation,normalization,encoding,categorical,numerical,selection,creation', 'Medium', 'text'),
('Machine Learning Engineer', 'Deep Learning', 'Explain how a neural network learns using backpropagation.', 'backpropagation,gradient descent,loss function,weights,chain rule,learning rate,epoch,update', 'Hard', 'text'),
('Machine Learning Engineer', 'Deep Learning', 'What is the vanishing gradient problem and how is it solved?', 'vanishing gradient,deep network,sigmoid,ReLU,batch normalization,LSTM,residual,initialization', 'Hard', 'text'),
('Machine Learning Engineer', 'NLP', 'Explain the transformer architecture and why it replaced RNNs.', 'transformer,attention,self-attention,BERT,GPT,encoder,decoder,positional encoding,parallelism,RNN', 'Hard', 'text'),
('Machine Learning Engineer', 'MLOps', 'What is MLOps and why is it important?', 'MLOps,model deployment,monitoring,drift,pipeline,reproducibility,CI/CD,versioning,serving', 'Medium', 'text');

-- ML MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('Machine Learning Engineer', 'Statistics', 'Which metric is best for evaluating a model on an imbalanced dataset?', 'imbalanced,F1-score,accuracy,precision,recall', 'Medium', 'mcq',
 'Accuracy', 'F1-Score', 'Mean Squared Error', 'R-squared', 'B',
 'F1-Score combines precision and recall, making it more reliable than accuracy for imbalanced datasets where one class dominates.'),

('Machine Learning Engineer', 'Deep Learning', 'Which activation function is most commonly used in hidden layers of deep networks today?', 'ReLU,activation,sigmoid,tanh,deep learning', 'Easy', 'mcq',
 'Sigmoid', 'Tanh', 'ReLU', 'Softmax', 'C',
 'ReLU (Rectified Linear Unit) is most popular because it avoids vanishing gradients and is computationally efficient.'),

('Machine Learning Engineer', 'Statistics', 'What is cross-validation used for?', 'cross-validation,overfitting,generalization,model evaluation', 'Easy', 'mcq',
 'Speed up model training', 'Evaluate model generalization and reduce overfitting', 'Increase model complexity', 'Reduce training data size', 'B',
 'Cross-validation evaluates how well a model generalizes to unseen data by training/testing on multiple data splits.');

-- ML Coding
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, starter_code, expected_output) VALUES
('Machine Learning Engineer', 'Statistics', 'Implement a simple linear regression from scratch (without sklearn) to find the best fit line for given data points.', 'linear regression,gradient descent,slope,intercept,loss,MSE,prediction', 'Hard', 'coding',
'def linear_regression(X, y, learning_rate=0.01, epochs=1000):\n    """\n    Train linear regression: y = m*x + b\n    Returns: (m, b) - slope and intercept\n    """\n    m, b = 0, 0\n    n = len(X)\n    \n    # Implement gradient descent here\n    \n    return m, b\n\nX = [1, 2, 3, 4, 5]\ny = [2, 4, 5, 4, 5]\nm, b = linear_regression(X, y)\nprint(f"Slope: {m:.2f}, Intercept: {b:.2f}")',
'Slope: 0.60, Intercept: 2.40');


-- ==================== CYBERSECURITY ANALYST ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('Cybersecurity Analyst', 'Networking', 'Explain the OSI model and its 7 layers.', 'OSI,physical,data link,network,transport,session,presentation,application,layer,protocol', 'Medium', 'text'),
('Cybersecurity Analyst', 'Ethical Hacking', 'What is SQL injection and how do you prevent it?', 'SQL injection,parameterized query,prepared statement,sanitize,input validation,ORM,escape', 'Medium', 'text'),
('Cybersecurity Analyst', 'Ethical Hacking', 'Explain cross-site scripting (XSS) attacks.', 'XSS,cross-site scripting,stored,reflected,DOM,input,sanitize,Content Security Policy,escape,cookie', 'Medium', 'text'),
('Cybersecurity Analyst', 'Cryptography', 'Explain symmetric vs asymmetric encryption with examples.', 'symmetric,asymmetric,AES,RSA,public key,private key,encryption,decryption,performance', 'Medium', 'text'),
('Cybersecurity Analyst', 'Incident Response', 'What are the phases of incident response?', 'preparation,identification,containment,eradication,recovery,lessons learned,NIST,incident response', 'Medium', 'text'),
('Cybersecurity Analyst', 'Ethical Hacking', 'What is a man-in-the-middle (MITM) attack?', 'MITM,man in the middle,intercept,eavesdrop,ARP spoofing,SSL stripping,certificate pinning', 'Medium', 'text');

-- Cybersecurity MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('Cybersecurity Analyst', 'Cryptography', 'Which protocol is used to encrypt data in transit on the web?', 'HTTPS,TLS,SSL,encryption,web', 'Easy', 'mcq',
 'HTTP', 'FTP', 'TLS/SSL (HTTPS)', 'SMTP', 'C',
 'TLS (Transport Layer Security), used in HTTPS, encrypts data between client and server, protecting against eavesdropping.'),

('Cybersecurity Analyst', 'Ethical Hacking', 'What type of attack involves flooding a server with traffic to make it unavailable?', 'DDoS,DoS,availability,flood,attack', 'Easy', 'mcq',
 'Phishing', 'SQL Injection', 'DDoS (Distributed Denial of Service)', 'Ransomware', 'C',
 'A DDoS attack overwhelms a server with traffic from multiple sources, making it unavailable to legitimate users.'),

('Cybersecurity Analyst', 'Cryptography', 'What is the purpose of salting a password before hashing?', 'salt,hash,password,rainbow table,brute force', 'Medium', 'mcq',
 'To make the password longer', 'To prevent rainbow table and duplicate-hash attacks', 'To encrypt the password', 'To make login faster', 'B',
 'A salt is a random value added to a password before hashing, preventing attackers from using precomputed rainbow table lookups.');


-- ==================== PRODUCT MANAGER ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('Product Manager', 'Product Strategy', 'How do you prioritize features in a product roadmap?', 'prioritization,RICE,MoSCoW,impact,effort,user value,business value,roadmap,stakeholder', 'Medium', 'text'),
('Product Manager', 'User Research', 'What is the difference between qualitative and quantitative user research?', 'qualitative,quantitative,interview,survey,analytics,NPS,usability test,data,insight', 'Easy', 'text'),
('Product Manager', 'Agile/Scrum', 'Explain the Scrum framework and its ceremonies.', 'scrum,sprint,planning,retrospective,review,daily standup,backlog,product owner,scrum master', 'Easy', 'text'),
('Product Manager', 'Product Strategy', 'How do you define success metrics for a new feature?', 'KPI,metric,success,DAU,MAU,conversion,retention,NPS,OKR,north star metric', 'Medium', 'text'),
('Product Manager', 'Market Analysis', 'What is a SWOT analysis and when do you use it?', 'SWOT,strength,weakness,opportunity,threat,strategic,competitive,analysis', 'Easy', 'text'),
('Product Manager', 'A/B Testing', 'Explain how you would design an A/B test for a new checkout flow.', 'A/B test,hypothesis,control,variant,statistical significance,conversion rate,sample size,experiment', 'Medium', 'text');

-- PM MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('Product Manager', 'Product Strategy', 'What does "MoSCoW" stand for in prioritization?', 'MoSCoW,prioritization,must,should,could,wont', 'Easy', 'mcq',
 'Must, Should, Can, Wait', 'Must have, Should have, Could have, Won''t have', 'Main, Secondary, Core, Wishlist', 'Mandatory, Optional, Scalable, Cut', 'B',
 'MoSCoW is a prioritization framework: Must have (critical), Should have (important), Could have (nice to have), Won''t have (not now).'),

('Product Manager', 'Agile/Scrum', 'What is the typical length of a Scrum sprint?', 'sprint,scrum,duration,agile', 'Easy', 'mcq',
 '1 day', '1–4 weeks (typically 2 weeks)', '2–6 months', '1 year', 'B',
 'Scrum sprints are typically 1–4 weeks long. Two weeks is most common, giving teams frequent delivery cycles without too much overhead.'),

('Product Manager', 'A/B Testing', 'What is the minimum requirement before declaring an A/B test a winner?', 'statistical significance,A/B test,sample size,confidence', 'Medium', 'mcq',
 'Running it for 1 day', 'Reaching statistical significance (usually 95% confidence)', 'Getting 100 users', 'When variant outperforms control by any amount', 'B',
 'A test must reach statistical significance (typically 95% confidence) with sufficient sample size before results can be trusted as non-random.');


-- ==================== UI/UX DESIGNER ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('UI/UX Designer', 'User Research', 'What is the difference between UX and UI design?', 'UX,UI,user experience,user interface,wireframe,prototype,visual,usability,interaction', 'Easy', 'text'),
('UI/UX Designer', 'Wireframing', 'Explain the difference between a wireframe, mockup, and prototype.', 'wireframe,mockup,prototype,fidelity,low-fi,high-fi,interactive,static,design process', 'Easy', 'text'),
('UI/UX Designer', 'Usability Testing', 'How do you conduct a usability test?', 'usability test,participant,task,think aloud,observation,note taking,pain point,iteration', 'Medium', 'text'),
('UI/UX Designer', 'Design Systems', 'What is a design system and why is it important?', 'design system,component library,style guide,consistency,tokens,Figma,reusable,collaboration', 'Medium', 'text'),
('UI/UX Designer', 'Accessibility', 'What are the WCAG guidelines and why do they matter?', 'WCAG,accessibility,color contrast,screen reader,alt text,keyboard navigation,ARIA,disability', 'Medium', 'text');

-- UX MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('UI/UX Designer', 'Accessibility', 'What is the minimum color contrast ratio recommended by WCAG AA for normal text?', 'WCAG,color contrast,accessibility,ratio', 'Medium', 'mcq',
 '2:1', '3:1', '4.5:1', '7:1', 'C',
 'WCAG AA requires a minimum contrast ratio of 4.5:1 for normal text. Large text (18pt+) requires only 3:1.'),

('UI/UX Designer', 'Design Systems', 'Which design tool is most widely used for collaborative UI/UX design?', 'Figma,design tool,collaboration,prototyping', 'Easy', 'mcq',
 'Photoshop', 'Figma', 'Paint', 'Excel', 'B',
 'Figma is the industry-leading collaborative design tool, offering real-time collaboration, prototyping, and design system management.');


-- ==================== QA ENGINEER ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('QA Engineer', 'Manual Testing', 'What is the difference between black-box and white-box testing?', 'black-box,white-box,internal,external,code,functionality,knowledge,test case', 'Easy', 'text'),
('QA Engineer', 'Automation Testing', 'What is Selenium and how does it work?', 'Selenium,WebDriver,automation,browser,element,locator,xpath,CSS selector,script', 'Medium', 'text'),
('QA Engineer', 'Test Planning', 'What is a test plan and what does it include?', 'test plan,scope,objective,test cases,test environment,schedule,resources,entry criteria,exit criteria', 'Medium', 'text'),
('QA Engineer', 'API Testing', 'How do you test a REST API manually? What tools do you use?', 'Postman,REST,API testing,request,response,status code,assertion,auth,headers,body', 'Medium', 'text'),
('QA Engineer', 'Performance Testing', 'What is load testing and what tool is commonly used?', 'load testing,JMeter,Locust,concurrent users,response time,throughput,bottleneck,stress test', 'Medium', 'text');

-- QA MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('QA Engineer', 'Manual Testing', 'What is regression testing?', 'regression testing,re-test,bug fix,new feature,existing functionality', 'Easy', 'mcq',
 'Testing only new features', 'Re-testing to ensure existing functionality still works after changes', 'Testing on multiple browsers', 'Testing performance under load', 'B',
 'Regression testing verifies that new code changes haven''t broken previously working functionality.'),

('QA Engineer', 'Automation Testing', 'Which locator strategy is generally preferred in Selenium for reliable element selection?', 'Selenium,locator,xpath,CSS,ID,automation', 'Medium', 'mcq',
 'XPath (absolute)', 'ID or CSS Selector', 'Class Name', 'Tag Name', 'B',
 'ID is the most reliable locator (unique per page). CSS selectors are faster and more readable than absolute XPaths.');


-- ==================== BUSINESS ANALYST ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('Business Analyst', 'Requirements Gathering', 'What techniques do you use to gather requirements from stakeholders?', 'interview,workshop,survey,observation,JAD,use case,user story,stakeholder,elicitation', 'Medium', 'text'),
('Business Analyst', 'Process Modeling', 'What is a BPMN diagram and when is it used?', 'BPMN,business process,diagram,flow,swimlane,event,gateway,task,modeling,notation', 'Medium', 'text'),
('Business Analyst', 'Documentation', 'What is a Business Requirements Document (BRD)?', 'BRD,business requirements,document,scope,functional,non-functional,stakeholder,sign-off', 'Easy', 'text'),
('Business Analyst', 'Agile', 'How do you write a good user story?', 'user story,as a,I want,so that,acceptance criteria,INVEST,epic,sprint,backlog', 'Easy', 'text'),
('Business Analyst', 'SQL', 'Write a query to find duplicate records in a table.', 'SQL,duplicate,GROUP BY,HAVING,COUNT,query,find', 'Medium', 'text');

-- Business Analyst MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('Business Analyst', 'Requirements Gathering', 'What does a Use Case describe?', 'use case,actor,system,interaction,requirement', 'Easy', 'mcq',
 'Database structure', 'How an actor interacts with a system to achieve a goal', 'The visual design of the system', 'Server infrastructure', 'B',
 'A Use Case describes how a user (actor) interacts with a system to accomplish a specific goal, capturing functional requirements.'),

('Business Analyst', 'Agile', 'In a user story "As a [user], I want [feature] so that [benefit]", what does "so that" represent?', 'user story,benefit,value,business reason', 'Easy', 'mcq',
 'Technical implementation', 'The business value or reason behind the feature', 'The acceptance criteria', 'The sprint goal', 'B',
 'The "so that" part of a user story captures the business value — why the user needs this feature and what benefit they gain.');

-- Business Analyst Coding (SQL-focused)
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, starter_code, expected_output) VALUES
('Business Analyst', 'SQL', 'Write a SQL query to find all employees who earn more than the average salary in their department.', 'SQL,subquery,AVG,salary,department,correlated,employee', 'Medium', 'coding',
'-- Table: employees(emp_id, name, department, salary)\n-- Find employees earning above their department average\n\nSELECT \n    -- your query here\nFROM employees e\nWHERE \n    -- your condition here\n\n-- Expected result: list of employees above dept average',
'SELECT e.name, e.department, e.salary\nFROM employees e\nWHERE e.salary > (\n    SELECT AVG(salary)\n    FROM employees\n    WHERE department = e.department\n);');


-- ==================== CLOUD ARCHITECT ====================
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type) VALUES
('Cloud Architect', 'AWS/GCP/Azure', 'Explain the shared responsibility model in cloud computing.', 'shared responsibility,cloud provider,customer,security,infrastructure,data,patching,compliance', 'Medium', 'text'),
('Cloud Architect', 'Microservices', 'How would you design a microservices architecture for an e-commerce platform?', 'microservices,API gateway,service mesh,database per service,event-driven,Kafka,Docker,Kubernetes', 'Hard', 'text'),
('Cloud Architect', 'Security', 'What is the principle of least privilege in cloud security?', 'least privilege,IAM,role,permission,access control,policy,zero trust,security', 'Medium', 'text'),
('Cloud Architect', 'Disaster Recovery', 'Explain RTO and RPO in disaster recovery planning.', 'RTO,RPO,recovery time objective,recovery point objective,backup,failover,availability,SLA', 'Medium', 'text'),
('Cloud Architect', 'Cost Optimization', 'What strategies do you use to optimize cloud costs?', 'reserved instances,spot instances,right-sizing,auto-scaling,tagging,cost explorer,budget alert,idle resources', 'Medium', 'text');

-- Cloud MCQs
INSERT INTO questions (role, topic, question_text, keywords, difficulty, question_type, option_a, option_b, option_c, option_d, correct_option, explanation) VALUES
('Cloud Architect', 'AWS/GCP/Azure', 'What is the difference between vertical and horizontal scaling?', 'scaling,vertical,horizontal,scale up,scale out', 'Easy', 'mcq',
 'They are the same thing', 'Vertical: add more servers; Horizontal: upgrade existing server', 'Vertical: upgrade existing server; Horizontal: add more servers', 'Vertical is for databases only', 'C',
 'Vertical scaling (scale up) means upgrading the existing server (more CPU/RAM). Horizontal scaling (scale out) means adding more servers to distribute load.'),

('Cloud Architect', 'Security', 'What does IAM stand for in cloud computing?', 'IAM,identity,access,management,cloud,security', 'Easy', 'mcq',
 'Internet Access Management', 'Identity and Access Management', 'Infrastructure and Architecture Management', 'Integrated Application Module', 'B',
 'IAM (Identity and Access Management) controls who can access cloud resources and what actions they can perform.');

