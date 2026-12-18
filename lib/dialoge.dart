import 'package:flutter/material.dart';

/// Fragt nach einer Bestätigung. Gibt true zurück, wenn bestätigt wurde.
Future<bool> bestaetigen(
  BuildContext context, {
  required String titel,
  required String text,
  required String knopf,
}) async {
  final antwort = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titel),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(knopf),
        ),
      ],
    ),
  );
  return antwort ?? false;
}

void meldung(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
