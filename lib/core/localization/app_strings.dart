import 'package:flutter/material.dart';
import '../di/app_dependencies.dart';

enum AppLocale {
  en('en', 'English', 'EN'),
  mr('mr', 'मराठी', 'मराठी'),
  hi('hi', 'हिन्दी', 'हिन्दी');

  final String code;
  final String nativeName;
  final String shortLabel;

  const AppLocale(this.code, this.nativeName, this.shortLabel);
}

class AppSettingsController extends ChangeNotifier {
  AppLocale _locale = AppLocale.en;
  ThemeMode _themeMode = ThemeMode.light;

  AppLocale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void setLocale(AppLocale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }

  void toggleThemeMode(bool dark) {
    final next = dark ? ThemeMode.dark : ThemeMode.light;
    if (_themeMode == next) return;
    _themeMode = next;
    notifyListeners();
  }
}

class AppStrings {
  AppStrings._();

  static const Map<String, Map<AppLocale, String>> _values = {
    'appName': {
      AppLocale.en: 'NextWave Pickleball',
      AppLocale.mr: 'नेक्स्टवेव्ह पिकलबाॅल',
      AppLocale.hi: 'नेक्स्टवेव पिकलबॉल',
    },
    'appSubtitle': {
      AppLocale.en: 'Pickleball Facility Counter & Admin',
      AppLocale.mr: 'पिकलबाॅल सुविधा काउंटर आणि अ‍ॅडमिन',
      AppLocale.hi: 'पिकलबॉल सुविधा काउंटर और एडमिन',
    },
    'employeeIdOrEmail': {
      AppLocale.en: 'Employee ID or Email',
      AppLocale.mr: 'कर्मचारी आयडी किंवा ईमेल',
      AppLocale.hi: 'कर्मचारी आईडी या ईमेल',
    },
    'pinOrPassword': {
      AppLocale.en: 'PIN / Password',
      AppLocale.mr: 'पिन / पासवर्ड',
      AppLocale.hi: 'पिन / पासवर्ड',
    },
    'signIn': {
      AppLocale.en: 'Sign In',
      AppLocale.mr: 'साइन इन करा',
      AppLocale.hi: 'साइन इन करें',
    },
    'quickFlowAccess': {
      AppLocale.en: 'Quick Flow Access',
      AppLocale.mr: 'त्वरित प्रवाह प्रवेश',
      AppLocale.hi: 'त्वरित फ्लो एक्सेस',
    },
    'employee': {
      AppLocale.en: 'Employee',
      AppLocale.mr: 'कर्मचारी',
      AppLocale.hi: 'कर्मचारी',
    },
    'admin': {
      AppLocale.en: 'Admin',
      AppLocale.mr: 'अ‍ॅडमिन',
      AppLocale.hi: 'एडमिन',
    },
    'facilityCounter': {
      AppLocale.en: 'Facility Counter',
      AppLocale.mr: 'सुविधा काउंटर',
      AppLocale.hi: 'सुविधा काउंटर',
    },
    'quickEntry': {
      AppLocale.en: 'Quick Entry',
      AppLocale.mr: 'त्वरित नोंद',
      AppLocale.hi: 'त्वरित प्रविष्टि',
    },
    'savedCards': {
      AppLocale.en: 'Saved Cards',
      AppLocale.mr: 'जतन कार्ड्स',
      AppLocale.hi: 'सहेजे गए कार्ड',
    },
    'submitted': {
      AppLocale.en: 'Submitted',
      AppLocale.mr: 'सादर केलेले',
      AppLocale.hi: 'सबमिट किए गए',
    },
    'addNewCustomerCard': {
      AppLocale.en: 'Add New Customer Card',
      AppLocale.mr: 'नवीन ग्राहक कार्ड जोडा',
      AppLocale.hi: 'नया ग्राहक कार्ड जोड़ें',
    },
    'slotBooking': {
      AppLocale.en: 'Slot Booking',
      AppLocale.mr: 'स्लॉट बुकिंग',
      AppLocale.hi: 'स्लॉट बुकिंग',
    },
    'slotBookings': {
      AppLocale.en: 'Slot Bookings',
      AppLocale.mr: 'स्लॉट बुकिंग्स',
      AppLocale.hi: 'स्लॉट बुकिंग्स',
    },
    'todaysSummary': {
      AppLocale.en: "Today's Summary",
      AppLocale.mr: 'आजचा सारांश',
      AppLocale.hi: 'आज का सारांश',
    },
    'daySummary': {
      AppLocale.en: 'Day Summary',
      AppLocale.mr: 'दिवसाचा सारांश',
      AppLocale.hi: 'दिन का सारांश',
    },
    'todaysCollection': {
      AppLocale.en: "Today's Collection",
      AppLocale.mr: 'आजचे संकलन',
      AppLocale.hi: 'आज का संग्रह',
    },
    'submittedTxns': {
      AppLocale.en: 'Submitted Txns',
      AppLocale.mr: 'सादर व्यवहार',
      AppLocale.hi: 'सबमिट लेनदेन',
    },
    'edit': {
      AppLocale.en: 'Edit',
      AppLocale.mr: 'संपादित करा',
      AppLocale.hi: 'संपादित करें',
    },
    'submit': {
      AppLocale.en: 'Submit',
      AppLocale.mr: 'सादर करा',
      AppLocale.hi: 'सबमिट करें',
    },
    'saveAsDraft': {
      AppLocale.en: 'Save as Draft',
      AppLocale.mr: 'मसुदा जतन करा',
      AppLocale.hi: 'ड्राफ्ट सहेजें',
    },
    'next': {
      AppLocale.en: 'Next',
      AppLocale.mr: 'पुढे',
      AppLocale.hi: 'आगे',
    },
    'submitSlot': {
      AppLocale.en: 'Submit Slot',
      AppLocale.mr: 'स्लॉट सादर करा',
      AppLocale.hi: 'स्लॉट सबमिट करें',
    },
    'home': {
      AppLocale.en: 'Home',
      AppLocale.mr: 'होम',
      AppLocale.hi: 'होम',
    },
    'transactions': {
      AppLocale.en: 'Transactions',
      AppLocale.mr: 'व्यवहार',
      AppLocale.hi: 'लेनदेन',
    },
    'inventory': {
      AppLocale.en: 'Inventory',
      AppLocale.mr: 'साठा',
      AppLocale.hi: 'इन्वेंटरी',
    },
    'products': {
      AppLocale.en: 'Products',
      AppLocale.mr: 'उत्पादने',
      AppLocale.hi: 'उत्पाद',
    },
    'more': {
      AppLocale.en: 'More',
      AppLocale.mr: 'अधिक',
      AppLocale.hi: 'अधिक',
    },
    'employees': {
      AppLocale.en: 'Employees',
      AppLocale.mr: 'कर्मचारी',
      AppLocale.hi: 'कर्मचारी',
    },
    'approvals': {
      AppLocale.en: 'Approvals',
      AppLocale.mr: 'मंजुरी',
      AppLocale.hi: 'स्वीकृतियां',
    },
    'reports': {
      AppLocale.en: 'Reports',
      AppLocale.mr: 'अहवाल',
      AppLocale.hi: 'रिपोर्ट',
    },
    'dayClosing': {
      AppLocale.en: 'Day Closing',
      AppLocale.mr: 'दिवस बंद',
      AppLocale.hi: 'दिन समापन',
    },
    'settings': {
      AppLocale.en: 'Settings',
      AppLocale.mr: 'सेटिंग्ज',
      AppLocale.hi: 'सेटिंग्स',
    },
    'language': {
      AppLocale.en: 'Language',
      AppLocale.mr: 'भाषा',
      AppLocale.hi: 'भाषा',
    },
    'darkMode': {
      AppLocale.en: 'Dark Mode',
      AppLocale.mr: 'डार्क मोड',
      AppLocale.hi: 'डार्क मोड',
    },
    'logout': {
      AppLocale.en: 'Logout',
      AppLocale.mr: 'लॉगआउट',
      AppLocale.hi: 'लॉगआउट',
    },
    'profile': {
      AppLocale.en: 'Profile',
      AppLocale.mr: 'प्रोफाइल',
      AppLocale.hi: 'प्रोफ़ाइल',
    },
    'addProduct': {
      AppLocale.en: 'Add Product',
      AppLocale.mr: 'उत्पादन जोडा',
      AppLocale.hi: 'उत्पाद जोड़ें',
    },
    'totalCollection': {
      AppLocale.en: 'Total Collection',
      AppLocale.mr: 'एकूण संकलन',
      AppLocale.hi: 'कुल संग्रह',
    },
    'totalTransactions': {
      AppLocale.en: 'Total Transactions',
      AppLocale.mr: 'एकूण व्यवहार',
      AppLocale.hi: 'कुल लेनदेन',
    },
    'cashCollection': {
      AppLocale.en: 'Cash Collection',
      AppLocale.mr: 'रोख संकलन',
      AppLocale.hi: 'नकद संग्रह',
    },
    'upiCollection': {
      AppLocale.en: 'UPI Collection',
      AppLocale.mr: 'यूपीआय संकलन',
      AppLocale.hi: 'यूपीआई संग्रह',
    },
    'recentTransactions': {
      AppLocale.en: 'Recent Transactions',
      AppLocale.mr: 'अलीकडील व्यवहार',
      AppLocale.hi: 'हाल के लेनदेन',
    },
    'viewAll': {
      AppLocale.en: 'View All',
      AppLocale.mr: 'सर्व पहा',
      AppLocale.hi: 'सभी देखें',
    },
    'filters': {
      AppLocale.en: 'Filters',
      AppLocale.mr: 'फिल्टर',
      AppLocale.hi: 'फ़िल्टर',
    },
  };

  static String get(String key, AppLocale locale) {
    final map = _values[key];
    if (map == null) return key;
    return map[locale] ?? map[AppLocale.en] ?? key;
  }
}

extension AppLocalizationContext on BuildContext {
  String tr(String key) {
    final locale = AppScope.of(this).settingsController.locale;
    return AppStrings.get(key, locale);
  }
}
