# ClauseWise AI

ClauseWise AI is a Flutter application that helps people understand legal documents through AI-generated plain-language summaries, potential red flags, clause explanations, and a document-specific Q&A assistant.

> **Disclaimer:** ClauseWise is an educational aid, not a law firm or legal adviser. AI outputs can be incomplete or incorrect. Risk indicators are heuristic prioritization aids, not legal conclusions. Authenticity cannot be established from a visual inspection or an AI score. Consult a qualified lawyer before making consequential decisions.

## Features

- **Document intake:** Select PDF files or capture/select JPG, PNG, WEBP, and HEIC images.
- **AI analysis:** Gemini 2.5 Flash returns a structured report with a summary, key points, potential red flags, and clause explanations.
- **Language selection:** Request explanations in English, Telugu, Hindi, Spanish, French, or Arabic.
- **Risk overview:** A heuristic 0–100 indicator with a plain-language qualification.
- **Document Q&A:** Ask questions grounded in the analysis returned for the selected document.
- **Saved library:** Store and reopen analyses locally; delete saved reports.
- **Accessibility and sharing:** Read the summary aloud and share a text report.

## Technology

- Flutter / Dart
- Google Gemini API (`gemini-2.5-flash`)
- `google_generative_ai`
- `file_picker` and `image_picker`
- `shared_preferences`
- `flutter_dotenv`
- `flutter_tts`
- `share_plus`

## Requirements

1. Flutter SDK (stable channel) and Dart SDK.
2. Android Studio or VS Code with Flutter extensions.
3. A Google AI Studio API key for live AI analysis.

Check your setup:

```bash
flutter doctor
```

## Run locally

### 1. Get the project

Download or clone this repository, then open a terminal in the `clausewise_ai` folder.

### 2. Generate platform folders

This source bundle keeps generated Flutter platform files out of the ZIP. Generate Android and iOS scaffolding once:

```bash
flutter create --platforms=android,ios .
```

### 3. Configure Gemini

Copy `.env.example` to `.env` and replace the placeholder with your Google AI Studio key:

```env
GEMINI_API_KEY=your_google_ai_studio_key
```

Do not commit `.env`. It is excluded by `.gitignore`.

**Security note:** A key embedded in a mobile application can be extracted from the app package; `.env` is only a convenient local-development configuration mechanism, not secure secret storage. Restrict the key and usage in Google AI Studio. Before public production release, move Gemini calls to a backend that keeps the key server-side, adds authentication, quotas, file-size controls, and abuse protection. Never put a production API secret in a public GitHub repository.

### 4. Install packages

```bash
flutter pub get
```

### 5. Run the app

```bash
flutter run
```

To build an Android APK:

```bash
flutter build apk --release
```

### iOS camera and photo permissions

If you run on iOS, add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` descriptions to `ios/Runner/Info.plist` before using camera or photo-library selection.

## Project structure

```text
clausewise_ai/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   └── analysis_result.dart
│   ├── services/
│   │   ├── ai_service.dart
│   │   └── vault_service.dart
│   └── screens/
│       ├── home_screen.dart
│       ├── results_screen.dart
│       ├── chat_screen.dart
│       └── vault_screen.dart
├── .env.example
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

## How the analysis works

1. The user selects a PDF or image.
2. The app reads the file bytes and identifies the MIME type.
3. The file and a constrained JSON-output prompt are sent to Gemini.
4. The response is parsed into a typed `AnalysisResult` model.
5. The results screen displays the summary, key points, potential red flags, and clause explanations.
6. The user can save the report locally or ask follow-up questions about the analysis.

The app currently sends the selected document to Google's Gemini API for processing. Do not upload confidential or sensitive legal documents unless you understand and accept the provider's data-handling terms and have permission to do so.

## GitHub quick start

After creating an empty repository on GitHub, run these commands from the project folder:

```bash
git init
git add .
git status
git commit -m "Initial commit: build ClauseWise AI"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/clausewise-ai.git
git push -u origin main
```

Replace `YOUR-USERNAME` with your GitHub username. Do not upload `.env`. Before committing, `git status` should not list `.env`.

## Current limitations

- This is a first complete application baseline; it has not been run on an emulator or physical device in this build environment.
- AI analysis depends on network access and a valid Gemini API key.
- The saved library uses local app preferences; it is not encrypted cloud storage or a multi-device sync system.
- Risk and authenticity indicators are heuristic and must not be treated as verified legal or forensic findings.
- A production release should use a secure backend for API calls and stronger encrypted storage for sensitive documents.
