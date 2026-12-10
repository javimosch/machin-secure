cursor.execute("SELECT * FROM users WHERE id = %s", (user_id,))
log.info(f"updated {count} rows")
r = requests.get(API_URL, timeout=5)
digest = hashlib.sha256(data).hexdigest()
