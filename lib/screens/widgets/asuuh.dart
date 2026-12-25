import 'package:flutter/material.dart';

// butsaah bolomjgui uildliin umnu asuuna, "Тийм" darval true
Future<bool> asuuh(
  BuildContext context, {
  required String garchig,
  required String tailbar,
}) async {
  final hariu = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(garchig),
      content: Text(tailbar),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Үгүй'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Тийм'),
        ),
      ],
    ),
  );
  // gadna n darj haaval null
  return hariu ?? false;
}
