import 'package:flutter/material.dart';

// TODO: login hiisnii daraa role-oor n user, admin 2 home bolgoj salgana
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Карго')),
      body: const Center(child: Text('Ачаа алга')),
    );
  }
}
