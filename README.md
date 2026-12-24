# 💜 Vibely

<p align="center">
  <img src="assets/readme/hero-showcase.png" width="100%" alt="Vibely App Showcase"/>
</p>

<h3 align="center">Stay Connected. Stay Close.</h3>

<p align="center">
  A modern messaging application built with Flutter and Firebase, designed around real-time conversations, reliable messaging, and a clean user experience.
</p>



<p align="center">
  <a href="https://flutter.dev">
    <img src="https://img.shields.io/badge/Flutter-Framework-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  </a>
  <a href="https://dart.dev">
    <img src="https://img.shields.io/badge/Dart-Language-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  </a>
  <a href="https://firebase.google.com">
    <img src="https://img.shields.io/badge/Firebase-Backend-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase">
  </a>
  <a href="https://flutter.dev">
    <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-6C4CE4?style=for-the-badge&logo=flutter&logoColor=white" alt="Platform">
  </a>
</p>

---

## 📱 Application Preview

Vibely supports both Light and Dark themes.

### Home
| Light Mode | Dark Mode |
|---|---|
| ![Home Light](assets/readme/home-light.png) | ![Home Dark](assets/readme/home-dark.png) |

### Conversations
| Light Mode | Dark Mode |
|---|---|
| ![Chat Light](assets/readme/chat-light.png) | ![Chat Dark](assets/readme/chat-dark.png) |

### Contacts
| Light Mode | Dark Mode |
|---|---|
| ![Contacts Light](assets/readme/contacts-light.png) | ![Contacts Dark](assets/readme/contacts-dark.png) |

### Profiles
| Light Mode | Dark Mode |
|---|---|
| ![Profile Light](assets/readme/profile-light.png) | ![Profile Dark](assets/readme/profile-dark.png) |

### Settings
| Light Mode | Dark Mode |
|---|---|
| ![Settings Light](assets/readme/settings-light.png) | ![Settings Dark](assets/readme/settings-dark.png) |
---

## ✨ Features

- **Authentication:** Firebase Authentication integration.
- **Real-time Conversations:** Live conversation updates using Cloud Firestore.
- **Messaging:** Send and receive text messages.
- **Message Receipts:** Delivery and read status indicators.
- **Offline Message Handling:** Pending messages are stored locally and can be retried.
- **User Profiles:** Public profiles and user information.
- **User Search:** Search for other users.
- **Contacts:** Dedicated contacts interface.
- **Theme Support:** Light and Dark themes.
- **Navigation:** Floating bottom navigation with organized application sections.

## 🛠 Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI framework |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Real-time database |
| GetX | State management and navigation |
| SharedPreferences | Local preferences and pending message storage |

## 🏗 Architecture

Vibely follows a feature-first Clean Architecture approach, separating presentation, domain, and data responsibilities.

```text
lib/
├── app/
│   ├── bindings/
│   ├── navigation/
│   └── routes/
├── core/
│   ├── services/
│   └── theme/
└── features/
    ├── authentication/
    ├── chats/
    ├── messages/
    ├── notifications/
    ├── profile/
    ├── settings/
    ├── splash/
    └── user_search/
```

## 🎨 Design System

Vibely's visual identity is built around:

- Indigo and Lavender brand colors.
- Inter typography.
- Restrained glassmorphism.
- Consistent Light and Dark themes.
- Reusable UI components.
- Consistent spacing and design tokens.
- Readability-focused messaging interfaces.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- A Firebase project
- Git

### 1. Clone the repository

```bash
git clone https://github.com/AhmedSameh70/vibely.git
cd vibely
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

Configure your own Firebase project and provide the required platform-specific configuration files.

Do not commit private credentials, signing keys, or sensitive configuration files.

### 4. Run the application

```bash
flutter run
```

## 📦 Release

**Latest Release:** Coming Soon

The Android release package and installation instructions will be published through GitHub Releases after final build verification.

[View GitHub Releases](https://github.com/AhmedSameh70/vibely/releases)

## 🗺 Roadmap

- [ ] Push notification integration.
- [ ] Further messaging improvements.
- [ ] Additional user experience enhancements.

## 🤝 Contributing

Suggestions, feedback, and contributions are welcome.

Feel free to open an issue or submit a pull request.

## 📄 License

Copyright © 2026 Ahmed Sameh. All Rights Reserved.

Vibely is proprietary software. See the [LICENSE](LICENSE) file for details.
---

<p align="center">
  **Vibely — Stay Connected. Stay Close.**
</p>