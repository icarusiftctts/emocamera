# EmoCam - Face Condition Detection in Any Lighting

A Flutter app that detects faces and classifies emotions in real time — even in bad lighting.

---

## What it does

The app pulls frames from the device camera, finds faces using Google ML Kit, and runs them through a TensorFlow Lite emotion model. If the lighting is poor, it applies histogram equalization before inference so results stay reliable.

The UI shows a live bounding box, the top 3 predicted emotions with confidence scores, current lighting status, and FPS.

---

## Design Link: [Figma](https://www.figma.com/design/4nHKIdhtN5niMxMuNKQ2tn/Untitled?node-id=0-1&t=n8uFBkJdynQfv6AT-1)

---

## Key Features

- **Emotion classification** — shows top 3 predictions (e.g. *neutral 88%, sad 6%, happy 4%*)
- **Lighting adaptation** — detects dim conditions and enhances the image automatically
- **Real-time performance** — runs at ~13–20 FPS on mobile via frame skipping, Y-plane preprocessing, and offloading inference to a separate isolate

---

## Stack

| | |
|---|---|
| Framework | Flutter |
| Face Detection | Google ML Kit |
| Emotion Model | TensorFlow Lite |
| Camera | Flutter Camera Plugin |

## Emotion Classification Model

The emotion recognition component uses a lightweight **Facial Expression Recognition (FER) model** deployed with **TensorFlow Lite** for efficient on-device inference.

### Model Type
The model is a **Convolutional Neural Network (CNN)** trained to classify facial expressions from grayscale facial images.

### Input
The model expects a preprocessed face image with the following characteristics:

- **Input Size:** 48 × 48 pixels
- **Color Space:** Grayscale
- **Tensor Shape:** `[1, 48, 48, 1]`
- **Normalization:** pixel values scaled to the range `[0, 1]`

Faces detected by ML Kit are cropped from the camera frame using the Y-plane (luminance channel) and resized to match the required input dimensions.

### Output
The model outputs a probability distribution over **eight emotion classes**:

| Index | Emotion |
|------|--------|
| 0 | Neutral |
| 1 | Happy |
| 2 | Surprised |
| 3 | Sad |
| 4 | Angry |
| 5 | Disgust |
| 6 | Fear |
| 7 | Contempt |

---

Tested on Android. iOS should work but hasn't been verified.
