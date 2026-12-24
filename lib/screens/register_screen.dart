import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
import 'widgets/auth_form.dart';
import 'widgets/cargo_app_bar.dart';

// role songoh talbar baihgui, app-aas burtguulsen hun urgelj user
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _ner = TextEditingController();
  final _utas = TextEditingController();
  final _nuutsUg = TextEditingController();

  @override
  void dispose() {
    _ner.dispose();
    _utas.dispose();
    _nuutsUg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CargoAppBar(garchig: 'Бүртгүүлэх'),
      body: AuthForm(
        submitLabel: 'Бүртгүүлэх',
        onSubmit: () => context.read<AuthProvider>().register(
          name: _ner.text,
          phone: _utas.text,
          password: _nuutsUg.text,
        ),
        fields: [
          TextFormField(
            controller: _ner,
            decoration: const InputDecoration(labelText: 'Нэр'),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: validateName,
          ),
          TextFormField(
            controller: _utas,
            decoration: const InputDecoration(labelText: 'Утас'),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: validatePhone,
          ),
          TextFormField(
            controller: _nuutsUg,
            decoration: const InputDecoration(
              labelText: 'Нууц үг',
              helperText: 'Хамгийн багадаа 6 тэмдэгт',
            ),
            obscureText: true,
            validator: validatePassword,
          ),
        ],
      ),
    );
  }
}
