import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_exception.dart';
import '../core/format.dart';
import '../core/validators.dart';
import '../data/parcel_repository.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../providers/admin_parcel_provider.dart';
import '../providers/admin_parcels_provider.dart';
import '../providers/auth_provider.dart';
import 'widgets/cargo_app_bar.dart';
import 'widgets/ilgeeh_form.dart';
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
              _Medeelel(achaa: u.achaa),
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

class _Medeelel extends StatelessWidget {
  const _Medeelel({required this.achaa});

  final EzentelParcel achaa;

  @override
  Widget build(BuildContext context) {
    final parcel = achaa.parcel;
    final jin = parcel.weightKg;
    final une = parcel.price;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              parcel.trackCode,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(parcel.description),
            Text('Эзэн: ${achaa.ezniiNer} · ${achaa.ezniiUtas}'),
            Text('Төлөв: ${parcel.status.label}'),
            Text('Жин: ${jin == null ? 'бүртгээгүй' : jinText(jin)}'),
            Text('Үнэ: ${une == null ? 'бодогдоогүй' : tugrug(une)}'),
          ],
        ),
      ),
    );
  }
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

  // butsaah bolomjgui uildel tul ehleed asuuna
  Future<bool> _asuuh(ParcelStatus daraagiin) async {
    final hariu = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('«${daraagiin.label}» болгох уу?'),
        content: const Text('Төлөвийг буцаах боломжгүй.'),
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
    return hariu ?? false;
  }

  Future<void> _uragshluulah(ParcelStatus daraagiin) async {
    final provider = context.read<AdminParcelProvider>();
    final jagsaalt = context.read<AdminParcelsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    if (!await _asuuh(daraagiin) || !mounted) return;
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
