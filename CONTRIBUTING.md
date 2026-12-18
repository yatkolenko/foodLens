# Contributing to FoodLens

Open a pull request from a fork against `main`. Use a recent Xcode and follow the [setup guide](README.md#try-it-in-xcode). Run `python3 Tools/check_localization.py` and build the FoodLens scheme for an iOS simulator. Test with invented meals and profiles without sending requests to AI providers.

For text changes, update English and Russian together. For changes to goals, nutrition or CSV import, add a regression case in `Tests/LocalizationChecks.swift`. Include the iOS and Xcode versions and the steps you tested. Do not commit provider keys, shared schemes with credentials, real diary exports or personal photos.

## Review

Discuss larger changes in an issue before implementation. Dmytro Yatkolenko reviews outside contributions and decides which changes to merge after the checks pass. Use the [private reporting instructions](SECURITY.md) for security issues. Follow the [community guidelines](CODE_OF_CONDUCT.md).

## Contribution terms

Read the [license](LICENSE) before opening a pull request. Submit only changes you have the right to contribute. You retain your copyright and allow the maintainer to adapt and publish accepted work in the official project under the same terms. Identify any third-party code or assets and include their licenses.
