<p align="center">
  <a href="https://blast.duckiesfarm.com">
    <img src="images/icon-v01.png" alt="Blast" width="128" />
  </a>
</p>

# Blast
Your passwords, safe and sound.

Blast is an open-source, cross-platform password and secrets manager designed for people who want **full control over their data**. Private. Portable. Simple. No proprietary backend. No forced cloud. No lock-in.


## 🧠 Why Blast?
Most password managers rely on their own infrastructure.

**Blast doesn’t.**

- Your vault is just a file
- You choose where it lives
- You can move it anytime

👉 Local? Cloud? USB drive? It is your choice.

## 🔐 Core principles

- **Privacy-first** → no servers, no tracking, no data collection
- **Portability** → a single encrypted file you can move anywhere
- **Simplicity** → no complex setup, no vendor lock-in

## 📦 How it works

Blast stores everything inside a single encrypted `.blast` vault file.

- Copy it → backup
- Move it → change provider
- Keep it offline → maximum control

## ✨ Highlights

- Bring your own storage (local or any cloud provider)
- Single portable vault file
- Fully offline-compatible
- One codebase, all platforms:
  - Android, iOS, Windows, macOS, Linux (manual build), Web

---

## Blast in action

<img src="video/ios.gif" alt="Blast on iOS" height="600" />

---

## 🚀 Use Blast today

- Web: https://blast.duckiesfarm.com  
- iOS/macOS: https://apps.apple.com/it/app/blast-open-source-password-mgr/id6742346050  
- Android: https://play.google.com/store/apps/details?id=com.nicoladelfino.blastapp  
- Windows: https://apps.microsoft.com/detail/9nz7l5snvsxx  
- Linux: build from source  

## 🧩 Main Features

- Advanced search and sorting
- Favorites and tags
- Flexible custom fields
- Web credentials, Wi-Fi credentials, and fidelity cards use the field editor to enter the card name.
- Credit card creation with brand selection and automatic titles, such as "Nicola's Visa" or "Nicola's credit card".
- Markdown notes
- Password generator
- QR/barcode support
- Light/dark mode

### Import form another password manager

- KeePass XML (2.x)
- Password Safe XML
- CSV (i.e. 1Password)

## ☁️ Storage: Bring Your Own

Blast does not manage your data.

You can store your vault wherever you want:

- Local file system
- OneDrive
- Dropbox app folder (restricted to the app's folder) or Dropbox full access
- (more providers coming)

👉 You can switch anytime — just move the file.

## 🔒 Security

Blast is designed with a simple principle:

> **Your data is always encrypted before leaving your device.**

### Cryptography

- Encryption: AES-256-CBC (PKCS7)
- Key derivation: PBKDF2 (with salt + iterations in header)

Vault structure:
- Binary header (parameters)
- Encrypted JSON body

Full file specification:  
👉 `docs/file-format.md`


## ⚠️ Threat model

Blast protects your data if:
- your device is secure
- your master password is strong

Blast does **not** protect against:
- compromised devices (malware, keyloggers)
- weak master passwords


## 🛠 Build from source

Requires Flutter 3.50.0 or newer (Dart 3.14.0 or newer). CI uses Flutter 3.50.3.

Android builds use Gradle 9.5.0, Android Gradle Plugin 9.3.1, and Kotlin 2.4.20,
aligned with the Flutter 3.50.3 template. JDK 17 or newer is required.
Keep `android.builtInKotlin=false` and `android.newDsl=false` while
`flutter_platform_alert` still applies the legacy Kotlin Gradle plugin.

```bash
cd code/app/blastapp
flutter pub get
flutter run
```

macOS uses Swift Package Manager for Flutter plugins; CocoaPods is not required.
`window_manager` 0.7.2 or newer avoids the `nativeapi` 0.5.x `Isolate.create`
compilation error on Dart 3.14.

## Cloud provider setup (optional)

If you want to test cloud backends (OneDrive/Dropbox), you may need to register your own OAuth apps and set client IDs.

- Dropbox app folder requires a separate Scoped access / App folder registration and public App Key (`dropboxFolderApplicationId`); keep the existing Full Dropbox registration unchanged. No files are migrated automatically.
- Setup notes: [docs/clouds-setup.md](docs/clouds-setup.md)
- Secrets template: [code/app/blastmodel/lib/secretsToFill.dart](code/app/blastmodel/lib/secretsToFill.dart)

## Privacy

Blast does not run its own servers. Your encrypted vault is stored either locally or in the cloud provider you choose.

See [PRIVACYPOLICY.md](PRIVACYPOLICY.md).

## License

MIT - see [LICENSE](LICENSE).
