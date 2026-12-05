// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  static const String name = 'Ashikur Rahman';
  static const String title =
      'Flutter Developer • Backend Developer • Game Developer';
  static const String bio =
      'I build high-performance mobile apps, scalable backends, and immersive games. '
      'Passionate about clean architecture, smooth UX, and impactful digital products.';

  // Contact
  static const String email = 'ardeveloper3@gmail.com';
  static const String whatsApp = '01907158352';
  static const String whatsAppUrl = 'https://wa.me/8801907158352';
  static const String cvFileUrl =
      'https://appwrite.io/projects/6afc9634002954ec7db2/storage/'
      '6b00848700320d9d976a?file=6b13b25e002d1100bada';
  static const String github = 'https://github.com/ardeveloper3';
  static const String linkedin = 'https://www.linkedin.com/in/ardeveloper3/';
  static const String facebook = 'https://www.facebook.com/ardeveloper3';

  // Nav sections
  static const List<String> navItems = [
    'Home',
    'Startups',
    'Projects',
    'Robotics',
    'Skills',
    'Experience',
    'Contact',
  ];

  static const List<String> typingTexts = [
    'Flutter Developer',
    'Robotics Engineer',
    'Game Developer',
    'UI/UX Enthusiast',
    'Problem Solver',
  ];
}

class AppwriteConfig {
  AppwriteConfig._();

  static const String projectName = 'project2';
  static const String projectId = '6afc9634002954ec7db2';
  static const String endpoint = 'https://sgp.cloud.appwrite.io/v1';
  static const String databaseName = 'myportfolio_db';
  static const String databaseId = '6b0018350038767d1d39';
  static const String startupsTableName = 'startups_projects';
  static const String startupsTableId = '6b0018850020455dda95';
  static const String projectsTableName = 'my_projects';
  static const String projectsTableId = '6b0f9837001cae699012';
}

class AppSizes {
  AppSizes._();

  static const double navHeight = 70;
  static const double maxWidth = 1200;
  static const double sectionPaddingV = 72;
  static const double sectionPaddingH = 24;

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
}
