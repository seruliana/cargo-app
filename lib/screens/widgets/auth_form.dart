import 'package:material_ui/material_ui.dart';

import '../../core/app_exception.dart';

// login, register 2-iin niitleg heseg:
// validator shalgah, ilgeej bui uyed tovch haah, aldaa haruulah
class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    this.footer,
  });

  final List<Widget> fields;
  final String submitLabel;
  final Future<void> Function() onSubmit;
  final Widget? footer;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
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
    } on AppException catch (e) {
      aldaa = e.message;
    } catch (e) {
      debugPrint('auth: $e');
      aldaa = 'Алдаа гарлаа. Дахин оролдоно уу';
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
        padding: const EdgeInsets.all(24),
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
