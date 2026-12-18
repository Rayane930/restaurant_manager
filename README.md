# Restaurant Manager – Flutter App

Eine mobile App mit **Flutter** zur Verwaltung eines kleinen Restaurants: Reservierungen mit automatischer Tischzuweisung, Tischplan, Speisekarte und Statistik.

## Funktionen

**Reservierungen**
- Anlegen, bearbeiten, stornieren und löschen
- Status: Bestätigt, Eingecheckt, Nicht erschienen, Storniert
- Automatische Tischzuweisung: der kleinste passende freie Tisch wird gewählt (oder man wählt selbst)
- Prüfungen: Pflichtfelder, Öffnungszeiten (11:00 bis 22:00 Uhr), keine Zeit in der Vergangenheit, kein Tisch doppelt belegt (Aufenthaltsdauer 2 Stunden)
- Listen „Bevorstehend“ und „Verlauf“, Übersicht „Heute“

**Tische**
- Tische mit Nummer und Plätzen verwalten
- Anzeige, ob ein Tisch gerade frei oder belegt ist
- Ein Tisch mit offenen Reservierungen kann nicht gelöscht werden

**Speisekarte**
- Gerichte nach Kategorien (Vorspeisen, Hauptgerichte, Desserts, Getränke)
- Preis, Beschreibung, Verfügbarkeit per Schalter („ausverkauft“)

**Statistik**
- Anzahl der Reservierungen pro Status und No-Show-Quote
- Gäste der nächsten 7 Tage
- Beliebte Uhrzeiten

**Sonstiges**
- Heller und dunkler Modus (folgt dem Gerät)
- Daten bleiben nach dem Schließen der App erhalten (`shared_preferences`)

## Screenshots
_Hier Screenshots einfügen, zum Beispiel `screenshots/reservierungen.png`, `screenshots/tische.png`, `screenshots/statistik.png`._

## Starten

Voraussetzung: [Flutter](https://docs.flutter.dev/get-started/install) ist installiert.

```bash
git clone https://github.com/Rayane930/restaurant_manager.git
cd restaurant-manager
flutter create .      # erzeugt die Ordner android/, ios/, web/ (einmalig)
flutter pub get
flutter run -d chrome   # oder ein angeschlossenes Gerät
```

Tests ausführen:
```bash
flutter test test/logik_test.dart
```

## Projektstruktur
- `lib/main.dart`: Start der App, Theme und Navigation
- `lib/models.dart`: Datenmodelle (Tisch, Gericht, Reservierung, Status)
- `lib/logik.dart`: Geschäftslogik (freie Tische, Überschneidungen, Kennzahlen), ohne Oberfläche und gut testbar
- `lib/speicher.dart`: Daten laden und speichern (eine zentrale Stelle)
- `lib/seiten/`: die vier Bereiche der App und das Reservierungsformular
- `test/logik_test.dart`: Unit-Tests für die Logik

## Was ich dabei gelernt habe
- Aufbau einer größeren Flutter-App mit mehreren Seiten und `NavigationBar`
- Zustand mit `ChangeNotifier` und `ListenableBuilder`
- Trennung von Oberfläche, Logik und Datenspeicherung
- Geschäftsregeln umsetzen (Tischbelegung, Öffnungszeiten, No-Show-Quote)
- Formulare mit Validierung, Dialoge, Datum- und Zeitauswahl
- Unit-Tests für die Logik schreiben

## Mögliche Erweiterungen
- SQLite oder Firebase statt `shared_preferences` (nur `speicher.dart` muss geändert werden)
- Login für Mitarbeiter
- Vorbestellung von Gerichten zur Reservierung
- Benachrichtigung vor einer Reservierung
