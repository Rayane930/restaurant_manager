import 'models.dart';

/// Zwei Reservierungen überschneiden sich, wenn ihre Aufenthaltszeiten sich berühren.
bool ueberschneidung(DateTime a, DateTime b) =>
    a.isBefore(b.add(aufenthalt)) && b.isBefore(a.add(aufenthalt));

/// Ist der Tisch zu dieser Zeit frei?
/// Mit [ausser] lässt man eine Reservierung weg (beim Bearbeiten).
bool tischFrei(
  Tisch tisch,
  DateTime zeit,
  List<Reservierung> alle, {
  String? ausser,
}) {
  for (final r in alle) {
    if (r.id == ausser || r.tischId != tisch.id || !r.status.aktiv) continue;
    if (ueberschneidung(r.zeit, zeit)) return false;
  }
  return true;
}

/// Alle freien Tische mit genug Plätzen, der kleinste passende Tisch zuerst.
List<Tisch> freieTische(
  List<Tisch> tische,
  DateTime zeit,
  int personen,
  List<Reservierung> alle, {
  String? ausser,
}) {
  final liste = tische
      .where((t) => t.plaetze >= personen && tischFrei(t, zeit, alle, ausser: ausser))
      .toList();
  liste.sort((a, b) {
    final vergleich = a.plaetze.compareTo(b.plaetze);
    return vergleich != 0 ? vergleich : a.nummer.compareTo(b.nummer);
  });
  return liste;
}

/// Ist der Tisch gerade besetzt oder reserviert (jetzt innerhalb der Aufenthaltszeit)?
bool tischBelegtJetzt(Tisch tisch, List<Reservierung> alle, DateTime jetzt) {
  for (final r in alle) {
    if (r.tischId != tisch.id || !r.status.aktiv) continue;
    if (!r.zeit.isAfter(jetzt) && r.zeit.add(aufenthalt).isAfter(jetzt)) return true;
  }
  return false;
}

class Kennzahlen {
  const Kennzahlen({
    required this.gesamt,
    required this.proStatus,
    required this.noShowQuote,
    required this.gaesteProStunde,
    required this.gaesteProTag,
  });

  final int gesamt;
  final Map<Status, int> proStatus;

  /// Anteil „Nicht erschienen“ an allen Gästen, die kommen sollten (0 bis 1).
  final double noShowQuote;

  /// Gäste pro Uhrzeit (ohne stornierte Reservierungen).
  final Map<int, int> gaesteProStunde;

  /// Gäste (aktive Reservierungen) für heute und die nächsten 6 Tage.
  final Map<DateTime, int> gaesteProTag;
}

Kennzahlen berechneKennzahlen(List<Reservierung> liste, DateTime jetzt) {
  final Map<Status, int> proStatus = {for (final s in Status.values) s: 0};
  final Map<int, int> proStunde = {for (var h = oeffnung; h <= schluss; h++) h: 0};
  final Map<DateTime, int> proTag = {
    for (var i = 0; i < 7; i++) DateTime(jetzt.year, jetzt.month, jetzt.day + i): 0,
  };

  for (final r in liste) {
    proStatus[r.status] = proStatus[r.status]! + 1;
    if (r.status != Status.storniert && proStunde.containsKey(r.zeit.hour)) {
      proStunde[r.zeit.hour] = proStunde[r.zeit.hour]! + r.personen;
    }
    final tag = DateTime(r.zeit.year, r.zeit.month, r.zeit.day);
    if (r.status.aktiv && proTag.containsKey(tag)) {
      proTag[tag] = proTag[tag]! + r.personen;
    }
  }

  final nein = proStatus[Status.nichtErschienen]!;
  final gekommen = proStatus[Status.eingecheckt]!;
  final nenner = nein + gekommen;

  return Kennzahlen(
    gesamt: liste.length,
    proStatus: proStatus,
    noShowQuote: nenner == 0 ? 0 : nein / nenner,
    gaesteProStunde: proStunde,
    gaesteProTag: proTag,
  );
}
