# Android release signing

Release builds no longer use the Android debug key. Configure a private upload
keystore locally before producing an installable or distributable release.

## Create a local keystore

From the repository root in PowerShell:

```powershell
keytool -genkey -v -keystore android\app\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Keep the keystore and its passwords private. Create `android\key.properties`
with the following values, replacing the placeholders locally:

```properties
storeFile=upload-keystore.jks
storePassword=REPLACE_WITH_STORE_PASSWORD
keyAlias=upload
keyPassword=REPLACE_WITH_KEY_PASSWORD
```

`storeFile` is resolved relative to `android\app`. Both the properties file and
keystore extensions are ignored by Git. Never commit either file.

## Build

```powershell
flutter build apk --release
```

For Google Play App Bundle output:

```powershell
flutter build appbundle --release
```

If `android\key.properties` is absent, Gradle still compiles the release
variant but produces an **unsigned** artifact and prints a warning. A partially
populated properties file fails the build with an explicit error. Do not
distribute an unsigned artifact; signing must be configured first.

Back up the keystore and passwords securely. Losing them can prevent future
updates from being signed with the same upload identity.
