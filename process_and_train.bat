@echo off
title Smart OCR Data Pipeline
echo ========================================================
echo   Smart OCR: Automated IAM Dataset Processing Pipeline
echo ========================================================
echo.
echo Step 1/2: Extracting labels and cropping handwriting...
echo           (This uses EasyOCR on CPU and will take ~24 hours for 10,000+ images)
echo.
python extract_iam_easyocr.py

echo.
echo ========================================================
echo Step 2/2: Training the CRNN Handwriting Model...
echo           (Using the generated iam_easyocr_labels.csv)
echo ========================================================
echo.
python train_ocr.py

echo.
echo ========================================================
echo   Pipeline Complete! 
echo   Your new ocr_model.keras is ready for Flutter!
echo ========================================================
pause
