These are the instructions for setting up cloud connections.

# Google Drive setup (integration in progress)

The Google Drive provider is not yet available in Blast's storage picker.
The following Google Cloud configuration is required for the planned
limited-access integration; creating it does not by itself enable the provider.
Google Drive is intended to use Google Picker instead of Blast's folder
browser. Its file and folder picker methods are not yet implemented.

1. Create a project in [Google Cloud](https://console.cloud.google.com/).
2. Enable both the Google Drive API and the Google Picker API.
   - console.cloud.google.com > APIs a & Services > Enable API
      
      - Google Drive API > enable
      - Google Picker API > enable
3. Configure the OAuth consent screen in **Google Auth platform**
     - console.cloud.google.com > APIs a & Services > oauth consent screen > get started
       - App Name: `Blast`
       - user support email: `xxx`
       - Audience: `external`
4. Configure  scope:
      - console.cloud.google.com > APIs a & Services > Data Access > Add scope > `https://www.googleapis.com/auth/drive.file` 
5. Create OAuth client IDs for the platforms being distributed:
   - console.cloud.google.com > APIs a & Services > Credentials > Oauth Client ID
     - Web application: configure authorized JavaScript origins for each web
       deployment and local development origin.
     - Desktop app: use the supported native OAuth redirect for the application.
     - Android: register the application package name and signing certificate
       SHA-1 fingerprints for the builds that will be tested or distributed.
     - iOS: register the application bundle ID and configure the native
       authorization callback for the client.
     - macOS: configure the client and callback appropriate to the native
       authorization implementation.
6. For the web Picker, create an API key restricted to the Google Picker API
   and to the relevant website origins, including `https://docs.google.com/*`
   as required by Google's Picker documentation. Note the project number,
   used as the Picker app ID.
   - console.cloud.google.com > APIs a & Services > Library > Google Picker API > Enable poi Create Credentials
   - Application Restrictions
     - websites
       - `https://docs.google.com/*`
       - `https://blast.duckiesfarm.com/*`
7. Check Google's consent-screen publishing, test-user and verification
   requirements before distributing the app. Do not commit credentials or
   user tokens to the repository.

Google requires different authorization flows on web, desktop and mobile;
the existing Blast callback is not a substitute for configuring them. See
[Drive scopes](https://developers.google.com/workspace/drive/api/guides/api-specific-auth),
[Google Picker for web](https://developers.google.com/workspace/drive/picker/guides/web-picker)
and [Google Picker for desktop and mobile](https://developers.google.com/workspace/drive/picker/guides/desktop-mobile-picker).

# OneDrive FULL ACCESS Setup
Go to Microsoft Entra id > App Registrations > + New Registration
* Name: `blastapp - full access`
* Supported account types: `Personal Microsoft Account Only`
* click [Registrer]

Go to Microsoft Entra id > API permissions > add a permission

* Microsoft Graph
* Select Permisssion: `Files.ReadWrite`
* click [add permission]
  
Go to Microsoft Entra id > App Registrations > all apps > `blastApp`
copy ApplicationId (ClientId) into [secrets.dart](/code/app/blastmodel/lib/secrets.dart) file, in `oneDriveApplicationId` field.

Go to Microsoft Entra id > App Registrations > all apps > `blastApp` > Authentication > platform configurations > add a platform:
* platform: `mobile and desktop`
* redirect URI: `blastapp://auth` 
* click [configure]

Go to Microsoft Entra id > App Registrations > all apps > `blastApp` > Authentication > platform configurations > add a platform:
* platform: `Single-page application`
* redirect URI: `https://blast.duckiesfarm.com/auth-landing.html`  
* redirect URI: `http://localhost:5555/auth-landing.html` (*)
* click [configure]

> (*) this is required only for local debugging. for debug in VS code locally add also the following in `.vscode/launch.json` file

```
{
    "name": "blastapp (web port 5555)",
    "cwd": "blastapp",
    "request": "launch",
    "type": "dart",
    "args": ["-d", "chrome","--web-port", "5555"],
},

```

# OneDrive - single folder access
same as above but with:
* name: blastapp
* Go to Microsoft Entra id > API permissions > add a permission > Microsoft Graph > `Files.ReadWrite.AppFolder`

# Dropbox setup

Blast offers two independent Dropbox connections:

| Provider | Stored identifier | Dropbox registration |
| --- | --- | --- |
| Dropbox full access | `DROPBOX` (existing, preserved) | Existing Scoped access / Full Dropbox app |
| Dropbox app folder | `DROPBOXFOLDER` (new) | Separate Scoped access / App folder app |

Keep the existing Full Dropbox app, App Key, permissions, and configuration unchanged. Existing connections and recent-file entries remain associated with `DROPBOX`. Selecting the app-folder provider does not migrate files or make existing full-access files available in the app folder.

## Separate App folder registration

A maintainer must create and maintain this registration externally in the [Dropbox App Console](https://www.dropbox.com/developers/apps); changing the code or OAuth scopes does not create it.

1. Choose **Create app** > **Scoped access** > **App folder**.
2. Choose a distinct app name and create the app.
3. Under **Permissions**, enable at least:
   - `files.metadata.read`
   - `files.content.read`
   - `files.content.write`
4. Under **Settings**, allow public clients and register the exact redirect URIs used by each build:
   - `blastapp://auth` (native)
   - `https://blast.duckiesfarm.com/auth-landing.html` (production web)
   - `http://localhost:5555/auth-landing.html` (only if local web debugging is used; see the port configuration above)
   - The actual `https://<deployment-domain>/auth-landing.html` URI for every additional deployed web domain in use, including Azure preview or custom domains.

Dropbox enforces the app-folder boundary on its servers through this registration. The API root is the empty string `''`, relative to the app's namespace; do not hardcode an `/Apps/...` path or treat a UI folder filter as access enforcement.
See the [Dropbox OAuth guide, Content Access](https://docs.dropboxapi.com/dropbox-api/docs/oauth) for the distinction between Full Dropbox and App folder registrations.

## App Key and deployment configuration

Use the registration's **App Key**, a public OAuth client identifier, not its client secret. Do not embed a Dropbox client secret in the app or deployment configuration.

- For local builds, copy `code/app/blastmodel/lib/secretsToFill.dart` to the gitignored `secrets.dart`, rename `SecretsToFill` to `Secrets`, and set `dropboxFolderApplicationId` to the new App Key. Its template placeholder is `DROPBOX_FOLDER_APPLICATION_ID`.
- Set the repository Actions secret `DROPBOX_FOLDER_APPLICATION_ID` to that same App Key for **both** deployment workflows: `.github/workflows/deploy-purple-flower.yml` and `.github/workflows/azure-static-web-apps-ashy-bush-0ee900a10.yml`. Both must substitute the placeholder when generating `secrets.dart`.
- Leave `dropboxApplicationId` / `DROPBOX_APPLICATION_ID` pointing to the existing Full Dropbox app.

An empty, unreplaced, or malformed App Folder key is reported when connecting; Blast never falls back to the Full Dropbox key. For account-free automated checks, generate the ignored `secrets.dart` from the template with distinct non-sensitive alphanumeric test keys and use mocked OAuth/API calls.

The providers keep separate OAuth instances and recent-file identifiers, even for identical paths. Biometric data is reused only when its saved `CloudId` exactly matches the selected provider, for Dropbox, OneDrive, local storage, and other providers alike. Missing, invalid, or mismatched bindings are treated as unavailable biometric data, without provider-specific exceptions or migration. Previously saved entries without `CloudId` are no longer valid: unlock normally (authorizing the cloud provider if needed) and enable biometric access again. Secure storage still holds a single biometric entry, so switching providers may require saving biometric data again. Vault files, serialized model classes, recent files, and the platform keychain storage name are unchanged.

Before release, the maintainer must check the new registration's linked test accounts, development-mode user restrictions, and distribution/production approval requirements in Dropbox. An App Key alone does not establish that other users can authorize the app.

## Maintainer verification pending

No live Dropbox testing has been performed for this change. Using authorized test accounts, a maintainer must verify:

- Web and native login for each provider, including the configured redirects.
- Creating, reopening, and editing a vault; recent-file reopening; and browsing/using subfolders.
- Real API requests outside the app folder are denied or inaccessible under app-folder authorization, not merely hidden by the UI.
- Cached listings and credentials are isolated between providers and cleared appropriately on logout.
- Biometric reopening uses the selected provider's credentials; denied consent, cancellation, and revoked credentials do not switch access contexts.
- Existing Full Dropbox login, files, recent entries, and other legacy behavior remain unchanged; no file migration occurs.
