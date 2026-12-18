import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Hält alle Daten und speichert sie dauerhaft.
/// Alle Seiten arbeiten nur über diese Klasse. Wenn man später SQLite oder
/// Firebase benutzen möchte, muss nur diese Datei geändert werden.
class Speicher extends ChangeNotifier {
  List<Tisch> tische = [];
  List<Gericht> gerichte = [];
  List<Reservierung> reservierungen = [];

  Future<void> laden() async {
    final prefs = await SharedPreferences.getInstance();
    final t = _lesen(prefs, 'tische', Tisch.fromJson);
    final g = _lesen(prefs, 'gerichte', Gericht.fromJson);
    final r = _lesen(prefs, 'reservierungen', Reservierung.fromJson);

    if (t == null && g == null && r == null) {
      tische = _beispielTische();
      gerichte = _beispielGerichte();
      reservierungen = [];
      await _speichern();
      return;
    }
    tische = t ?? [];
    gerichte = g ?? [];
    reservierungen = r ?? [];
  }

  List<T>? _lesen<T>(
    SharedPreferences prefs,
    String schluessel,
    T Function(Map<String, dynamic>) ausJson,
  ) {
    final text = prefs.getString(schluessel);
    if (text == null) return null;
    try {
      return (jsonDecode(text) as List)
          .map((e) => ausJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _speichern() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tische', jsonEncode(tische.map((e) => e.toJson()).toList()));
    await prefs.setString('gerichte', jsonEncode(gerichte.map((e) => e.toJson()).toList()));
    await prefs.setString(
      'reservierungen',
      jsonEncode(reservierungen.map((e) => e.toJson()).toList()),
    );
  }

  Tisch? tischMitId(String? id) {
    if (id == null) return null;
    for (final t in tische) {
      if (t.id == id) return t;
    }
    return null;
  }

  // --- Tische ---
  Future<void> tischSpeichern(Tisch tisch) async {
    final index = tische.indexWhere((t) => t.id == tisch.id);
    if (index == -1) {
      tische.add(tisch);
    } else {
      tische[index] = tisch;
    }
    tische.sort((a, b) => a.nummer.compareTo(b.nummer));
    await _speichern();
  }

  /// Gibt eine Fehlermeldung zurück, wenn der Tisch nicht gelöscht werden darf.
  String? tischLoeschenFehler(String id, DateTime jetzt) {
    final offen = reservierungen.any((r) => r.tischId == id && !r.beendet(jetzt));
    return offen ? 'Dieser Tisch hat noch offene Reservierungen.' : null;
  }

  Future<void> tischLoeschen(String id) async {
    tische.removeWhere((t) => t.id == id);
    reservierungen =
        reservierungen.map((r) => r.tischId == id ? r.ohneTisch() : r).toList();
    await _speichern();
  }

  // --- Speisekarte ---
  Future<void> gerichtSpeichern(Gericht gericht) async {
    final index = gerichte.indexWhere((g) => g.id == gericht.id);
    if (index == -1) {
      gerichte.add(gericht);
    } else {
      gerichte[index] = gericht;
    }
    await _speichern();
  }

  Future<void> gerichtLoeschen(String id) async {
    gerichte.removeWhere((g) => g.id == id);
    await _speichern();
  }

  // --- Reservierungen ---
  Future<void> reservierungSpeichern(Reservierung reservierung) async {
    final index = reservierungen.indexWhere((r) => r.id == reservierung.id);
    if (index == -1) {
      reservierungen.add(reservierung);
    } else {
      reservierungen[index] = reservierung;
    }
    reservierungen.sort((a, b) => a.zeit.compareTo(b.zeit));
    await _speichern();
  }

  Future<void> statusSetzen(String id, Status status) async {
    final index = reservierungen.indexWhere((r) => r.id == id);
    if (index == -1) return;
    reservierungen[index] = reservierungen[index].mitStatus(status);
    await _speichern();
  }

  Future<void> reservierungLoeschen(String id) async {
    reservierungen.removeWhere((r) => r.id == id);
    await _speichern();
  }

  // --- Beispieldaten beim ersten Start ---
  List<Tisch> _beispielTische() => const [
        Tisch(id: 't1', nummer: 1, plaetze: 2),
        Tisch(id: 't2', nummer: 2, plaetze: 2),
        Tisch(id: 't3', nummer: 3, plaetze: 4),
        Tisch(id: 't4', nummer: 4, plaetze: 4),
        Tisch(id: 't5', nummer: 5, plaetze: 6),
        Tisch(id: 't6', nummer: 6, plaetze: 8),
      ];

  List<Gericht> _beispielGerichte() => const [
        Gericht(id: 'g1', name: 'Tomatensuppe', kategorie: 'Vorspeisen', preis: 5.50, beschreibung: 'Mit frischem Basilikum'),
        Gericht(id: 'g2', name: 'Gemischter Salat', kategorie: 'Vorspeisen', preis: 6.90),
        Gericht(id: 'g3', name: 'Hähnchenbrust mit Reis', kategorie: 'Hauptgerichte', preis: 13.90, beschreibung: 'Mit Gemüse der Saison'),
        Gericht(id: 'g4', name: 'Pasta Arrabbiata', kategorie: 'Hauptgerichte', preis: 10.50, beschreibung: 'Scharfe Tomatensauce'),
        Gericht(id: 'g5', name: 'Schokoladenkuchen', kategorie: 'Desserts', preis: 5.90),
        Gericht(id: 'g6', name: 'Mineralwasser 0,5 l', kategorie: 'Getränke', preis: 2.80),
        Gericht(id: 'g7', name: 'Pfefferminztee', kategorie: 'Getränke', preis: 3.20),
      ];
}
