import urllib.request
import json
import os
import subprocess

try:
    print("Fetching latest Tesseract-OCR release from UB-Mannheim GitHub...")
    repo_url = "https://api.github.com/repos/UB-Mannheim/tesseract/releases/latest"
    req = urllib.request.Request(repo_url, headers={'User-Agent': 'Mozilla/5.0'})
    
    with urllib.request.urlopen(req) as response:
        data = json.loads(response.read())
        assets = data.get("assets", [])
        
        for asset in assets:
            if asset["name"].endswith(".exe"):
                download_url = asset["browser_download_url"]
                installer_name = "tesseract_installer.exe"
                print(f"Found installer: {asset['name']}")
                print(f"Downloading {download_url}...")
                
                urllib.request.urlretrieve(download_url, installer_name)
                print("Download complete.")
                
                print("Installing Tesseract-OCR silently...")
                # Run the installer silently
                subprocess.run([installer_name, "/SILENT"], check=True)
                print("Installation finished.")
                break
except Exception as e:
    print(f"Error occurred: {e}")
