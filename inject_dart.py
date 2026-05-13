with open("vocab_temp_utf8.txt", "r", encoding="utf-8") as f:
    vocab_str = f.read().strip()

with open("lib/services/tflite_ocr_service.dart", "r", encoding="utf-8") as f:
    dart_code = f.read()

# Replace vocab array avoiding regex evaluation of unicode escapes
start_idx = dart_code.find("static final List<String> vocab = [")
end_idx = dart_code.find("];", start_idx) + 2
newcode = dart_code[:start_idx] + f"static final List<String> vocab = {vocab_str};" + dart_code[end_idx:]


# Update copyResize geometry
newcode = newcode.replace(
    "img.copyResize(image, width: 256, height: 64, interpolation: img.Interpolation.linear);",
    "img.copyResize(image, width: 2800, height: 64, interpolation: img.Interpolation.linear);"
)

# Update input buffer allocation geometry
newcode = newcode.replace(
    """      var inputBuffer = List.generate(
        1,
        (b) => List.generate(
          256,
          (x) => List.generate(
            64,""",
    """      var inputBuffer = List.generate(
        1,
        (b) => List.generate(
          2800,
          (x) => List.generate(
            64,"""
)

# Update output buffer allocation and sizes
newcode = newcode.replace(
    """      // 4. Output buffer: [1, 64, 31] (batch=1, timesteps=64, classes=31)
      var outputBuffer = List.generate(
        1, (b) => List.generate(64, (t) => List.filled(31, 0.0))
      );""",
    """      // 4. Output buffer: [1, 700, 453] (batch=1, timesteps=700, classes=453)
      var outputBuffer = List.generate(
        1, (b) => List.generate(700, (t) => List.filled(453, 0.0))
      );"""
)

# Update greedy decode CTC padding constants
newcode = newcode.replace(
    "if (maxClass != 30 && maxClass != previousClass) {",
    "if (maxClass != 452 && maxClass != previousClass) {"
)

# Update context comments
newcode = newcode.replace(
    "// Blank index for a 31 class CTC is 30.",
    "// Blank index for a 453 class CTC is 452."
)

with open("lib/services/tflite_ocr_service.dart", "w", encoding="utf-8") as f:
    f.write(newcode)

print("TFLite Dart Service injected successfully!")
