import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router.dart';
import '../core/validators.dart';
import '../providers/user_parcels_provider.dart';
import 'widgets/cargo_app_bar.dart';
import 'widgets/ilgeeh_form.dart';

class AddParcelScreen extends StatefulWidget {
  const AddParcelScreen({super.key});

  @override
  State<AddParcelScreen> createState() => _AddParcelScreenState();
}

class _AddParcelScreenState extends State<AddParcelScreen> {
  final _trackCode = TextEditingController();
  final _tailbar = TextEditingController();

  @override
  void dispose() {
    _trackCode.dispose();
    _tailbar.dispose();
    super.dispose();
  }

  Future<void> _nemeh() async {
    await context.read<UserParcelsProvider>().nemeh(
      trackCode: _trackCode.text,
      tailbar: _tailbar.text,
    );
    if (mounted) context.go(Routes.user);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CargoAppBar(garchig: 'Ачаа нэмэх'),
      body: IlgeehForm(
        submitLabel: 'Нэмэх',
        onSubmit: _nemeh,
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
      ),
    );
  }
}
