# Passwort-Manager – A1 iOS

SwiftUI-Passwort-Manager für iOS 18+ mit Swift 6, Keychain und Face ID.

## Öffnen
1. `PasswortManager.xcodeproj` in Xcode öffnen.
2. Unter **Signing & Capabilities** ein Team auswählen oder Signing auf „Automatically manage signing“ stellen.
3. Ein iPhone-Simulator (iOS 18 oder neuer) auswählen.
4. Mit `Cmd + B` bauen und mit `Cmd + R` starten.

Bundle Identifier: `at.fhjoanneum.passwordmanager`

## Sicherheit
- Titel und Benutzername werden als Metadaten in einem eigenen Keychain-Service gespeichert.
- Das Passwort wird als `kSecClassGenericPassword` in einem separaten Keychain-Service gespeichert.
- Jedes Passwort-Item verwendet `SecAccessControl` mit `kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly` und `.biometryCurrentSet`.
- Beim Lesen wird ein `LAContext` über `kSecUseAuthenticationContext` an die Keychain übergeben. Auf einem echten Gerät zeigt die Keychain selbst die Face-ID-Abfrage.
- Im Simulator wird zusätzlich `evaluatePolicy` verwendet, ausschließlich innerhalb von `#if targetEnvironment(simulator)`, weil der Simulator die Access-Control-Regel nicht wie ein echtes Gerät durchsetzt.
- Passwörter werden nicht in Dateien, UserDefaults oder Logs gespeichert.

## Entscheidung: .biometryCurrentSet oder .userPresence?
Für einen Passwort-Manager ist `.biometryCurrentSet` die strengere Wahl. Ein Passwort bleibt nur lesbar, solange dieselbe biometrische Konfiguration aktiv ist. Wird Face ID neu eingerichtet, wird das geschützte Keychain-Item unlesbar und muss neu angelegt werden. `.userPresence` ist bequemer, weil auch der Gerätecode als Alternative dienen kann, bietet aber eine weniger enge Bindung an die aktuelle biometrische Konfiguration. Deshalb verwendet diese App `.biometryCurrentSet`.

## Einschränkung
Das Projekt wurde als vollständige Quellcode-Vorlage erstellt, konnte hier aber nicht mit Xcode kompiliert oder auf einem echten iPhone getestet werden. Build, Simulator-Verhalten und Signing müssen in Xcode geprüft werden.
