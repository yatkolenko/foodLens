# FoodLens security

## Reporting a vulnerability

[Report a vulnerability privately](https://github.com/yatkolenko/foodLens/security/advisories/new) to Dmytro Yatkolenko. Include the affected revision, impact and the shortest reproduction you can provide with synthetic input. Keep security details out of public issues and pull requests. Omit API keys, personal photos, health information and real diary data.

## Personal builds

Use the diary offline when testing with sample data. Check the [data flows](README.md#where-your-data-goes) before enabling any AI provider. A request may fall back to another configured provider.

Keep API keys in an unshared Xcode scheme for local testing. A local AppConfig.env can be bundled into the application even when Git ignores it. Never distribute a build made with personal credentials. If a key has been shared, revoke it with the provider and review usage before issuing a replacement.
