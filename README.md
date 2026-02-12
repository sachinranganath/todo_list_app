# TaskManager - Offline To-Do List App

A premium, offline-first task management application built with Flutter. This app focuses on a sleek, modern UI/UX with robust state management and local persistence.

## ✨ Features

- **Offline Persistence**: Uses Hive for fast, local data storage.
- **Task Management**: Create, edit, delete, and toggle task completion.
- **Categorization & Filtering**: Filter tasks by priority (High, Medium, Low) and view Pending vs. Completed tasks.
- **Modern UI/UX**:
  - **Custom Design System**: Vibrant color palettes and premium typography using Google Fonts (Poppins).
  - **Animations**: Smooth transitions and micro-animations using `flutter_animate`.
  - **Responsive Layout**: Optimized for various screen sizes with clean padding and grid layouts.
- **State Management**: Robust implementation using BLoC/Cubit pattern.

## 🛠 Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **State Management**: [flutter_bloc](https://pub.dev/packages/flutter_bloc)
- **Local Database**: [Hive](https://pub.dev/packages/hive) & [hive_flutter](https://pub.dev/packages/hive_flutter)
- **Theming**: Custom Theme Extensions & Material 3
- **Utility**: `intl` for date formatting, `uuid` for unique identification.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (v3.19.0 or higher recommended)
- Dart SDK
- Android Studio / VS Code with Flutter extension

### Installation & Setup

1. **Clone the repository**:

   ```bash
   git clone https://github.com/sachinranganath/todo_list_app
   cd todo_list_app
   ```

2. **Install dependencies**:

   ```bash
   flutter pub get
   ```

3. **Generate Hive Adapters**:
   The app uses `hive_generator` to create data models. Run the following command:

   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**:
   ```bash
   flutter run
   ```

## � Screenshots

|                                            |                                               |                                              |
| ------------------------------------------ | --------------------------------------------- | -------------------------------------------- |
| ![Home Screen](./screenshots/image_1.png)  | ![Task Creation](./screenshots/image_2.png)   | ![Task Filtering](./screenshots/image_3.png) |
| ![Task Details](./screenshots/image_4.png) | ![Completed Tasks](./screenshots/image_5.png) |                                              |

## �📂 Project Structure

- `lib/core/`: Application theme and constants.
- `lib/data/`: Hive database initialization and repository patterns.
- `lib/logic/`: Cubits for task management and filtering logic.
- `lib/models/`: Task data models and priority enums.
- `lib/presentation/`: Screens and reusable UI widgets.

---

**Connect with me**: [LinkedIn](https://www.linkedin.com/in/sachinranganath)
