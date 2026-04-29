import os
from dotenv import load_dotenv
from supabase import create_client

load_dotenv()
url = os.environ.get("SUPABASE_URL")
key = os.environ.get("SUPABASE_KEY")

supabase = create_client(url, key)

email = "testinsert@example.com" # Replace with a real email you registered
password = "Password123!" # Replace with real password

try:
    print("Attempting login...")
    res = supabase.auth.sign_in_with_password({"email": email, "password": password})
    print("Login successful:", res.user.id)
except Exception as e:
    print("Login error:", str(e))
