import os
import cv2
import csv
import easyocr

def process_iam_images_easyocr(input_dir, output_csv, output_dir, max_images=-1):
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)
        
    valid_extensions = {".png", ".jpg", ".jpeg"}
    processed_count = 0
    
    print("Initializing EasyOCR reader (this may take a moment to load weights)...")
    reader = easyocr.Reader(['en'], gpu=False) # Use CPU to avoid CUDA dependency issues
    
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
                
                img_cv = cv2.imread(filepath)
                if img_cv is None:
                    continue
                
                h, w = img_cv.shape[:2]
                split_point = int(h * 0.35)
                top_printed = img_cv[:split_point, :]
                bottom_handwritten = img_cv[split_point:, :]
                
                # Extract text using EasyOCR on the top printed half
                results = reader.readtext(top_printed, detail=0, paragraph=True)
                extracted_text = " ".join(results).strip()
                
                if not extracted_text or len(extracted_text) < 5:
                    print(f"Skipping {file}: Could not extract label.")
                    continue
                    
                out_filename = f"crop_{file}"
                out_filepath = os.path.join(output_dir, out_filename)
                
                cv2.imwrite(out_filepath, bottom_handwritten)
                
                writer.writerow([out_filename, extracted_text])
                processed_count += 1
                print(f"[{processed_count}] Processed {file} -> Label: {extracted_text[:60]}...")

if __name__ == "__main__":
    print("Starting offline IAM dataset processing with EasyOCR...")
    # Extract just 1000 images for a solid prototype training pool
    process_iam_images_easyocr("IAM dataset/data", "iam_easyocr_labels.csv", "iam_cropped_images", max_images=1000)
    print("Processing complete.")
