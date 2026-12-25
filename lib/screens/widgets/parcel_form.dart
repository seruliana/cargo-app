import 'package:flutter/material.dart';

import '../../core/validators.dart';
import '../../models/parcel.dart';
import 'ilgeeh_form.dart';

// achaa nemeh, zasah 2 delgetsiin form
class ParcelForm extends StatefulWidget {
  const ParcelForm({
    super.key,
    required this.submitLabel,
    required this.onSubmit,
    this.parcel,
  });

  // zasah uyed huuchin utguud, nemeh uyed null
  final Parcel? parcel;
  final String submitLabel;
  final Future<void> Function(String trackCode, String tailbar) onSubmit;

  @override
  State<ParcelForm> createState() => _ParcelFormState();
}

class _ParcelFormState extends State<ParcelForm> {
  late final _trackCode = TextEditingController(text: widget.parcel?.trackCode);
  late final _tailbar = TextEditingController(text: widget.parcel?.description);

  @override
  void dispose() {
    _trackCode.dispose();
    _tailbar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IlgeehForm(
    submitLabel: widget.submitLabel,
    onSubmit: () => widget.onSubmit(_trackCode.text, _tailbar.text),
    fields: [
      TextFormField(
        controller: _trackCode,
        decoration: const InputDecoration(
          labelText: 'Трак код',
          helperText: '8–20 латин үсэг, тоо',
        ),
        textCapitalization: TextCapitalization.characters,
        autocorrect: false,
        textInputAction: TextInputAction.next,
        validator: validateTrackCode,
      ),
      TextFormField(
        controller: _tailbar,
        decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
        textCapitalization: TextCapitalization.sentences,
        validator: validateDescription,
      ),
    ],
  );
}
