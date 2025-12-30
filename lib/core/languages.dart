class AppLanguage {
  static Map<String, Map<String, String>> translations = {
    "en": {
      "welcome": "Welcome to AirLink",
      "flight_info": "Here is your flight info ✈️",
      "popular_destinations": "Popular Destinations 🌍",
      "our_services": "Our Services 💼",
      "book_flights": "Book Flights",
      "find_hotels": "Find Hotels",
      "taxi_service": "Taxi Service",
      "support": "Support",

      "available_flights": "Available Flights ✈️",

      "profile": "Profile",
      "personal_info": "Personal Information",
      "language": "Language",
      "birth_date": "Birth Date",
      "gender": "Gender",
      "phone": "Phone",
      "email": "Email",
      "profession": "Profession",
      "logout": "Logout",
      "city": "City",
      "interests": "Interests",
      "settings": "Settings",
    },

    "fr": {
      "welcome": "Bienvenue à AirLink",
      "flight_info": "Voici vos informations de vol ✈️",
      "popular_destinations": "Destinations Populaires 🌍",
      "our_services": "Nos Services 💼",
      "book_flights": "Réserver un vol",
      "find_hotels": "Trouver des hôtels",
      "taxi_service": "Service Taxi",
      "support": "Support",

      "available_flights": "Vols Disponibles ✈️",

      "profile": "Profil",
      "personal_info": "Informations Personnelles",
      "language": "Langue",
      "birth_date": "Date de naissance",
      "gender": "Genre",
      "phone": "Téléphone",
      "email": "Email",
      "profession": "Profession",
      "logout": "Déconnexion",
      "city": "Ville",
      "interests": "Centre d’intérêt",
      "settings": "Paramètres",
    },

    "ar": {
      "welcome": "مرحبًا بك في AirLink",
      "flight_info": "هذه هي معلومات رحلتك ✈️",
      "popular_destinations": "الوجهات الشهيرة 🌍",
      "our_services": "خدماتنا 💼",
      "book_flights": "حجز رحلات",
      "find_hotels": "البحث عن فنادق",
      "taxi_service": "خدمة تاكسي",
      "support": "الدعم",

      "available_flights": "الرحلات المتاحة ✈️",

      "profile": "الملف الشخصي",
      "personal_info": "المعلومات الشخصية",
      "language": "اللغة",
      "birth_date": "تاريخ الميلاد",
      "gender": "الجنس",
      "phone": "الهاتف",
      "email": "البريد الإلكتروني",
      "profession": "المهنة",
      "logout": "تسجيل الخروج",
      "city": "المدينة",
      "interests": "الاهتمامات",
      "settings": "الإعدادات",
    },
  };

  static String t(String lang, String key) {
    return translations[lang]?[key] ?? key;
  }
}
