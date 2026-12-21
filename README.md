# TerraGo

Explore a country by capital or region, save favorites, collect passport stamps and play a five-question flag quiz. The English interface includes a light and dark theme.

## Screenshots from Flutter widget tests

| Welcome | Search | Passport |
| --- | --- | --- |
| ![Welcome](screenshots/welcome.png) | ![Explore](screenshots/explore.png) | ![Passport](screenshots/passport.png) |

## Windows quick start

Extract the entire archive. Open the folder containing pubspec.yaml in VS Code. Use Flutter 3.50.3 with Android tooling. Run CHECK.bat or use these commands in the terminal. Internet is needed to install dependencies and for live population data.

    flutter pub get
    flutter analyze
    flutter test
    flutter devices

Start an Android emulator from Android Studio Device Manager, select it in VS Code and press F5. For a class demo, run APK.bat or flutter build apk --release. The resulting build/app/outputs/flutter-apk/app-release.apk uses Flutter's template debug signing for local testing. Configure a private release key before store distribution.

## Code map

- lib/app.dart uses go_router redirect to require a local display name. It passes a Country to details and a list to the quiz. This onboarding step does not authenticate a remote account.
- lib/state.dart uses flutter_riverpod Provider for the service, FutureProvider for loading, data and failure, and NotifierProvider for profile changes. Widgets watch state and read the notifier for actions. shared_preferences stores the name, theme and both sets of country codes on this device.
- lib/services/atlas.dart uses Dio GET to read the World Bank population indicator for 2024. ISO3 links observations to the catalog. One page of 400 covers the full observed response. Retry invalidates the provider. The local catalog remains available offline.
- lib/screens uses material_ui. The quiz shuffles the catalog and picks three different distractors. The answer locks after one tap.
- test contains model, persistence and widget tests. Demo steps include searching Cairo, saving Egypt, collecting a stamp and opening the quiz.

## Data and artwork

The transformed country catalog in assets/atlas.json uses selected fields from https://github.com/mledoze/countries under ODbL 1.0. See DATABASE-LICENSE.md. Selection follows the dataset's unMember field. Flags are rendered from Google Noto Color Emoji. See FLAGS-LICENSE.txt. Population data comes from https://data.worldbank.org/indicator/SP.POP.TOTL (World Bank, CC BY 4.0).
