# Cyber Range Trainer

A Flutter app for chatting with training personas through Mistral's API or an
Ollama-hosted local model.

## Features

- Select from predefined cybersecurity training personas.
- Chat with Mistral or a local Ollama model.
- Dark, terminal-inspired interface.
- Store the Mistral API key securely on the device.
- Configure the Ollama server address in Settings.

## Setup

Install Flutter and the Android SDK. From the repository root, generate the
Android platform files if they are not present, then fetch dependencies:

```sh
flutter create --platforms=android .
flutter pub get
```

Run on an Android emulator or connected device:

```sh
flutter run
```

Add your Mistral API key in the app's Settings to use the cloud assistant.

## GitHub Codespaces

Push this repository to GitHub, then open its **Code** menu, select
**Codespaces**, and create a codespace on your branch. The `.devcontainer`
configuration installs Flutter, Java, and the Android SDK, generates the
Android platform files, and fetches the Flutter dependencies.

To build an APK in the codespace:

```sh
flutter build apk --release
```

The APK is written to
`build/app/outputs/flutter-apk/app-release.apk`. Codespaces does not provide an
Android emulator by default, so install the built APK on your phone to test it.

## Ollama

Ollama runs on a separate computer or server reachable by the Android device.
Install Ollama there, pull the model, and start its server:

```sh
ollama pull mistral
ollama serve
```

The app defaults to `http://10.0.2.2:11434` for an Android emulator connecting
to Ollama on the host computer. On a physical device, set the Ollama server URL
in app Settings to an address reachable on the same network. Only expose Ollama
to a trusted network. Android may require cleartext HTTP to be enabled for a
local Ollama URL.

If you only have an Android device, use a remote environment such as GitHub
Codespaces or Actions to build the APK, then download and install it on the
device. Building directly in Termux is not an officially supported Flutter
workflow.