# GitHub Explorer – Flutter App

GitHub Explorer ek **Flutter-based mobile application** hai jisme users GitHub username search karke developer profile aur unke public repositories explore kar sakte hain.

## Features

- GitHub username ke through profile search
- Profile avatar, name, bio, followers, following aur public repositories display
- User ke public repositories ki complete list
- Repositories ko **Stars** ya **Recently Updated** ke basis par sort karna
- Loading, success aur error states ka proper handling
- Network error aur user-not-found error messages
- Last five searched usernames ko locally save karna
- Recent search par tap karke instant re-search
- Pull-to-refresh support
- Null-safe Dart models with `fromJson` methods
- Clean feature-based project architecture

## Tech Stack

| Technology | Usage |
|---|---|
| **Flutter** | Mobile application development |
| **Dart** | Programming language |
| **Dio** | GitHub REST API integration |
| **Riverpod** | State management and async state handling |
| **SharedPreferences** | Recent searches ko locally store karne ke liye |
| **Material 3** | Modern and responsive user interface |

## API Integration

Application GitHub ke public REST API ka use karti hai:

```text
GET https://api.github.com/users/{username}
GET https://api.github.com/users/{username}/repos
```

API responses ko directly UI me use nahi kiya gaya. Instead, typed model classes banayi gayi hain:

```dart
GithubUser.fromJson(json);
GithubRepository.fromJson(json);
```

Is approach se code zyada readable, maintainable aur type-safe rehta hai.

## State Management

Riverpod ke `FutureProvider` ka use karke API ke teeno important UI states handle kiye gaye hain:

| State | Description |
|---|---|
| **Loading** | Jab API request process ho rahi hoti hai |
| **Error** | Jab username nahi milta ya network issue hota hai |
| **Data** | Jab profile ya repositories successfully load ho jaati hain |

## Project Structure

```text
lib/
├── core/
│   └── theme/
│       └── app_theme.dart
├── features/
│   ├── search/
│   │   ├── data/
│   │   │   └── github_api.dart
│   │   ├── models/
│   │   │   └── github_user.dart
│   │   └── presentation/
│   │       └── search_screen.dart
│   └── repositories/
│       ├── models/
│       │   └── github_repository.dart
│       └── presentation/
│           └── repositories_screen.dart
├── providers.dart
└── main.dart
```

## How to Run

Flutter project ko run karne ke liye apne terminal me ye commands execute karein:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## APK Build

Release APK generate karne ke liye:

```bash
flutter build apk --release
```

Build hone ke baad APK file generally is location par milti hai:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## APK Naming Convention

Assignment ke according APK ka naam is format me hona chahiye:

```text
YourName_ToDo.apk
```

`YourName` ki jagah apna naam likhein. For example, agar naam **Himanshu Kumar** hai, to APK ka final naam hoga:

```text
HimanshuKumar_ToDo.apk
```

Rename karne ke liye:

```bash
cp build/app/outputs/flutter-apk/app-release.apk HimanshuKumar_ToDo.apk
```

## Learning Outcomes

Is project ke through Flutter me REST API integration, Dio networking, Riverpod state management, local persistence, null safety, model-based architecture, error handling aur reusable UI components implement kiye gaye hain.

## Author

Built with Flutter, Dart, Dio and Riverpod.
