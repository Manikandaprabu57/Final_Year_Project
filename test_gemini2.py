import json
import requests
import re

with open('lib/api_key.dart', 'r') as f:
    key_match = re.search(r'"(AIza.+?)"', f.read())
    key = key_match.group(1) if key_match else "INVALID"

url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key={key}"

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

response = requests.post(url, json=payload)
print("STATUS:", response.status_code)
print("RESPONSE:", response.text)
