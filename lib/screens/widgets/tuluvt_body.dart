import 'package:flutter/material.dart';

import '../../providers/achaalagch_provider.dart';

// jagsaalt buriin 4 tuluv: aldaa, achaalj bui, hooson, ugugdultei
class TuluvtBody<T> extends StatelessWidget {
  const TuluvtBody({
    super.key,
    required this.provider,
    required this.builder,
    this.hoosonText,
  });

  final AchaalagchProvider<T> provider;
  final Widget Function(T ugugdul) builder;

  // text butsaaval hooson gej uzne
  final String? Function(T ugugdul)? hoosonText;

  @override
  Widget build(BuildContext context) {
    final aldaa = provider.aldaa;
    if (aldaa != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Text(aldaa, textAlign: TextAlign.center),
            TextButton(
              onPressed: provider.dahinOroldoh,
              child: const Text('Дахин оролдох'),
            ),
          ],
        ),
      );
    }
    final ugugdul = provider.ugugdul;
    if (ugugdul == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final hooson = hoosonText?.call(ugugdul);
    if (hooson != null) return Center(child: Text(hooson));
    return builder(ugugdul);
  }
}
