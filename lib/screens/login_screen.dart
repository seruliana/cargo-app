import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router.dart';
import '../core/validators.dart';
import '../providers/auth_provider.dart';
import 'widgets/auth_form.dart';
import 'widgets/cargo_app_bar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _utas = TextEditingController();
  final _nuutsUg = TextEditingController();

  @override
  void dispose() {
    _utas.dispose();
    _nuutsUg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CargoAppBar(garchig: 'Нэвтрэх'),
      body: AuthForm(
        submitLabel: 'Нэвтрэх',
        // amjilttai bol router uuruu nuur delgets ruu shiljuulne
        onSubmit: () =>
            context.read<AuthProvider>().login(_utas.text, _nuutsUg.text),
        fields: [
          TextFormField(
            controller: _utas,
            decoration: const InputDecoration(labelText: 'Утас'),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: validatePhone,
          ),
          TextFormField(
            controller: _nuutsUg,
            decoration: const InputDecoration(labelText: 'Нууц үг'),
            obscureText: true,
            validator: validatePassword,
          ),
        ],
        footer: TextButton(
          onPressed: () => context.go(Routes.register),
          child: const Text('Бүртгэлгүй юу? Бүртгүүлэх'),
        ),
      ),
    );
  }
}
