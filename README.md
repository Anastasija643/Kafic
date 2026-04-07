# ☕ Kafić aplikacija

Mobilna aplikacija za upravljanje kafićem (konobari + admin), razvijena u Flutter-u koristeći **clean arhitekturu sa Provider state management-om**.

---

## 🧱 Arhitektura aplikacije

Aplikacija je podijeljena u 4 glavna sloja:

### 1. UI (Screens)
- Prikazuje podatke korisniku
- Reaguje na korisničke akcije
- ❌ NE zna kako se podaci obrađuju

### 2. Provider (State Management)
- Drži stanje aplikacije (state)
- Obavještava UI kada se stanje promijeni
- Poziva servise

### 3. Service (Business Logic)
- Sadrži poslovnu logiku
- Komunicira sa bazom ili API-jem
- ❌ NE zna ništa o UI

### 4. Model / Database
- Definiše strukturu podataka
- Rad sa bazom (Hive )

---
### 5.👥 Uloge u aplikaciji
👨‍🍳 Konobar (Waiter)
Pregled stolova
Dodavanje porudžbina
Upravljanje korpom
👨‍💼 Admin
Pregled statistike
Upravljanje stolovima
Upravljanje menijem

## 🔄 Tok podataka

UI (poziva akciju)
↓
Provider (mijenja state)
↓
Service (logika)
↓
Database / API


## 📁 Struktura projekta

```text
lib/
├── models/              # MODEL SLOJ
│   ├── user.dart
│   ├── menu_item.dart
│   ├── order_item.dart
│   ├── table.dart
│   └── enums.dart
│
├── database/            # DATABASE SLOJ
│   ├── hive_service.dart
│   └── seed_data.dart
│
├── services/            # SERVICE SLOJ
│   ├── auth_service.dart
│   ├── menu_service.dart
│   ├── table_service.dart
│   └── order_service.dart
│
├── providers/           # PROVIDER SLOJ
│   ├── auth_provider.dart
│   ├── table_provider.dart
│   ├── menu_provider.dart
│   └── order_provider.dart
│
├── screens/             # UI - EKRANI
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
├── widgets/             # UI - KOMPONENTE
│   ├── table_card.dart
│   ├── menu_item_card.dart
│   ├── custom_button.dart
│   └── loading_indicator.dart
│
├── utils/               # POMOĆNE STVARI
│   ├── constants.dart
│   ├── helpers.dart
│   └── themes.dart
│
└── main.dart            # ULAZNA TAČKA
```
