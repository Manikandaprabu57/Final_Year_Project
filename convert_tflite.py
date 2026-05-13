import tensorflow as tf
from train_ocr import CTCLayer, build_model

print("Building fresh model and loading weights...")
model = build_model()
model.load_weights("ocr_model.keras")

print("Extracting inference model (removing CTC Loss layer for prediction)...")
# For inference, we don't need the CTC layer, we just need the dense2 output
prediction_model = tf.keras.models.Model(
    model.inputs[0], model.get_layer(name="dense2").output
)

print("Converting to TFLite...")
converter = tf.lite.TFLiteConverter.from_keras_model(prediction_model)

# For better performance on mobile, we can also apply weight quantization
converter.optimizations = [tf.lite.Optimize.DEFAULT]

# Required for Bidirectional LSTM layers
converter.target_spec.supported_ops = [
    tf.lite.OpsSet.TFLITE_BUILTINS, 
    tf.lite.OpsSet.SELECT_TF_OPS
]
converter._experimental_lower_tensor_list_ops = False

tflite_model = converter.convert()

with open('ocr_model.tflite', 'wb') as f:
    f.write(tflite_model)

print("Successfully converted and saved to ocr_model.tflite")
