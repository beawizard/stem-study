/// Runtime config — mirrors `window.STEM_CONFIG` from the web SPA.
/// Defaults point at **dev**. Override with `--dart-define=STEM_ENV=prod`.
class StemConfig {
  const StemConfig({
    required this.apiUrl,
    required this.userPoolId,
    required this.userPoolClientId,
    required this.region,
    required this.facebookPageUrl,
    required this.gcashMerchant,
    required this.monthlyPricePhp,
  });

  final String apiUrl;
  final String userPoolId;
  final String userPoolClientId;
  final String region;
  final String facebookPageUrl;
  final String gcashMerchant;
  final int monthlyPricePhp;

  static const env = String.fromEnvironment('STEM_ENV', defaultValue: 'dev');

  static StemConfig get current => env == 'prod' ? prod : dev;

  static const dev = StemConfig(
    apiUrl: 'https://6bg1skwdm6.execute-api.ap-southeast-1.amazonaws.com',
    userPoolId: 'ap-southeast-1_h3BqT4uTs',
    userPoolClientId: '58jh5ljjcnp3pmjccj9tu895gm',
    region: 'ap-southeast-1',
    facebookPageUrl: 'https://www.facebook.com/profile.php?id=61592589455670',
    gcashMerchant: '09XX-XXX-XXXX',
    monthlyPricePhp: 99,
  );

  static const prod = StemConfig(
    apiUrl: 'https://exzb4p1zb4.execute-api.ap-southeast-1.amazonaws.com',
    userPoolId: 'ap-southeast-1_360K0Xuhb',
    userPoolClientId: '4jgeefkdt04gc830oklorsghg5',
    region: 'ap-southeast-1',
    facebookPageUrl: 'https://www.facebook.com/profile.php?id=61592589455670',
    gcashMerchant: '09XX-XXX-XXXX',
    monthlyPricePhp: 99,
  );
}
