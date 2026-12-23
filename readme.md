## Prerequisites

Install these before starting (Windows instructions):
1. **Python 3.11** — <https://www.python.org/downloads/>
   ✅ tick **"Add python.exe to PATH"** during install.
2. **MySQL 8.0+** — <https://dev.mysql.com/downloads/installer/>
   Install **MySQL Server** and set a root password (remember it).
3. **MySQL Workbench** — bundled in the MySQL Installer (used to run the SQL scripts).
4. **Git** — <https://git-scm.com/download/win>

## Setup

### 1. Clone the repository, or download it

```powershell
git clone https://github.com/KurohigeLebronJameson/DBT-NO-SCRAPING-PLSE.git
```


### 2. Go to the directory, and create a virtual environment
```powershell
cd <Insert-Directory-Here>
python -m venv venv
venv\Scripts\activate
```

### 3. Install dependencies
```powershell
python -m pip install --upgrade pip
pip install -r requirements.txt
```

### 4. Configure the environment
```powershell
copy .env.example .env
```

inside .env (copy this, then in your MySQL credentials)
```env
SECRET_KEY=replace-with-any-long-random-string
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1

DB_NAME=nexussis_sql
DB_USER=root
DB_PASSWORD=your_mysql_root_password
DB_HOST=127.0.0.1
DB_PORT=3306
```

PLEASE SAVE IT AS .env

### 5. Create the database (MySQL Workbench)
1. DDL
2. DML Insert
3. DML Update
4. DML Delete

### 6. Run the server
```powershell
python manage.py runserver
```

### 7. Open
Open  http://127.0.0.1:8000/