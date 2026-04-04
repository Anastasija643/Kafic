# Kafic

┌─────────────────────────────────────────────────────────┐
│                        UI (Screen)                       │
│  - Samo prikazuje podatke i poziva akcije                │
│  - NE ZNA kako se podaci mijenjaju                       │
└─────────────────────────────────────────────────────────┘
│
│ čita podatke i poziva akcije
▼
┌─────────────────────────────────────────────────────────┐
│                     PROVIDER                             │
│  - Drži stanje (state) koje se mijenja                   │
│  - Obavještava UI kada se nešto promijeni               │
│  - Zove servise da urade posao                          │
└─────────────────────────────────────────────────────────┘
│
│ zove servise
▼
┌─────────────────────────────────────────────────────────┐
│                      SERVICE                             │
│  - Sadrži poslovnu logiku                                │
│  - Čita i piše podatke (baza, API)                      │
│  - NE ZNA za UI                                          │
└─────────────────────────────────────────────────────────┘
│
│ čita/podatke
▼
┌─────────────────────────────────────────────────────────┐
│                    MODEL / DATABASE                      │
│  - Struktura podataka                                    │
│  - Hive / SQLite / API                                   │
└─────────────────────────────────────────────────────────┘

lib/
│
├── models/                    # MODEL SLOJ
│   ├── user.dart
│   ├── menu_item.dart
│   ├── order_item.dart
│   ├── table.dart
│   └── enums.dart
│
├── database/                  # DATABASE SLOJ
│   ├── hive_service.dart      # Inicijalizacija baze
│   └── seed_data.dart         # Početni podaci
│
├── services/                  # SERVICE SLOJ
│   ├── auth_service.dart
│   ├── menu_service.dart
│   ├── table_service.dart
│   └── order_service.dart
│
├── providers/                 # PROVIDER SLOJ
│   ├── auth_provider.dart
│   ├── table_provider.dart
│   ├── menu_provider.dart
│   └── order_provider.dart
│
├── screens/                   # UI SLOJ - EKRANI
│   ├── login_screen.dart
│   ├── waiter/
│   │   ├── tables_screen.dart
│   │   ├── menu_screen.dart
│   │   └── cart_screen.dart
│   └── admin/
│       ├── admin_dashboard.dart
│       ├── tables_management.dart
│       ├── menu_management.dart
│       └── statistics.dart
│
├── widgets/                   # UI SLOJ - KOMPONENTE
│   ├── table_card.dart
│   ├── menu_item_card.dart
│   ├── custom_button.dart
│   └── loading_indicator.dart
│
├── utils/                     # POMOĆNE FUNKCIJE
│   ├── constants.dart
│   ├── helpers.dart
│   └── themes.dart
│
└── main.dart                  # ULAZNA TAČKA