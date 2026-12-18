# Hausa Novels Native Android

This directory is the Flutter replacement for the existing WebView wrapper. The current production app remains intact at the repository root while native development proceeds here.

## Application identity

- Android package: `ng.hausanovels.app`
- Flutter version name: `3.0.0`
- Minimum target for the first native release: Android 6 (API 23)

The package ID is intentionally unchanged so the finished native build can update the existing Play Store application.

## Current foundation

- Hausa Novels dark navy, green and gold design system
- Native Material 3 shell
- Home, Library, Wallet, Audio and Account navigation
- Compact homepage hero
- Continue Listening component
- Clearly labelled audiobook cards
- Dependencies reserved for WordPress APIs, PIN storage, background audio, caching and AdMob

## Planned implementation order

1. WordPress API contract and PIN authentication
2. Live home catalogue and account state
3. Ebook library and protected reader
4. Audiobook catalogue, player and background playback
5. Coins, Flutterwave and monthly subscription
6. Rewarded advertising for eligible free chapters and episodes
7. Publisher mode and direct R2 uploads
8. Firebase notifications and production signing

Firebase and production AdMob files are deliberately excluded until their secure GitHub secrets are configured.

