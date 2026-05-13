import urllib.request
import json
import urllib.error
import urllib.parse
import sys

key = 'AIzaSyBmQSkITW4BarqZKvZYSSTDpeD2ftwJmdc'
url = f'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key={key}'

payload = {
    'contents': [{'parts': [{'text': 'hi'}]}]
}

req = urllib.request.Request(
    url, 
    method='POST', 
    headers={'Content-Type': 'application/json'}, 
    data=json.dumps(payload).encode()
)

try:
    with urllib.request.urlopen(req) as response:
        print('SUCCESS:', response.read().decode())
except urllib.error.HTTPError as e:
    print('ERROR CODE:', e.code)
    print('ERROR BODY:', e.read().decode())
except Exception as e:
    print('OTHER ERROR:', e)
