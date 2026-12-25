import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_exception.dart';
import '../core/validators.dart';
import '../data/parcel_repository.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../providers/admin_parcel_provider.dart';
import '../providers/admin_parcels_provider.dart';
import '../providers/auth_provider.dart';
import 'widgets/asuuh.dart';
import 'widgets/cargo_app_bar.dart';
import 'widgets/ilgeeh_form.dart';
import 'widgets/parcel_medeelel.dart';
import 'widgets/tuluvt_body.dart';
import 'widgets/tuuh_jagsaalt.dart';

// neg achaa: jin burtgeh, tuluv uragshluulah, tuuh
class AdminParcelScreen extends StatelessWidget {
  const AdminParcelScreen({super.key, required this.parcelId});

  final int parcelId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => AdminParcelProvider(
      context.read<ParcelRepository>(),
      context.read<AuthProvider>().hereglegch!,
      parcelId,
    )..achaalah(),
    child: Builder(
      builder: (context) => Scaffold(
        appBar: const CargoAppBar(garchig: 'Ачааны дэлгэрэнгүй'),
        body: TuluvtBody(
          provider: context.watch<AdminParcelProvider>(),
          builder: (u) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ParcelMedeelel(
                parcel: u.achaa.parcel,
                ezen: '${u.achaa.ezniiNer} · ${u.achaa.ezniiUtas}',
              ),
              if (u.achaa.parcel.status == ParcelStatus.warehouse)
                _JinForm(parcel: u.achaa.parcel),
              const SizedBox(height: 16),
              _UragshluulahTovch(parcel: u.achaa.parcel),
              const SizedBox(height: 24),
              TuuhJagsaalt(tuuh: u.tuuh),
            ],
          ),
        ),
      ),
    ),
  );
}

// zuvhun warehouse tuluvt haragdana
class _JinForm extends StatefulWidget {
  const _JinForm({required this.parcel});

  final Parcel parcel;

  @override
  State<_JinForm> createState() => _JinFormState();
}

class _JinFormState extends State<_JinForm> {
  late final _jin = TextEditingController(
    text: widget.parcel.weightKg?.toString() ?? '',
  );

  @override
  void dispose() {
    _jin.dispose();
    super.dispose();
  }

  Future<void> _burtgeh() async {
    final jagsaalt = context.read<AdminParcelsProvider>();
    await context.read<AdminParcelProvider>().jinBurtgeh(_jin.text);
    // butsahad nuur delgets shine unetei baina
    await jagsaalt.achaalah();
  }

  @override
  Widget build(BuildContext context) => IlgeehForm(
    submitLabel: 'Жин бүртгэх',
    onSubmit: _burtgeh,
    padding: const EdgeInsets.only(top: 16),
    fields: [
      TextFormField(
        controller: _jin,
        decoration: const InputDecoration(labelText: 'Жин (кг)'),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: validateWeight,
      ),
    ],
  );
}

class _UragshluulahTovch extends StatefulWidget {
  const _UragshluulahTovch({required this.parcel});

  final Parcel parcel;

  @override
  State<_UragshluulahTovch> createState() => _UragshluulahTovchState();
}

class _UragshluulahTovchState extends State<_UragshluulahTovch> {
  bool _ilgeejBaina = false;

  Future<void> _uragshluulah(ParcelStatus daraagiin) async {
    final provider = context.read<AdminParcelProvider>();
    final jagsaalt = context.read<AdminParcelsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final tiim = await asuuh(
      context,
      garchig: '«${daraagiin.label}» болгох уу?',
      tailbar: 'Төлөвийг буцаах боломжгүй.',
    );
    if (!tiim || !mounted) return;
    setState(() => _ilgeejBaina = true);
    try {
      await provider.uragshluulah();
      await jagsaalt.achaalah();
    } catch (e) {
      // jishee n jingui achaag teevert gargah gevel end irne
      messenger.showSnackBar(SnackBar(content: Text(aldaaText(e))));
    }
    if (mounted) setState(() => _ilgeejBaina = false);
  }

  @override
  Widget build(BuildContext context) {
    final daraagiin = widget.parcel.status.next;
    if (daraagiin == null) {
      return const Text('Ачааг олгосон', textAlign: TextAlign.center);
    }
    return FilledButton(
      onPressed: _ilgeejBaina ? null : () => _uragshluulah(daraagiin),
      child: Text('«${daraagiin.label}» болгох'),
    );
  }
}
