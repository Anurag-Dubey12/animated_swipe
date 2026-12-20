abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const deities = '/deities';
  static const jaap = '/jaap';
  static const library = '/library';
  static const profile = '/profile';
  static const login = '/login';
  static const settings = '/settings';
  static const festivals = '/festivals';
  static const panchang = '/panchang';
  static const jaapHistory = '/jaap-history';
  static const nowPlaying = '/now-playing';
  static const favorites = '/favorites';
  static const pujaGuide = '/puja-guide';
  static const sankalp = '/sankalp';
  static const likhitJaap = '/likhit-jaap';
  static const tirtha = '/tirtha';
  static const premium = '/premium';

  static String deity(String id) => '/deity/$id';
  static String puja(String id) => '/puja/$id';
  static String prayer(String id) => '/prayer/$id';
  static String jaapWith(String mantraId) => '/jaap?mantra=$mantraId';
}
