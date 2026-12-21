<div align="center">
  <img src="screenshots/terrago.svg" width="108" alt="TerraGo mountain passport stamp">
  <h1>TerraGo</h1>
  <p><strong>Explore the World, One Stamp at a Time.</strong></p>
  <p>Explore 194 countries, fill a virtual passport and test your geography skills with five-question flag quizzes.</p>
  <p>
    <a href="https://github.com/RayanElkhopy/TerraGo/releases/download/v1.0.0/TerraGo.apk"><img src="https://img.shields.io/badge/Download_APK-v1.0.0-08766B?style=for-the-badge&amp;logo=android&amp;logoColor=white" alt="Download TerraGo for Android"></a>
  </p>
  <p><a href="https://github.com/RayanElkhopy/TerraGo/releases/tag/v1.0.0">Release notes and installation files</a> · Android · 50.7 MB</p>
  <img src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&amp;logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?logo=dart&amp;logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/State-Riverpod-08766B" alt="State management with Riverpod">
</div>

## Take a trip to Cairo

Enter a traveler name, then search for **Cairo**. Open Egypt to see its flag, languages, currency and population. Tap the heart to save it for later, or add a stamp to your passport. Can you recognize the Egyptian flag in a quiz?

### Light mode

| Welcome | Explore | Country details |
| :---: | :---: | :---: |
| ![Traveler name form](screenshots/welcome.png) | ![Searching for Cairo returns Egypt](screenshots/explore.png) | ![Egypt's capital, languages, currency and population](screenshots/details.png) |

### Dark mode

| Favorites | Passport | Flag quiz |
| :---: | :---: | :---: |
| ![Eight favorite countries with their capitals](screenshots/favorites.png) | ![Nine stamps in Rayan's passport](screenshots/passport-dark.png) | ![Identify the flag from four choices](screenshots/quiz.png) |

*Captured from Flutter widgets with sample traveler data at 390 × 820.*

- **Explore offline.** Browse the built-in catalog by continent, country or capital. An internet connection adds 2024 population figures from the World Bank.
- **Keep your progress.** Your name, favorites, stamps and light or dark theme stay on your device. No account is required.
- **Try a flag quiz.** Pick one of four countries for each flag. Each answer locks after one tap. Play again for a fresh shuffle.

## Run on Windows

Use Flutter 3.50.3 with Android tooling. Open the project folder containing `pubspec.yaml` in VS Code. Start an emulator in Android Studio Device Manager or connect an Android device.

Run `CHECK.bat` for the project checks, or run the following commands individually. The first dependency download requires internet access.

```powershell
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

To build the Android demo, run `APK.bat` or `flutter build apk --release`. The output is `build/app/outputs/flutter-apk/app-release.apk`. This demo uses the Flutter template's debug signing key. Configure a private release key before publishing to an app store.

## How it works

| Source | Responsibility |
| --- | --- |
| [Routing](lib/app.dart) | go_router redirects new travelers to the name form and passes a country to the details screen or a list to the quiz. |
| [State](lib/state.dart) | Riverpod providers expose the service, loading and error states, and profile changes. shared_preferences saves settings and country codes locally. |
| [Population service](lib/services/atlas.dart) | Dio fetches the 2024 World Bank indicator. ISO3 codes match observations to countries. Retry reloads the provider. |
| [Screens](lib/screens) | material_ui renders the interface. The quiz pairs each flag with three distinct incorrect choices. |
| [Tests](test) | Model, local persistence and widget tests. |

## Data and artwork

- [Country catalog](assets/atlas.json) adapted from [mledoze/countries](https://github.com/mledoze/countries) using the dataset’s `unMember` field. [ODbL 1.0](DATABASE-LICENSE.md).
- Flag artwork rendered from Google Noto Color Emoji. [Flag license](FLAGS-LICENSE.txt).
- [Population, total](https://data.worldbank.org/indicator/SP.POP.TOTL) from the World Bank, CC BY 4.0.
