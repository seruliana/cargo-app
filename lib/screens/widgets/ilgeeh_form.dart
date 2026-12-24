import 'package:flutter/material.dart';

import '../../core/app_exception.dart';

// login, register, achaa nemeh, jin burtgeh form-iin niitleg heseg:
// validator shalgah, ilgeej bui uyed tovch haah, aldaa haruulah
class IlgeehForm extends StatefulWidget {
  const IlgeehForm({
    super.key,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    this.footer,
    this.padding = const EdgeInsets.all(24),
  });

  final List<Widget> fields;
  final String submitLabel;
  final Future<void> Function() onSubmit;
  final Widget? footer;
  final EdgeInsets padding;

  @override
  State<IlgeehForm> createState() => _IlgeehFormState();
}

class _IlgeehFormState extends State<IlgeehForm> {
  final _formKey = GlobalKey<FormState>();
  bool _ilgeejBaina = false;
  String? _aldaa;

  Future<void> _ilgeeh() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _ilgeejBaina = true;
      _aldaa = null;
    });
    String? aldaa;
    try {
      await widget.onSubmit();
    } catch (e) {
      aldaa = aldaaText(e);
    }
    // amjilttai bol router ene delgetsiig haasan baij bolno
    if (!mounted) return;
    setState(() {
      _ilgeejBaina = false;
      _aldaa = aldaa;
    });
  }

  @override
  Widget build(BuildContext context) {
    final aldaa = _aldaa;
    return SafeArea(
      child: SingleChildScrollView(
        padding: widget.padding,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              ...widget.fields,
              if (aldaa != null)
                Text(
                  aldaa,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              FilledButton(
                onPressed: _ilgeejBaina ? null : _ilgeeh,
                child: Text(
                  _ilgeejBaina ? 'Түр хүлээнэ үү…' : widget.submitLabel,
                ),
              ),
              ?widget.footer,
            ],
          ),
        ),
      ),
    );
  }
}
