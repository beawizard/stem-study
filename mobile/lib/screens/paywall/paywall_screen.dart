import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/stem_config.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  final _ref = TextEditingController();
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _ref.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ref = _ref.text.trim();
    if (ref.isEmpty) {
      setState(() => _message = 'Enter your GCash reference number.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await context.read<AppState>().api.submitPayment({
        'reference': ref,
        'gcash_reference': ref,
        'amount_php': StemConfig.current.monthlyPricePhp,
      });
      if (!mounted) return;
      setState(() => _message = 'Submitted! An admin will verify your payment.');
      await context.read<AppState>().refreshProfile();
    } catch (e) {
      if (!mounted) return;
      setState(() => _message = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = StemConfig.current;
    return Scaffold(
      appBar: AppBar(title: const Text('Continue learning')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(child: RocketMark(size: 120)),
          const SizedBox(height: 8),
          Text(
            'Keep learning for ₱${cfg.monthlyPricePhp}/month',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Send GCash to ${cfg.gcashMerchant}, then paste your reference number below.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: MelonColors.muted,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _ref,
            decoration: const InputDecoration(
              labelText: 'GCash reference number',
              prefixIcon: Icon(Icons.receipt_long_outlined),
            ),
          ),
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(
              _message!,
              style: TextStyle(
                color: _message!.startsWith('Submitted')
                    ? MelonColors.ok
                    : MelonColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Submit payment'),
          ),
        ],
      ),
    );
  }
}
