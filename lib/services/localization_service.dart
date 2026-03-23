import 'package:flutter/material.dart';

class LocalizationService {
  static final LocalizationService _instance = LocalizationService._internal();
  factory LocalizationService() => _instance;
  LocalizationService._internal();

  static const List<Locale> _supportedLocales = [
    Locale('fr', 'FR'),
    Locale('en', 'US'),
  ];

  static Locale _detectDeviceLocale() {
    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;

    for (final supportedLocale in _supportedLocales) {
      if (supportedLocale.languageCode == deviceLocale.languageCode) {
        return supportedLocale;
      }
    }

    return const Locale('fr', 'FR');
  }

  final ValueNotifier<Locale> _localeNotifier = ValueNotifier<Locale>(
    _detectDeviceLocale(),
  );

  Locale get locale => _localeNotifier.value;

  ValueNotifier<Locale> get localeNotifier => _localeNotifier;

  List<Locale> get supportedLocales => _supportedLocales;

  void setLocale(Locale locale) {
    if (_supportedLocales.contains(locale)) {
      _localeNotifier.value = locale;
    }
  }

  void toggleLanguage() {
    if (_localeNotifier.value.languageCode == 'fr') {
      _localeNotifier.value = const Locale('en', 'US');
    } else {
      _localeNotifier.value = const Locale('fr', 'FR');
    }
  }

  bool get isEnglish => _localeNotifier.value.languageCode == 'en';
  bool get isFrench => _localeNotifier.value.languageCode == 'fr';
}

// Translations
class AppTranslations {
  static const Map<String, Map<String, String>> _translations = {
    // Home Screen
    'fr': {
      'surveyDepartments': 'Survey des Départements',
      'selectDepartment': 'Sélectionnez un département pour commencer',
      'createdBy': 'Créé par',
      'version': 'Version',
    },
    'en': {
      'surveyDepartments': 'Department Survey',
      'selectDepartment': 'Select a department to start',
      'createdBy': 'Created by',
      'version': 'Version',
    },
    // Survey Screen
    'fr_survey': {
      'question': 'Question',
      'previous': 'Précédent',
      'next': 'Suivant',
      'submit': 'Soumettre',
      'enterAnswer': 'Entrez votre réponse...',
    },
    'en_survey': {
      'question': 'Question',
      'previous': 'Previous',
      'next': 'Next',
      'submit': 'Submit',
      'enterAnswer': 'Enter your answer...',
    },
    // Result Screen
    'fr_result': {
      'surveySubmitted': 'Survey Soumis!',
      'questionsAnswered': 'questions répondues',
      'fileGenerated': 'Fichier Excel généré',
      'viewSummary': 'Voir le résumé',
      'exportOptions': "Options d'export",
      'sendEmail': 'Envoyer par Email',
      'sendingEmail': 'Envoi en cours...',
      'shareFile': 'Partager le fichier',
      'sharingFile': 'Partage en cours...',
      'backToHome': 'Retour à l\'accueil',
      'emailSent': 'Email envoyé avec succès!',
      'emailError': 'Erreur lors de l\'envoi de l\'email',
      'shareError': 'Erreur lors du partage',
    },
    'en_result': {
      'surveySubmitted': 'Survey Submitted!',
      'questionsAnswered': 'questions answered',
      'fileGenerated': 'Excel File Generated',
      'viewSummary': 'View Summary',
      'exportOptions': 'Export Options',
      'sendEmail': 'Send by Email',
      'sendingEmail': 'Sending...',
      'shareFile': 'Share File',
      'sharingFile': 'Sharing...',
      'backToHome': 'Back to Home',
      'emailSent': 'Email sent successfully!',
      'emailError': 'Error sending email',
      'shareError': 'Error sharing',
    },
    // Common
    'fr_common': {
      'yes': 'Oui',
      'no': 'Non',
      'cancel': 'Annuler',
      'confirm': 'Confirmer',
      'error': 'Erreur',
      'success': 'Succès',
      'loading': 'Chargement...',
      'department': 'Département',
    },
    'en_common': {
      'yes': 'Yes',
      'no': 'No',
      'cancel': 'Cancel',
      'confirm': 'Confirm',
      'error': 'Error',
      'success': 'Success',
      'loading': 'Loading...',
      'department': 'Department',
    },
    // Splash Screen
    'fr_splash': {'loading': 'Chargement...'},
    'en_splash': {'loading': 'Loading...'},
  };

  static String get(String key) {
    final isEnglish = LocalizationService().isEnglish;
    final lang = isEnglish ? 'en' : 'fr';

    // Try language-specific key first
    if (_translations['${lang}_$key'] != null) {
      return _translations['${lang}_$key']![key] ?? key;
    }

    // Fallback to common translations
    return _translations[lang]?[key] ?? key;
  }

  static String getWithContext(String context, String key) {
    final isEnglish = LocalizationService().isEnglish;
    final lang = isEnglish ? 'en' : 'fr';
    final fullKey = '${lang}_$context';

    if (_translations[fullKey] != null) {
      return _translations[fullKey]![key] ?? key;
    }

    return _translations[lang]?[key] ?? key;
  }
}

// Helper extension for easier access
extension LocalizationExtension on BuildContext {
  String tr(String key) => AppTranslations.get(key);
  String trContext(String context, String key) =>
      AppTranslations.getWithContext(context, key);
}
