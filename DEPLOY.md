# 🚀 Deployment Guide — AI Interview Prep Platform

---

## OPTION 1 — Run Locally (Your Computer) — Already Working

If you've been running it with `python app.py`, you're done for local use.
The steps below are for putting it **on the internet** so anyone can access it.

---

## OPTION 2 — Deploy to Railway (Easiest — Recommended for Beginners)

**Railway** is the easiest option. Free tier available. No credit card needed to start.

### Step 1: Push your project to GitHub
1. Go to github.com → Sign up / log in → New Repository → name it `interview-platform`
2. Install Git if you don't have it: git-scm.com/downloads
3. Open terminal in your project folder:
```bash
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/interview-platform.git
git push -u origin main
```

### Step 2: Set up Railway
1. Go to railway.app → Sign up with GitHub
2. Click "New Project" → "Deploy from GitHub repo" → select your repo
3. Railway will auto-detect Python/Flask

### Step 3: Add MySQL database on Railway
1. In your Railway project → click "+" → "Database" → "MySQL"
2. Railway creates a MySQL database. Click it → "Variables" tab
3. Copy `MYSQL_URL` or note `MYSQLHOST`, `MYSQLUSER`, `MYSQLPASSWORD`, `MYSQLDATABASE`

### Step 4: Set environment variables in Railway
In your app service → "Variables" tab → add:
```
SECRET_KEY = any_random_long_string_here
DB_HOST = (from railway MySQL MYSQLHOST)
DB_USER = (from railway MySQL MYSQLUSER)
DB_PASSWORD = (from railway MySQL MYSQLPASSWORD)
DB_NAME = (from railway MySQL MYSQLDATABASE)
```

### Step 5: Load the database schema
Railway doesn't auto-run your SQL file. Use a MySQL GUI:
1. Download TablePlus (free) or DBeaver (free)
2. Connect using Railway's MySQL credentials
3. Open your `database.sql` file and run it

### Step 6: Set the start command
In Railway → your app service → Settings → "Start Command":
```
gunicorn app:app --bind 0.0.0.0:$PORT
```

### Step 7: Deploy
Railway auto-deploys on every GitHub push. Click "Deploy" if it hasn't started.
Your app gets a URL like: `https://your-app.railway.app` 🎉

---

## OPTION 3 — Deploy to Render (Free Tier, No Credit Card)

### Step 1: Push to GitHub (same as Railway Step 1)

### Step 2: Create a Web Service on Render
1. Go to render.com → Sign up with GitHub
2. "New" → "Web Service" → Connect your GitHub repo
3. Settings:
   - **Environment**: Python 3
   - **Build Command**: `pip install -r requirements.txt`
   - **Start Command**: `gunicorn app:app`

### Step 3: Add MySQL Database
Render's free tier doesn't include MySQL. Options:
- Use **PlanetScale** (free MySQL in the cloud): planetscale.com
- Use **Clever Cloud** (free MySQL): clever-cloud.com
- Use **Aiven** (free 30-day MySQL trial): aiven.io

Sign up for one, create a MySQL database, get the host/user/password/dbname.

### Step 4: Set Environment Variables in Render
In your Render service → "Environment" tab:
```
SECRET_KEY = your_secret_key
DB_HOST = your_db_host
DB_USER = your_db_user
DB_PASSWORD = your_db_password
DB_NAME = interview_platform
```

### Step 5: Run the SQL schema
Using TablePlus or DBeaver, connect to your cloud MySQL and run `database.sql`.

### Step 6: Deploy
Render auto-deploys. Your app gets a URL like: `https://your-app.onrender.com`

⚠️ Note: Render free tier sleeps after 15 minutes of inactivity (cold start ~30s).

---

## OPTION 4 — Deploy to a VPS (DigitalOcean / Linode / Vultr)

Use this if you want full control. Costs ~$5/month.

### Step 1: Get a server
1. Go to digitalocean.com → "Create Droplet" → Ubuntu 22.04 → $6/month plan
2. Or linode.com / vultr.com (similar pricing)
3. Note your server's IP address

### Step 2: Connect to your server
```bash
ssh root@YOUR_SERVER_IP
```

### Step 3: Install everything on the server
```bash
# Update system
apt update && apt upgrade -y

# Install Python, pip, MySQL, nginx
apt install python3 python3-pip python3-venv mysql-server nginx -y

# Secure MySQL
mysql_secure_installation
# Set a root password, say yes to everything
```

### Step 4: Upload your project
From your local machine:
```bash
scp -r /path/to/interview_platform root@YOUR_SERVER_IP:/var/www/
```
Or use git:
```bash
# On server:
cd /var/www
git clone https://github.com/YOUR_USERNAME/interview-platform.git interview_platform
```

### Step 5: Set up Python environment
```bash
cd /var/www/interview_platform
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### Step 6: Set up the database
```bash
mysql -u root -p
```
Inside MySQL:
```sql
CREATE DATABASE interview_platform;
EXIT;
```
Then:
```bash
mysql -u root -p interview_platform < database.sql
```

### Step 7: Create .env file
```bash
nano /var/www/interview_platform/.env
```
Add:
```
SECRET_KEY=your_long_random_secret_key
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=interview_platform
```

### Step 8: Test it runs
```bash
cd /var/www/interview_platform
source venv/bin/activate
python app.py
# Should say Running on http://0.0.0.0:5000
# Ctrl+C to stop
```

### Step 9: Set up Gunicorn as a service
```bash
nano /etc/systemd/system/interviewapp.service
```
Paste:
```
[Unit]
Description=Interview Platform Flask App
After=network.target

[Service]
User=root
WorkingDirectory=/var/www/interview_platform
Environment="PATH=/var/www/interview_platform/venv/bin"
ExecStart=/var/www/interview_platform/venv/bin/gunicorn app:app --bind 127.0.0.1:5000 --workers 2

[Install]
WantedBy=multi-user.target
```
Start it:
```bash
systemctl daemon-reload
systemctl start interviewapp
systemctl enable interviewapp
systemctl status interviewapp  # Should show "active (running)"
```

### Step 10: Set up Nginx (reverse proxy)
```bash
nano /etc/nginx/sites-available/interviewapp
```
Paste:
```nginx
server {
    listen 80;
    server_name YOUR_SERVER_IP;  # Or your domain name

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /static {
        alias /var/www/interview_platform/static;
    }
}
```
Enable it:
```bash
ln -s /etc/nginx/sites-available/interviewapp /etc/nginx/sites-enabled/
nginx -t
systemctl restart nginx
```
Now visit `http://YOUR_SERVER_IP` in your browser. 🎉

### Step 11 (Optional): Add a free domain + HTTPS
1. Get a free domain from freenom.com or buy one at namecheap.com (~$10/year)
2. Point the domain's A record to your server IP
3. Install SSL certificate (free):
```bash
apt install certbot python3-certbot-nginx -y
certbot --nginx -d yourdomain.com
```
Your app now runs at `https://yourdomain.com` with a green padlock.

---

## Files Checklist Before Deploying

```
interview_platform/
├── app.py               ✅ Main application
├── db_config.py         ✅ Database config (reads from .env)
├── database.sql         ✅ Database schema + all questions
├── requirements.txt     ✅ Python packages including gunicorn
├── .env                 ✅ Create this (NOT committed to git)
├── .env.example         ✅ Template for .env
├── modules/
│   ├── nlp_evaluator.py
│   ├── resume_parser.py
│   └── skill_gap_engine.py
├── templates/           ✅ All HTML files
├── static/              ✅ CSS and JS
└── uploads/             ✅ Auto-created
```

---

## Common Errors & Fixes

| Error | Fix |
|-------|-----|
| `mysql.connector.errors.InterfaceError` | Check DB_HOST, DB_USER, DB_PASSWORD in .env |
| `ModuleNotFoundError: No module named 'flask'` | Run `pip install -r requirements.txt` |
| `502 Bad Gateway` (nginx) | Run `systemctl status interviewapp` to see error |
| `gunicorn: command not found` | Use full path: `/path/to/venv/bin/gunicorn` |
| Port 5000 already in use | Run `lsof -i :5000` and kill the process |
| `Access denied for user` (MySQL) | Re-check your MySQL password in `.env` |

---

## 🔐 Security Checklist for Production

- [ ] Change `SECRET_KEY` in `.env` to a long random string
- [ ] Set `debug=False` in app.py (or use gunicorn — it ignores debug mode)
- [ ] Add `.env` to `.gitignore` so secrets aren't uploaded to GitHub
- [ ] Use a non-root MySQL user for the app
- [ ] Enable HTTPS (Step 11 of VPS option)
- [ ] Set up regular database backups

---

*Recommended for beginners: Railway (Option 2). It's the fastest to get live.*
