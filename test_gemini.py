import json
import urllib.request
import re

with open('lib/api_key.dart', 'r') as f:
    key_match = re.search(r'"(AIza.+?)"', f.read())
    key = key_match.group(1) if key_match else "INVALID"

url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key={key}"
headers = {"Content-Type": "application/json"}

# Base64 for a 1x1 jpeg
b64_img = "/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAP//////////////////////////////////////////////////////////////////////////////////////wgALCAABAAEBAREA/8QAFBABAAAAAAAAAAAAAAAAAAAAAP/aAAgBAQABPxA="

payload = {
    "contents": [{
        "parts": [
            {"text": "What is this image?"},
            {
                "inline_data": {
                    "mime_type": "image/jpeg",
                    "data": b64_img
                }
            }
        ]
    }]
}

try:
    req = urllib.request.Request(url, method="POST", headers=headers, data=json.dumps(payload).encode('utf-8'))
    with urllib.request.urlopen(req) as response:
        print("SUCCESS:", response.read().decode('utf-8'))
except urllib.error.HTTPError as e:
    print("HTTP ERROR:", e.code)
    print("REASON:", e.read().decode('utf-8'))
except Exception as e:
    print("OTHER ERROR:", str(e))
