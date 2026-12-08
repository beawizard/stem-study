import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/stem_config.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';
import '../paywall/paywall_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _openFacebook(BuildContext context) async {
    final uri = Uri.parse(StemConfig.current.facebookPageUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Facebook')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final p = app.profile ?? const {};
    final grade = (p['grade_level'] ?? p['grade'] ?? '—').toString();
    final school = (p['school_name'] ?? p['school'] ?? '').toString();
    final until = (p['access_until'] ?? '').toString();

    final initial = app.displayName.isNotEmpty ? app.displayName[0].toUpperCase() : '?';
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        const Center(
          child: Text(
            'Profile Account',
            style: TextStyle(color: MelonColors.brand, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 120,
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFB7E4D8),
              border: Border.all(color: MelonColors.brand, width: 4),
            ),
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: MelonColors.brandDark,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              app.displayName,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            if (grade != '—') ...[
              const SizedBox(width: 8),
              const Icon(Icons.star_rounded, color: MelonColors.accent),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFCCFBF1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Grade $grade', style: const TextStyle(fontWeight: FontWeight.w800, color: MelonColors.brandDark)),
              ),
            ],
          ],
        ),
        if (school.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.account_balance_rounded, size: 16, color: MelonColors.muted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(school, style: const TextStyle(color: MelonColors.muted, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
        if (until.isNotEmpty) ...[
          const SizedBox(height: 14),
          MelonSurface(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  color: app.accessExpired ? MelonColors.danger : MelonColors.brand,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    app.accessExpired ? 'Access expired' : 'Access until $until',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F8EE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    app.accessExpired ? 'Renew' : 'Active',
                    style: const TextStyle(color: MelonColors.ok, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        _tile(
          context,
          icon: Icons.workspace_premium_rounded,
          title: 'Mastery',
          onTap: () async {
            try {
              final items = await app.api.listMastery();
              if (!context.mounted) return;
              await showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => Padding(
                  padding: const EdgeInsets.all(20),
                  child: items.isEmpty
                      ? const Text('No mastery collections yet.')
                      : ListView(
                          shrinkWrap: true,
                          children: [
                            for (final raw in items)
                              ListTile(
                                title: Text(
                                  ((raw as Map)['title'] ??
                                          raw['name'] ??
                                          'Collection')
                                      .toString(),
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                          ],
                        ),
                ),
              );
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
              }
            }
          },
        ),
        _tile(
          context,
          icon: Icons.facebook_rounded,
          title: 'Facebook rewards',
          onTap: () => _openFacebook(context),
        ),
        _tile(
          context,
          icon: Icons.payments_outlined,
          title: 'Subscription / GCash',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PaywallScreen()),
            );
          },
        ),
        _tile(
          context,
          icon: Icons.logout_rounded,
          title: 'Logout',
          danger: true,
          onTap: () => app.signOut(),
        ),
      ],
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MelonSurface(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: danger ? const Color(0xFFFEE2E2) : MelonColors.brand,
            child: Icon(icon, color: danger ? MelonColors.danger : Colors.white),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: danger ? MelonColors.danger : MelonColors.ink,
            ),
          ),
          trailing: Icon(Icons.chevron_right_rounded, color: danger ? MelonColors.danger : MelonColors.muted),
          onTap: onTap,
        ),
      ),
    );
  }
}
