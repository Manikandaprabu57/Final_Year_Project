import urllib.request
import re
import json

with open('lib/api_key.dart', 'r') as f:
    key_match = re.search(r'"(AIza.+?)"', f.read())
    key = key_match.group(1) if key_match else ""

url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key={key}"
b64_img = "/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAP//////////////////////////////////////////////////////////////////////////////////////wgALCAABAAEBAREA/8QAFBABAAAAAAAAAAAAAAAAAAAAAP/aAAgBAQABPxA="

payload = {"contents": [{"parts": [{"text": "text"}, {"inlineData": {"mimeType": "image/jpeg", "data": b64_img}}]}]}

req = urllib.request.Request(url, method="POST", headers={"Content-Type": "application/json"}, data=json.dumps(payload).encode('utf-8'))
try:
    print(urllib.request.urlopen(req).read().decode())
except urllib.error.HTTPError as e:
    print("CAMEL_CASE_ERROR:", e.read().decode())

payload2 = {"contents": [{"parts": [{"text": "text"}, {"inline_data": {"mime_type": "image/jpeg", "data": b64_img}}]}]}
req2 = urllib.request.Request(url, method="POST", headers={"Content-Type": "application/json"}, data=json.dumps(payload2).encode('utf-8'))
try:
    print(urllib.request.urlopen(req2).read().decode())
except urllib.error.HTTPError as e:
    print("SNAKE_CASE_ERROR:", e.read().decode())
