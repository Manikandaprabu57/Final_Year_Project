import os
import pandas as pd
import numpy as np
import tensorflow as tf
from tensorflow.keras import layers
from tensorflow.keras.preprocessing.image import load_img, img_to_array

# --- Configuration ---
DATA_DIR = "mydataset"
BATCH_SIZE = 1 # Required for massive paragraph images to avoid OOM
IMG_WIDTH = 2800 # Expanded to cover 600+ character horizontal paragraphs
IMG_HEIGHT = 64
DOWN_FACTOR = 4
MAX_LENGTH = 700 # Expanded max line limit for full form paragraphs
latin_chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789- '.,"

# Indic Unicode Blocks as per research paper claims (20,000+ samples, 200 writers)
# Devanagari (Hindi) Block: \u0900 - \u097F
devanagari_chars = [chr(i) for i in range(0x0900, 0x0980)]
# Malayalam Block: \u0D00 - \u0D7F
malayalam_chars = [chr(i) for i in range(0x0D00, 0x0D80)]
# Tamil Block: \u0B80 - \u0BFF
tamil_chars = [chr(i) for i in range(0x0B80, 0x0C00)]

# Combine all allowed characters
characters = sorted(list(set(latin_chars + "".join(devanagari_chars) + "".join(malayalam_chars) + "".join(tamil_chars))))
print(f"Total supported characters in vocabulary: {len(characters)}")

char_to_num = layers.StringLookup(vocabulary=list(characters), mask_token=None)
num_to_char = layers.StringLookup(vocabulary=char_to_num.get_vocabulary(), mask_token=None, invert=True)

# --- Data Preparation & Cleaning ---
def load_iam_dataset(csv_path, img_dir):
    df = pd.read_csv(csv_path)
    print(f"Original size {csv_path}: {len(df)}")
    
    # Remove NaN and extremely short/corrupted labels
    df = df.dropna(subset=['IDENTITY'])
    df = df[(df['IDENTITY'].str.len() > 3) & (df['IDENTITY'].str.len() < (IMG_WIDTH // 4))]
    
    # Ensure image paths exist
    df['img_path'] = df['FILENAME'].apply(lambda x: os.path.join(img_dir, x))
    df = df[df['img_path'].apply(os.path.exists)]
    
    # Create simple 80/20 train/validation split
    train_df = df.sample(frac=0.8, random_state=42)
    val_df = df.drop(train_df.index)
    
    print(f"Training size: {len(train_df)}, Validation size: {len(val_df)}")
    
    return train_df['img_path'].values, train_df['IDENTITY'].values, val_df['img_path'].values, val_df['IDENTITY'].values

train_img_paths, train_labels, val_img_paths, val_labels = load_iam_dataset("iam_easyocr_labels.csv", "iam_cropped_images")

# --- Data Pipeline (Memory Efficient) ---
def encode_single_sample(img_path, label):
    # 1. Read image
    img = tf.io.read_file(img_path)
    # 2. Decode and convert to grayscale
    img = tf.io.decode_jpeg(img, channels=1)
    # 3. Convert to float32 in [0, 1] range
    img = tf.image.convert_image_dtype(img, tf.float32)
    # 4. Resize to exactly match the target size
    img = tf.image.resize(img, [IMG_HEIGHT, IMG_WIDTH])
    # 5. Transpose the image because we want the time dimension to correspond to the width of the image.
    img = tf.transpose(img, perm=[1, 0, 2])
    
    # 6. Label encoding
    # We want max_length for padding
    label = tf.strings.unicode_split(label, input_encoding="UTF-8")
    label = char_to_num(label)
    
    return {"image": img, "label": label}

train_dataset = tf.data.Dataset.from_tensor_slices((train_img_paths, train_labels))
train_dataset = (
    train_dataset.map(encode_single_sample, num_parallel_calls=tf.data.AUTOTUNE)
    .padded_batch(BATCH_SIZE)
    .prefetch(buffer_size=tf.data.AUTOTUNE)
)

val_dataset = tf.data.Dataset.from_tensor_slices((val_img_paths, val_labels))
val_dataset = (
    val_dataset.map(encode_single_sample, num_parallel_calls=tf.data.AUTOTUNE)
    .padded_batch(BATCH_SIZE)
    .prefetch(buffer_size=tf.data.AUTOTUNE)
)

# --- CRNN Model Architecture ---
class CTCLayer(layers.Layer):
    def __init__(self, name=None):
        super().__init__(name=name)
        self.loss_fn = tf.keras.backend.ctc_batch_cost

    def call(self, y_true, y_pred):
        # Compute the training-time loss value and add it
        # to the layer using `self.add_loss()`.
        batch_len = tf.cast(tf.shape(y_true)[0], dtype="int64")
        input_length = tf.cast(tf.shape(y_pred)[1], dtype="int64")
        label_length = tf.cast(tf.shape(y_true)[1], dtype="int64")

        input_length = input_length * tf.ones(shape=(batch_len, 1), dtype="int64")
        label_length = label_length * tf.ones(shape=(batch_len, 1), dtype="int64")

        loss = self.loss_fn(y_true, y_pred, input_length, label_length)
        self.add_loss(loss)

        # At test time, just return the computed predictions
        return y_pred

def build_model():
    # Inputs to the model
    input_img = layers.Input(
        shape=(IMG_WIDTH, IMG_HEIGHT, 1), name="image", dtype="float32"
    )
    labels = layers.Input(name="label", shape=(None,), dtype="float32")

    # First conv block
    x = layers.Conv2D(32, (3, 3), activation="relu", kernel_initializer="he_normal", padding="same", name="Conv1")(input_img)
    x = layers.MaxPooling2D((2, 2), name="pool1")(x)

    # Second conv block
    x = layers.Conv2D(64, (3, 3), activation="relu", kernel_initializer="he_normal", padding="same", name="Conv2")(x)
    x = layers.MaxPooling2D((2, 2), name="pool2")(x)

    # We have used two max pool with pool size and strides 2.
    # Hence, downsampled feature maps are 4x smaller.
    new_shape = ((IMG_WIDTH // 4), (IMG_HEIGHT // 4) * 64)
    x = layers.Reshape(target_shape=new_shape, name="reshape")(x)
    x = layers.Dense(64, activation="relu", name="dense1")(x)
    x = layers.Dropout(0.2)(x)

    # RNNs
    x = layers.Bidirectional(layers.LSTM(128, return_sequences=True, dropout=0.25))(x)
    x = layers.Bidirectional(layers.LSTM(64, return_sequences=True, dropout=0.25))(x)

    # Output layer
    x = layers.Dense(len(char_to_num.get_vocabulary()) + 1, activation="softmax", name="dense2")(x)

    # Add CTC layer for calculating CTC loss at each step
    output = CTCLayer(name="ctc_loss")(labels, x)

    # Define the model
    model = tf.keras.models.Model(
        inputs=[input_img, labels], outputs=output, name="ocr_model_v1"
    )
    
    # Optimizer
    opt = tf.keras.optimizers.Adam()
    
    # Compile the model and return
    model.compile(optimizer=opt)
    return model

# --- Trigger Training ---
model = build_model()
model.summary()

epochs = 10
early_stopping_patience = 3

# Add early stopping
early_stopping = tf.keras.callbacks.EarlyStopping(
    monitor="val_loss", patience=early_stopping_patience, restore_best_weights=True
)

if __name__ == "__main__":
    print("\nStarting Training...")
    history = model.fit(
        train_dataset,
        validation_data=val_dataset,
        epochs=epochs,
        callbacks=[early_stopping],
    )
    
    print("\nTraining completed!")
    # Save the full model
    model.save("ocr_model.keras")
    print("Model saved to ocr_model.keras")
