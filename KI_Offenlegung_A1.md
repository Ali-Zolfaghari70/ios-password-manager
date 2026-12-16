# KI-Offenlegung – A1 iOS Passwort-Manager

**Verwendetes KI-Tool:** ChatGPT (OpenAI)

## 1. Einsatz von künstlicher Intelligenz

Ich habe ChatGPT während der Planung und Entwicklung dieses Projekts als technische Unterstützung verwendet.

Die Unterstützung betraf folgende Bereiche:

**Projektstruktur und Architektur**

- Unterstützung bei der Planung der App-Struktur und der Aufteilung in Swift-Dateien.
- Vorschläge zur Trennung von Benutzeroberfläche, Geschäftslogik und Datenspeicherung.

**Swift und SwiftUI**

- Unterstützung bei der Erstellung und Anpassung der SwiftUI-Oberflächen.
- Hilfe bei der Navigation, bei Formularen und bei der Darstellung der gespeicherten Passworteinträge.
- Unterstützung bei der Verwendung von Swift Concurrency und Observation.

**Keychain und Face ID**

- Unterstützung bei der Verwendung der iOS-Keychain zur sicheren Speicherung von Passwörtern.
- Erklärung und Implementierungsvorschläge für `SecAccessControl` und `.biometryCurrentSet`.
- Unterstützung bei der Verbindung von `LAContext`, Face ID und Keychain.
- Hilfe bei der Behandlung von erfolgreicher, abgebrochener und fehlgeschlagener Authentifizierung.

**Fehlerbehandlung und Tests**

- Unterstützung bei der Strukturierung der Fehlerbehandlung.
- Vorschläge für Unit-Tests zur Eingabevalidierung und zur Behandlung von Keychain-Fehlern.

**Dokumentation und Fehleranalyse**

- Unterstützung bei der Erstellung und Verbesserung der README-Datei und der technischen Dokumentation.
- Hilfe bei der Analyse von Build-, Simulator- und Laufzeitproblemen.

## 2. Eigene Arbeit und Überprüfung

Ich habe die vorgeschlagenen Lösungen in das Xcode-Projekt übernommen, die App in Xcode gebaut und im iOS-Simulator ausgeführt.

Ich habe insbesondere:

- die App gestartet und die Benutzeroberfläche überprüft,
- das Hinzufügen und Speichern von Einträgen getestet,
- die Speicherung nach einem Neustart überprüft,
- die Face-ID-Authentifizierung mit erfolgreicher und abgebrochener Anmeldung getestet,
- die Unit-Tests ausgeführt und die Ergebnisse kontrolliert,
- das Projekt auf GitHub hochgeladen.

## 3. Verantwortung

ChatGPT wurde als unterstützendes Werkzeug verwendet. Die vorgeschlagenen Lösungen wurden von mir in das Projekt übernommen und überprüft. Ich bin für die abgegebene Implementierung, die Tests und die Dokumentation verantwortlich.
