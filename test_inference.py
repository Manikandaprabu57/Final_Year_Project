import numpy as np
import tensorflow as tf
from PIL import Image

# 1. Load the TFLite model
interpreter = tf.lite.Interpreter(model_path="assets/models/ocr_model.tflite")
interpreter.allocate_tensors()

input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

# 2. Preprocess an image exactly like Dart does
def preprocess_image(img_path):
    img = Image.open(img_path).convert('L') # Grayscale
    img = img.resize((256, 64))
    
    # Dart math: (0.2989 * r + 0.5870 * g + 0.1140 * b) / 255.0
    # PIL 'L' mode already does a similar luma transform.
    img_array = np.array(img, dtype=np.float32) / 255.0
    
    # Reshape and transpose to match [1, 256, 64, 1]
    # In python training we did: img = tf.transpose(img, perm=[1, 0, 2])
    # img is (64, 256) initially. Transpose to (256, 64)
    img_array = img_array.T 
    img_array = np.expand_dims(img_array, axis=-1)
    img_array = np.expand_dims(img_array, axis=0) # Batch
    return img_array

# Vocab
vocab = ['[UNK]', ' ', "'", '-', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z']

def decode_ctc(output):
    decoded_text = ""
    previous_class = -1
    for t in range(output.shape[1]):
        max_class = np.argmax(output[0, t, :])
        if max_class != 30 and max_class != previous_class:
            if max_class > 0 and max_class < len(vocab):
                decoded_text += vocab[max_class]
        previous_class = max_class
    return decoded_text

# Create a dummy image to test if the model outputs something sane
dummy_img = Image.new('L', (256, 64), color=255)
dummy_img.save("test_dummy.jpg")

input_data = preprocess_image("test_dummy.jpg")
interpreter.set_tensor(input_details[0]['index'], input_data)
interpreter.invoke()
output_data = interpreter.get_tensor(output_details[0]['index'])

print(f"Prediction on blank white image: '{decode_ctc(output_data)}'")
