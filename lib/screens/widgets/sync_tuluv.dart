import 'package:flutter/material.dart';

import '../../providers/jagsaalt_provider.dart';

// jagsaaltiin deer: internetgui, esvel server bichiltiig avaagui gedgiig helne
class SyncAnhaaruulga extends StatelessWidget {
  const SyncAnhaaruulga({super.key, required this.provider});

  final JagsaaltProvider<Object?> provider;

  @override
  Widget build(BuildContext context) {
    final tatgalzsan = provider.tatgalzsan;
    final syncAldaa = provider.syncAldaa;
    return Column(
      children: [
        if (tatgalzsan != null)
          _Mur(
            text: 'Хадгалагдсангүй. $tatgalzsan',
            onHaah: provider.tatgalzsaniigHaah,
          ),
        if (syncAldaa != null)
          _Mur(text: '$syncAldaa. Утсанд хадгалсан өгөгдлийг харуулж байна.')
        else if (provider.internetgui)
          const _Mur(
            text: 'Интернэтгүй байна. Өөрчлөлт холбогдмогц илгээгдэнэ.',
          ),
      ],
    );
  }
}

class _Mur extends StatelessWidget {
  const _Mur({required this.text, this.onHaah});

  final String text;
  final VoidCallback? onHaah;

  @override
  Widget build(BuildContext context) {
    final ungu = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: ungu.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: TextStyle(color: ungu.onErrorContainer)),
          ),
          if (onHaah != null)
            IconButton(
              tooltip: 'Хаах',
              onPressed: onHaah,
              icon: Icon(Icons.close, color: ungu.onErrorContainer),
            ),
        ],
      ),
    );
  }
}
