import 'package:flutter/material.dart';

// Minimal stub – full ARB-based localizations are generated via flutter gen-l10n
// Place actual strings in lib/l10n/app_en.arb, app_ta.arb, app_hi.arb

extension BuildContextLocale on BuildContext {
  String tr(String key) {
    // Falls back to key if translation missing (safe default)
    return key;
  }
}

class AppLocalizationDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'ta', 'hi'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(AppLocalizationDelegate old) => false;
}

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'app_name': 'FloraAI',
      'scan_plant': 'Scan a Plant',
      'identify_plant': 'Identify Plant',
      'chatbot': 'FloraAI Assistant',
      'history': 'My Plants',
      'profile': 'Profile',
      'settings': 'Settings',
      'login': 'Login',
      'register': 'Register',
      'email': 'Email',
      'password': 'Password',
      'name': 'Full Name',
      'logout': 'Logout',
      'cancel': 'Cancel',
      'retry': 'Try Again',
      'loading': 'Loading...',
      'identifying': 'Identifying plant...',
      'low_confidence_message':
          'Identification confidence is low. Please try a clearer image showing the leaves, flowers, or fruit.',
      'edible': 'Edible',
      'inedible': 'Not Edible',
      'toxic': 'Toxic',
      'parts_edible': 'Some Parts Edible',
      'unknown_edibility': 'Edibility Unknown',
      'disclaimer':
          'This information is for educational purposes only. Never consume any plant solely based on an AI identification. Always consult a qualified expert.',
      'medical_disclaimer':
          'Medicinal information is not medical advice. Consult a healthcare professional before using any plant for health purposes.',
    },
    'ta': {
      'app_name': 'FloraAI',
      'scan_plant': 'தாவரத்தை ஸ்கேன் செய்யுங்கள்',
      'identify_plant': 'தாவரத்தை அடையாளம் காணுங்கள்',
      'chatbot': 'FloraAI உதவியாளர்',
      'history': 'என் தாவரங்கள்',
      'profile': 'சுயவிவரம்',
      'settings': 'அமைப்புகள்',
      'login': 'உள்நுழைக',
      'register': 'பதிவு செய்க',
      'email': 'மின்னஞ்சல்',
      'password': 'கடவுச்சொல்',
      'name': 'முழு பெயர்',
      'logout': 'வெளியேறு',
      'cancel': 'ரத்து செய்',
      'retry': 'மீண்டும் முயற்சி செய்',
      'loading': 'ஏற்றுகிறது...',
      'identifying': 'தாவரத்தை அடையாளம் காண்கிறோம்...',
      'low_confidence_message':
          'அடையாளம் காண்பதில் நம்பகத்தன்மை குறைவாக உள்ளது. இலை, பூ அல்லது பழம் தெரியும்படி தெளிவான படத்தை முயற்சிக்கவும்.',
      'edible': 'சாப்பிடக்கூடியது',
      'inedible': 'சாப்பிட முடியாதது',
      'toxic': 'விஷமுள்ளது',
      'parts_edible': 'சில பகுதிகள் சாப்பிடக்கூடியவை',
      'unknown_edibility': 'சாப்பிட முடியுமா என்று தெரியவில்லை',
      'disclaimer':
          'இந்த தகவல் கல்வி நோக்கங்களுக்காக மட்டுமே. AI அடையாளத்தின் அடிப்படையில் மட்டுமே எந்த தாவரத்தையும் உட்கொள்ள வேண்டாம்.',
      'medical_disclaimer':
          'மருத்துவ தகவல் மருத்துவ ஆலோசனை அல்ல. தாவர மருத்துவம் பற்றி தகுதிவாய்ந்த நிபுணரை அணுகவும்.',
    },
    'hi': {
      'app_name': 'FloraAI',
      'scan_plant': 'पौधे को स्कैन करें',
      'identify_plant': 'पौधा पहचानें',
      'chatbot': 'FloraAI सहायक',
      'history': 'मेरे पौधे',
      'profile': 'प्रोफ़ाइल',
      'settings': 'सेटिंग्स',
      'login': 'लॉगिन',
      'register': 'रजिस्टर',
      'email': 'ईमेल',
      'password': 'पासवर्ड',
      'name': 'पूरा नाम',
      'logout': 'लॉगआउट',
      'cancel': 'रद्द करें',
      'retry': 'पुनः प्रयास करें',
      'loading': 'लोड हो रहा है...',
      'identifying': 'पौधे की पहचान हो रही है...',
      'low_confidence_message':
          'पहचान में विश्वास कम है। पत्तियाँ, फूल या फल दिखाती स्पष्ट छवि आज़माएँ।',
      'edible': 'खाद्य',
      'inedible': 'अखाद्य',
      'toxic': 'ज़हरीला',
      'parts_edible': 'कुछ भाग खाद्य',
      'unknown_edibility': 'खाद्यता अज्ञात',
      'disclaimer':
          'यह जानकारी केवल शैक्षणिक उद्देश्यों के लिए है। केवल AI पहचान के आधार पर किसी पौधे का सेवन न करें।',
      'medical_disclaimer':
          'औषधीय जानकारी चिकित्सा सलाह नहीं है। स्वास्थ्य उद्देश्यों के लिए पौधे का उपयोग करने से पहले किसी स्वास्थ्य विशेषज्ञ से परामर्श लें।',
    },
  };

  String translate(String key) {
    final langCode = locale.languageCode;
    return _strings[langCode]?[key] ?? _strings['en']?[key] ?? key;
  }

  // Convenience getters
  String get appName => translate('app_name');
  String get scanPlant => translate('scan_plant');
  String get identifying => translate('identifying');
  String get lowConfidenceMessage => translate('low_confidence_message');
  String get disclaimer => translate('disclaimer');
  String get medicalDisclaimer => translate('medical_disclaimer');
  String get loading => translate('loading');
  String get retry => translate('retry');
  String get cancel => translate('cancel');
}
