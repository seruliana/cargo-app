import 'package:flutter/material.dart';

import '../../providers/jagsaalt_provider.dart';

// AppBar deerh "shinechleh" tovch, tatah zuur ergeldene
class ShinechlehTovch extends StatelessWidget {
  const ShinechlehTovch({super.key, required this.provider});

  final JagsaaltProvider<Object?> provider;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Шинэчлэх',
    onPressed: provider.tatajBaina ? null : provider.shinechleh,
    icon: provider.tatajBaina
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          )
        : const Icon(Icons.refresh),
  );
}

// server-ees tataj chadaagui bol huuchin ugugdul gedgiig medegdene
class SyncAnhaaruulga extends StatelessWidget {
  const SyncAnhaaruulga({super.key, required this.provider});

  final JagsaaltProvider<Object?> provider;

  @override
  Widget build(BuildContext context) {
    final aldaa = provider.syncAldaa;
    if (aldaa == null) return const SizedBox.shrink();
    final ungu = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: ungu.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        '$aldaa. Утсанд хадгалсан өгөгдлийг харуулж байна.',
        style: TextStyle(color: ungu.onErrorContainer),
      ),
    );
  }
}
