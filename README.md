<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="FoodLens/Assets.xcassets/AppIcon.appiconset/AppIcon-1024-dark.png">
    <img src="FoodLens/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" width="100" height="100" alt="FoodLens app icon">
  </picture>
</p>

<h1 align="center">FoodLens</h1>
<p align="center">A food diary for iPhone and iPad. Photograph a meal, dictate what you ate, or log it by hand.</p>
<p align="center"><strong>SwiftUI</strong> · iOS 26.2+ · English &amp; Russian</p>

[Try it in Xcode](#try-it-in-xcode) · [Set up AI](#set-up-ai-for-a-personal-build) · [Privacy](#where-your-data-goes) · [Explore the code](#explore-the-code)

## A day with FoodLens

Say *“For breakfast I had eggs and toast. For lunch I had chicken and rice.”* Quick Voice turns the transcript into draft entries. Review the meal names, portions and nutrition estimates before saving them. If you already know the values from a label, you can enter them directly.

| In the app | What you can do |
| --- | --- |
| Meal diary | Log a photo, a description or a voice entry. Review estimated calories, protein, carbs and fat, then group entries by meal. |
| Progress | Track water and weight, compare daily intake with your targets, or request an AI summary of a selected day. |
| Calculator | Explore how changes to your activity level or weight goal affect your targets. These calculations run on the device. |
| Data transfer | Export a diary as CSV, or import existing meal, water and weight records from CSV or the supported legacy JSON format. |

## Try it in Xcode

Use a Mac with Xcode 26.3 or later and an iOS 26.2+ simulator or device.

```bash
git clone https://github.com/yatkolenko/foodLens.git
cd foodLens
open FoodLens.xcodeproj
```

Select the **FoodLens** scheme, choose an iPhone simulator and press **Run**. For a physical device, select your own signing team in Xcode. Choose English or Russian on the welcome screen, complete your profile and add a manual meal. The diary, calculator, charts and data transfer work without an AI key.

### Set up AI for a personal build

Choose **Gemini**, **OpenAI**, **Cohere** or **Mistral**. You need your own API key with access to the selected model. The app reads credentials at launch. The settings screen displays configuration status and has no key-entry field.

For simulator or device runs launched from Xcode, open **Product → Scheme → Edit Scheme → Run → Arguments → Environment Variables**. For example, set `AI_PROVIDER` to `openai` and `OPENAI_API_KEY` to your key, then run again. Keep these values in your personal, unshared scheme.

For a personal build that needs AI when started outside Xcode, copy the template, set the provider and fill in its matching key locally, then rebuild.

```bash
cp -n FoodLens/AppConfig.env.example FoodLens/AppConfig.env
```

The local file is ignored by Git but is bundled into the built app. **Keep builds containing personal keys off TestFlight and GitHub Releases.** For a shareable demo, build from a clean checkout with empty key fields. Provider names, key variable names and optional model overrides are listed in the [configuration template](FoodLens/AppConfig.env.example).

## Where your data goes

| Action | Data used |
| --- | --- |
| Save a meal or calculate a goal | The app stores the diary, photos, profile and progress on the device. Goal calculations run locally. |
| Dictate a meal | Apple's Speech framework transcribes microphone input. The AI meal request uses the transcript. |
| Analyze a meal | The AI provider receives the supplied photo or description and available meal context, such as portion size and time. |
| Analyze a day | The provider receives that day's meal names, nutrient totals and targets to generate advice. |

If several providers have keys, an eligible request failure can send the same input to another configured provider. Configure just one provider to keep all AI requests with that service.

## Explore the code

- [AIClient](FoodLens/Services/AIClient.swift) builds structured meal and daily-analysis requests and handles model and provider fallback.
- [GoalsCalculator](FoodLens/Services/GoalsCalculator.swift) computes calorie and macronutrient targets independently of AI.
- [FoodStore](FoodLens/Data/FoodStore.swift) persists diary data and manages the app's shared state.

Run the regression checks on macOS with Xcode installed. They cover translation keys and format strings, language switching, meal recognition, goal calculations and CSV round trips.

```bash
python3 Tools/check_localization.py
```

## Project information

[Contribute](CONTRIBUTING.md) · [Report a vulnerability privately](https://github.com/yatkolenko/foodLens/security/advisories/new) · [Release history](CHANGELOG.md) · [Community guidelines](CODE_OF_CONDUCT.md)

## License

You can build and run the official project for personal, noncommercial use free of charge. To suggest a change, submit a pull request from your fork. Independent redistribution and commercial use require separate permission. Contact [Dmytro Yatkolenko](https://github.com/yatkolenko) for a written commercial agreement before using the project to earn revenue. See the [full terms](LICENSE). Third-party licenses still apply.
