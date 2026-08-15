import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/chart_data.dart';
import '../services/astrology_service.dart';
import '../widgets/kundali_chart.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  final BirthProfile profile;
  const HomeScreen({super.key, required this.profile});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<ChartBundle> _bundleFuture;

  @override
  void initState() {
    super.initState();
    _bundleFuture = AstrologyService.generateKundali(widget.profile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.profile.name}\'s Chart')),
      body: SafeArea(
        child: FutureBuilder<ChartBundle>(
          future: _bundleFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppColors.gold),
                      SizedBox(height: 16),
                      Text('Reading the sky at your birth...'),
                    ],
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              return _ErrorState(
                message: snapshot.error.toString(),
                onRetry: () => setState(() {
                  _bundleFuture = AstrologyService.generateKundali(widget.profile);
                }),
              );
            }

            final bundle = snapshot.data!;
            return _ChartContent(profile: widget.profile, bundle: bundle);
          },
        ),
      ),
    );
  }
}

class _ChartContent extends StatelessWidget {
  final BirthProfile profile;
  final ChartBundle bundle;
  const _ChartContent({required this.profile, required this.bundle});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasDoshas = bundle.doshas != null &&
        !(bundle.doshas is List && (bundle.doshas as List).isEmpty);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 8),
          KundaliChart(planets: bundle.planets, size: 300),
          const SizedBox(height: 10),
          Text(bundle.resolvedPlace, style: textTheme.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: 28),

          Align(
            alignment: Alignment.centerLeft,
            child: Text('CURRENT DASHA', style: textTheme.labelSmall),
          ),
          const SizedBox(height: 8),
          _InfoCard(
            title: _dashaSummary(bundle.dashaPeriods),
            subtitle: 'This governs the broad theme of the current life period — see the chat for how it applies to a specific question.',
          ),
          const SizedBox(height: 16),

          Align(
            alignment: Alignment.centerLeft,
            child: Text('TODAY\'S TRANSIT', style: textTheme.labelSmall),
          ),
          const SizedBox(height: 8),
          _InfoCard(
            title: _transitSummary(bundle.transits),
            subtitle: 'What\'s active in the sky right now, relative to your chart.',
          ),

          if (hasDoshas) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('NOTED IN YOUR CHART', style: textTheme.labelSmall),
            ),
            const SizedBox(height: 8),
            _InfoCard(
              title: 'Dosha detected',
              subtitle: 'Ask Graha about this in chat for what it actually means for you — most doshas are manageable, not alarming.',
            ),
          ],

          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const Text('Ask Graha a question'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(profile: profile, bundle: bundle),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // These read defensively since the exact Prokerala response shape should
  // be confirmed against their live docs — adjust the key paths once you have
  // a real response sample.
  String _dashaSummary(Map<String, dynamic>? dasha) {
    if (dasha == null) return 'Dasha data unavailable';
    final current = dasha['current'] ?? dasha['dasha_periods']?[0];
    final lord = current?['planet'] ?? current?['name'] ?? 'Unknown';
    return '$lord Mahadasha';
  }

  String _transitSummary(Map<String, dynamic>? transits) {
    if (transits == null) return 'Transit data unavailable';
    return 'Active planetary transits today';
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  const _InfoCard({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.midnight2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleLarge?.copyWith(fontSize: 16)),
          const SizedBox(height: 6),
          Text(subtitle, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.sindoor, size: 32),
            const SizedBox(height: 12),
            Text(
              'Couldn\'t reach the backend.\n$message',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
