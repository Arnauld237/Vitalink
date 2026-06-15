# PostgreSQL — Configuration et commandes pour VitaLink

## 1. Installation PostgreSQL

### Windows
- Télécharger depuis https://www.postgresql.org/download/windows/
- Cocher **pgAdmin 4** pendant l'installation
- Noter le mot de passe du superutilisateur `postgres`

### Linux (Ubuntu/Debian)
```bash
sudo apt update
sudo apt install postgresql postgresql-client libpq-dev
sudo systemctl start postgresql
sudo systemctl enable postgresql
```

### macOS
```bash
brew install postgresql@16
brew services start postgresql@16
```

---

## 2. Créer la base de données VitaLink

```sql
-- Connexion en tant que superutilisateur
psql -U postgres

-- Créer la base
CREATE DATABASE vitalink;

-- Créer un utilisateur dédié (optionnel)
CREATE USER vitalink_user WITH PASSWORD 'mot_de_passe';

-- Donner les droits
GRANT ALL PRIVILEGES ON DATABASE vitalink TO vitalink_user;

-- Quitter
\q
```

---

## 3. Configurer le `.env`

```env
DB_ENGINE=postgresql
DB_NAME=vitalink
DB_USER=postgres
DB_PASSWORD=postgres
DB_HOST=localhost
DB_PORT=5432
```

> **Important :** `settings.py` lit ces variables via `python-decouple`.
> Si `DB_ENGINE` n'est pas `postgresql`, Django utilise SQLite par défaut.

---

## 4. Installer le pilote PostgreSQL

```bash
pip install psycopg2-binary
```

Ajouter au `requirements.txt` :
```
psycopg2-binary>=2.9,<3.0
```

---

## 5. Commandes Django — Migrations

```bash
# Appliquer toutes les migrations
python manage.py migrate

# Créer une migration après modification d'un modèle
python manage.py makemigrations

# Voir le SQL brut d'une migration
python manage.py sqlmigrate <app> <migration_id>
# Exemple : python manage.py sqlmigrate accounts 0001

# Lister toutes les migrations (X = appliquée, " " = en attente)
python manage.py showmigrations

# Revenir en arrière (annuler une migration)
python manage.py migrate <app> <migration_précédente>
# Exemple : python manage.py migrate accounts 0001

# Réinitialiser une app (supprimer et recréer)
python manage.py migrate <app> zero
python manage.py migrate <app>
```

---

## 6. Commandes psql utiles

```bash
# Se connecter
psql -U postgres -d vitalink

# Lister les tables
\dt

# Voir le schéma d'une table
\d <nom_table>

# Lister les bases
\l

# Se connecter à une base
\c vitalink

# Exécuter un fichier SQL
\i /chemin/vers/fichier.sql

# Exporter la base
pg_dump -U postgres vitalink > vitalink_backup.sql

# Importer une base
psql -U postgres -d vitalink < vitalink_backup.sql

# Quitter
\q
```

---

## 7. Résoudre les erreurs courantes

### `FATAL: role "postgres" does not exist`
```bash
# Créer le superutilisateur par défaut
createuser -s postgres
```

### `FATAL: database "vitalink" does not exist`
```bash
createdb -U postgres vitalink
```

### `could not connect to server: Connection refused`
```bash
# Démarrer le service
sudo systemctl start postgresql   # Linux
brew services start postgresql    # macOS
```

### `psycopg2.errors.UndefinedTable` après un migrate
```bash
# Forcer la recréation des migrations
python manage.py migrate <app> zero
python manage.py migrate <app>
```

### Erreur de mot de passe
Modifier le mot de passe PostgreSQL :
```bash
psql -U postgres
ALTER USER postgres WITH PASSWORD 'nouveau_mot_de_passe';
```

---

## 8. Workflow typique

```bash
# 1. Installer PostgreSQL + psycopg2-binary
# 2. Configurer .env avec DB_ENGINE=postgresql
# 3. Créer la base : createdb -U postgres vitalink
# 4. python manage.py migrate
# 5. python manage.py createsuperuser
# 6. python manage.py runserver
```

---

## 9. Reset complet de la base (développement uniquement)

```bash
# Supprimer et recréer la base
psql -U postgres -c "DROP DATABASE vitalink;"
psql -U postgres -c "CREATE DATABASE vitalink;"

# Tout réappliquer
python manage.py migrate
```
