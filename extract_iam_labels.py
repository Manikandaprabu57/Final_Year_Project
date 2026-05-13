import os
import cv2
import csv
import google.generativeai as genai
from PIL import Image
import time

# Initialize Gemini
# Make sure to set your API key in the environment before running:
# set GEMINI_API_KEY=your_key_here
genai.configure(api_key=os.environ.get("GEMINI_API_KEY"))

def extract_label_with_gemini(image_path):
    try:
        model = genai.GenerativeModel('gemini-2.5-flash')
        img = Image.open(image_path)
        
        # We only care about the printed part at the top
        width, height = img.size
        # Crop the top 35% where the printed prompt is
        top_crop = img.crop((0, 0, width, int(height * 0.35)))
        
        prompt = "Extract *only* the printed English text visible in this image. Do not include any handwritten text, line breaks, or conversational filler. Just the exact printed sentence."
        response = model.generate_content([prompt, top_crop])
        
        text = response.text.strip().replace('\n', ' ')
        return text
    except Exception as e:
        print(f"Gemini error on {image_path}: {e}")
        return ""

def process_iam_images(input_dir, output_csv, output_dir, max_images=-1):
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)
        
    valid_extensions = {".png", ".jpg", ".jpeg"}
    processed_count = 0
    
    with open(output_csv, 'w', newline='', encoding='utf-8') as f:
        writer = csv.writer(f)
        writer.writerow(['FILENAME', 'IDENTITY'])
        
        for root, _, files in os.walk(input_dir):
            for file in files:
                if max_images > 0 and processed_count >= max_images:
                    return

                ext = os.path.splitext(file)[1].lower()
                if ext not in valid_extensions:
                    continue
                    
                filepath = os.path.join(root, file)
                
                # 1. Read and crop the handwritten bottom half using CV2
                img_cv = cv2.imread(filepath)
                if img_cv is None:
                    continue
                
                h, w = img_cv.shape[:2]
                split_point = int(h * 0.35)
                bottom_handwritten = img_cv[split_point:, :]
                
                # 2. Extract label using Gemini on the top half
                extracted_text = extract_label_with_gemini(filepath)
                
                if not extracted_text or len(extracted_text) < 5:
                    print(f"Skipping {file}: Could not extract label.")
                    continue
                    
                # 3. Save the handwritten portion
                out_filename = f"crop_{file}"
                out_filepath = os.path.join(output_dir, out_filename)
                
                cv2.imwrite(out_filepath, bottom_handwritten)
                
                # 4. Write mapping
                writer.writerow([out_filename, extracted_text])
                processed_count += 1
                print(f"[{processed_count}] Processed {file} -> Label: {extracted_text[:40]}...")
                
                # Sleep briefly to avoid Gemini rate limits
                time.sleep(5)

if __name__ == "__main__":
    if not os.environ.get("GEMINI_API_KEY"):
        print("ERROR: Please set GEMINI_API_KEY environment variable.")
        exit(1)
        
    print(f"Starting IAM dataset processing with Gemini...")
    # Processing 20 samples for the prototype to avoid taking hours and hitting rate limits
    process_iam_images("IAM dataset/data", "iam_gemini_labels.csv", "iam_cropped_images", max_images=20)
    print("Processing complete. Generated 20 pseudo-labels.")
