import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_theme.dart';

class _Stub extends StatelessWidget {
  const _Stub(this.title, this.note);
  final String title, note;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(title),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/'),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTheme.display(48)),
              const SizedBox(height: 12),
              Text(note),
            ],
          ),
        ),
      );
}

/// Phase 2b: search flights, book, my trips, check-in, rebook, cancel.
class PassengerPortalPage extends StatelessWidget {
  const PassengerPortalPage({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Stub('Passenger portal', 'Flight search and booking will live here.');
}

/// Phase 4+: the OCC (flights at risk, gates, crew, aircraft, passenger lookup).
class OpsDashboardPage extends StatelessWidget {
  const OpsDashboardPage({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Stub('Operations control', 'The live OCC dashboard will live here.');
}
