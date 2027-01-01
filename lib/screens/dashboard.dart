import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Sri Murugan Stores')),
        body:
            const Center(child: Text('No sales yet. Create your first bill.')),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: AppButton('New invoice',
                onPressed: () => context.push('/invoice')),
          ),
        ),
      );
}
