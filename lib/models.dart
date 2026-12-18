/// Öffnungszeiten für Reservierungen (volle Stunden).
const int oeffnung = 11;
const int schluss = 22;

/// So lange ist ein Tisch pro Reservierung belegt.
const Duration aufenthalt = Duration(hours: 2);

/// Kategorien der Speisekarte.
const List<String> kategorien = ['Vorspeisen', 'Hauptgerichte', 'Desserts', 'Getränke'];

enum DialogAktion { loeschen }

enum Status { bestaetigt, eingecheckt, nichtErschienen, storniert }

extension StatusInfo on Status {
  String get text => switch (this) {
        Status.bestaetigt => 'Bestätigt',
        Status.eingecheckt => 'Eingecheckt',
        Status.nichtErschienen => 'Nicht erschienen',
        Status.storniert => 'Storniert',
      };

  /// Die Reservierung zählt noch (Tisch ist reserviert oder besetzt).
  bool get aktiv => this == Status.bestaetigt || this == Status.eingecheckt;
}

class Tisch {
  const Tisch({required this.id, required this.nummer, required this.plaetze});

  final String id;
  final int nummer;
  final int plaetze;

  Map<String, dynamic> toJson() => {'id': id, 'nummer': nummer, 'plaetze': plaetze};

  factory Tisch.fromJson(Map<String, dynamic> json) => Tisch(
        id: json['id'] as String,
        nummer: json['nummer'] as int,
        plaetze: json['plaetze'] as int,
      );
}

class Gericht {
  const Gericht({
    required this.id,
    required this.name,
    required this.kategorie,
    required this.preis,
    this.beschreibung = '',
    this.verfuegbar = true,
  });

  final String id;
  final String name;
  final String kategorie;
  final double preis;
  final String beschreibung;
  final bool verfuegbar;

  Gericht mitVerfuegbarkeit(bool wert) => Gericht(
        id: id,
        name: name,
        kategorie: kategorie,
        preis: preis,
        beschreibung: beschreibung,
        verfuegbar: wert,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kategorie': kategorie,
        'preis': preis,
        'beschreibung': beschreibung,
        'verfuegbar': verfuegbar,
      };

  factory Gericht.fromJson(Map<String, dynamic> json) => Gericht(
        id: json['id'] as String,
        name: json['name'] as String,
        kategorie: json['kategorie'] as String,
        preis: (json['preis'] as num).toDouble(),
        beschreibung: (json['beschreibung'] as String?) ?? '',
        verfuegbar: (json['verfuegbar'] as bool?) ?? true,
      );
}

class Reservierung {
  const Reservierung({
    required this.id,
    required this.name,
    required this.telefon,
    required this.personen,
    required this.zeit,
    this.notiz = '',
    this.tischId,
    this.status = Status.bestaetigt,
  });

  final String id;
  final String name;
  final String telefon;
  final int personen;
  final DateTime zeit;
  final String notiz;
  final String? tischId;
  final Status status;

  Reservierung mitStatus(Status neu) => Reservierung(
        id: id,
        name: name,
        telefon: telefon,
        personen: personen,
        zeit: zeit,
        notiz: notiz,
        tischId: tischId,
        status: neu,
      );

  Reservierung ohneTisch() => Reservierung(
        id: id,
        name: name,
        telefon: telefon,
        personen: personen,
        zeit: zeit,
        notiz: notiz,
        tischId: null,
        status: status,
      );

  /// Die Reservierung ist abgeschlossen oder nicht mehr aktiv.
  bool beendet(DateTime jetzt) => !status.aktiv || zeit.add(aufenthalt).isBefore(jetzt);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'telefon': telefon,
        'personen': personen,
        'zeit': zeit.toIso8601String(),
        'notiz': notiz,
        'tischId': tischId,
        'status': status.name,
      };

  factory Reservierung.fromJson(Map<String, dynamic> json) => Reservierung(
        id: json['id'] as String,
        name: json['name'] as String,
        telefon: json['telefon'] as String,
        personen: json['personen'] as int,
        zeit: DateTime.parse(json['zeit'] as String),
        notiz: (json['notiz'] as String?) ?? '',
        tischId: json['tischId'] as String?,
        status: Status.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => Status.bestaetigt,
        ),
      );
}

String _zweiStellig(int n) => n.toString().padLeft(2, '0');

String datumText(DateTime d) =>
    '${_zweiStellig(d.day)}.${_zweiStellig(d.month)}.${d.year}';

String zeitText(DateTime d) => '${_zweiStellig(d.hour)}:${_zweiStellig(d.minute)}';

String preisText(double preis) => '${preis.toStringAsFixed(2).replaceAll('.', ',')} €';
