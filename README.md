<div align="center">

<img src="./Civic-Path-1280x640.png" alt="CivicPath Banner" width="100%">
<br><br>

![Swift 5](https://img.shields.io/badge/Swift-5-F05138?style=for-the-badge&logo=swift&logoColor=white)
![iOS 27.2+](https://img.shields.io/badge/iOS-27.2%2B-0A84FF?style=for-the-badge&logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-Native-1676C5?style=for-the-badge&logo=swift&logoColor=white)
![Vision](https://img.shields.io/badge/Apple_Vision-Document_Checks-800020?style=for-the-badge)

### A guide to Indian government schemes

**Discover schemes, review benefits, and prepare your documents.**<br>
Explore in English, Hindi, or Gujarati with voice input and read aloud.

[Features](#features) · [How to use](#how-to-use) · [How it works](#how-it-works) · [Get started](#get-started) · [Privacy](#privacy)

</div>

---

## ✨ Features

| Feature | What you can do |
| --- | --- |
| 🧭 **Eligibility discovery** | Complete a household questionnaire to find schemes worth exploring and see why they appeared. |
| 🔎 **Scheme catalogue** | Search by name or need and filter by category. |
| 📋 **Scheme details** | Review benefits, typical documents, and links to programme websites. |
| 📷 **Document checks** | Scan or select a photo of an Aadhaar or PAN card for a local text and format check. |
| 🔖 **Saved schemes** | Bookmark programmes and return to them after closing the app. |
| 🗣️ **Language and voice** | Switch between English, Hindi, and Gujarati, use voice input, and listen to supported content. |
| 💬 **Help desk** | Browse FAQs, document guidance, a glossary, and places to get help. |

## 📱 How to use

1. **Discover.** Complete the eligibility form or browse **Schemes**.
2. **Review.** Open a scheme to see its benefits and document checklist.
3. **Check documents.** Tap the viewfinder beside Aadhaar or PAN, enter the name printed on the document, then scan or select a photo.
4. **Mark as ready.** If the check succeeds, update the checklist.
5. **Save.** Bookmark a scheme to find it later in **Saved**.

## 🧠 How it works

```mermaid
flowchart LR
    A["Household form"] --> B["Matching rules"]
    B --> C["Scheme details"]
    D["Catalogue search"] --> C
    C --> E["Document checklist"]
    E --> F["Camera or photo"]
    F --> G["Apple Vision text recognition"]
    G --> H["Readiness result"]
    C --> I["Saved schemes"]
```

The app compares form answers with local matching rules. Document checks use Apple Vision to read text and assess the number format and name match on the device.

<details>
<summary><b>📂 Project structure</b></summary>

```text
CivicPathNew.xcodeproj/   Xcode project configuration
MyApp/
├── MyApp.swift           App entry point
├── ContentView.swift     Navigation, form state, and matching rules
├── Schemes.swift         Scheme catalogue and programme details
├── Schemesview.swift     Search and category filters
├── Schemedetailview.swift
│                         Scheme details and document checklist
├── DocumentScanner.swift Camera, photo picker, and document checks
├── VoiceServices.swift   Speech input and read aloud
├── VoiceFormParser.swift Voice form parsing
├── Translations.swift    English, Hindi, and Gujarati text
├── Helpdeskdata.swift    Help desk content
├── Helpdeskview.swift    Help desk interface
└── Assets.xcassets/       App icons and assets
```

</details>

### Built with

**Swift** · **SwiftUI** · **Vision** · **VisionKit** · **PhotosUI** · **Speech** · **AVFoundation**

## 🚀 Get started

### Requirements

- macOS with Xcode and an SDK compatible with the project’s iOS 27.2 deployment target.
- An iPhone or iPad simulator or a connected device. Camera document scanning requires a supported device.

### Run locally

1. Clone or download this repository.
2. Open `CivicPathNew.xcodeproj` in Xcode.
3. Select the `MyApp` scheme and an iOS destination.
4. For a physical device, select your development team in **Signing & Capabilities** and choose a unique bundle identifier if needed.
5. Press **Run** (⌘R).

## 🔒 Privacy

Document text recognition runs on the device. The scanner shows masked numbers and does not save scan images or full document numbers. Voice input uses Apple’s Speech framework and may depend on device settings and service availability.

The app requests camera access for scanning and microphone and speech recognition access for voice input.

> CivicPath provides general guidance. Scheme matches and document checks are preliminary. Confirm current eligibility and application requirements on the relevant official programme website.

---

<div align="center">

<img src="./MyApp/Assets.xcassets/AppIcon.imageset/AppIcon-1024.png" alt="CivicPath app icon" width="72">

**CivicPath**<br>
<sub>Government scheme discovery for iOS</sub>

</div>
