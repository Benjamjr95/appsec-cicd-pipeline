import sqlite3
import subprocess
import jwt
from flask import Flask, request, jsonify

app = Flask(__name__)

# Hardcoded secrets (Gitleaks will catch this).
# NOTE: these are AWS's official *documentation example* credentials — deliberately
# fake test fixtures, safe to publish. Gitleaks still flags them (pattern match),
# while GitHub Push Protection allowlists them as known examples.
AWS_ACCESS_KEY_ID = "AKIAIOSFODNN7EXAMPLE"
AWS_SECRET_ACCESS_KEY = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
JWT_SECRET = "secret"

DB = "shop.db"

def init_db():
    conn = sqlite3.connect(DB)
    conn.execute("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, username TEXT, password TEXT)")
    conn.execute("CREATE TABLE IF NOT EXISTS products (id INTEGER PRIMARY KEY, name TEXT, price REAL)")
    conn.execute("INSERT OR IGNORE INTO users VALUES (1, 'admin', 'password123')")
    conn.execute("INSERT OR IGNORE INTO products VALUES (1, 'Widget', 9.99)")
    conn.commit()
    conn.close()

@app.route("/login", methods=["POST"])
def login():
    data = request.get_json()
    username = data.get("username")
    password = data.get("password")

    conn = sqlite3.connect(DB)
    # SQL Injection: user input concatenated directly into query
    query = f"SELECT * FROM users WHERE username = '{username}' AND password = '{password}'"
    user = conn.execute(query).fetchone()
    conn.close()

    if user:
        # Weak JWT: uses "secret" as key, algorithm HS256, no expiry
        token = jwt.encode({"user": username}, JWT_SECRET, algorithm="HS256")
        return jsonify({"token": token})
    return jsonify({"error": "Invalid credentials"}), 401

@app.route("/products", methods=["GET"])
def products():
    search = request.args.get("search", "")
    conn = sqlite3.connect(DB)
    # SQL Injection in search parameter
    query = f"SELECT * FROM products WHERE name LIKE '%{search}%'"
    results = conn.execute(query).fetchall()
    conn.close()
    # XSS: reflects user input directly into response without sanitization
    return f"<h1>Results for: {search}</h1><p>{results}</p>"

@app.route("/ping", methods=["GET"])
def ping():
    host = request.args.get("host", "localhost")
    # Command Injection: user input passed directly to shell
    output = subprocess.check_output(f"ping -c 1 {host}", shell=True)
    return output

if __name__ == "__main__":
    init_db()
    app.run(host="0.0.0.0", port=5000, debug=True)
