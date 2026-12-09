# My Wallet – Personal Expense & Finance Tracker Mobile App

> **"Track every taka. Log in to see where your money goes."**

An intuitive, fast, and elegant personal finance tracking application built with **Flutter**, designed specifically according to the **"My Wallet – Project Proposal"** and Figma UI specifications.

---

## 📱 Implemented Features & Proposal Checklist

| # | Proposal Feature | Status | Implementation Details |
|---|------------------|:------:|------------------------|
| 1 | **Secure Login & Sign-up** | ✅ Complete | Email & password auth, show/hide password, "Use fingerprint" biometric unlock, "Forgot password?" modal, Account Registration. |
| 2 | **Home Dashboard** | ✅ Complete | Dynamic greeting (`Good morning [Your Name]`), notification alert icon, deep-green Total Balance card (`৳ 24,850.00`), Income (`৳ 32,000`) & Expenses (`৳ 7,150`) sub-cards, recent transactions feed. |
| 3 | **Add Transaction** | ✅ Complete | Modal / screen with amount in ৳, Income/Expense switch, Category selector (Food, Transport, Tuition, Shopping, etc.), Wallet source selector, Date picker, note input. |
| 4 | **Categories & Wallets** | ✅ Complete | Multi-wallet management (Physical Cash, Bank Account, bKash, Nagad), individual balances, inter-wallet fund transfers, and color-coded categories. |
| 5 | **Budget Planner** | ✅ Complete | Monthly category limits, progress bars, automatic status calculation, and visual threshold warning alerts when approaching/exceeding limits (e.g. Food, Transport, Bills). |
| 6 | **Reports & Analytics** | ✅ Complete | Category-wise spending breakdown, monthly and weekly cash flow analysis (Inflow vs Outflow vs Net Savings), percentage indicators. |
| 7 | **Savings Goals** | ✅ Complete | Target goals (e.g. *"New Laptop"* ৳85,000, *"Emergency Fund"* ৳50,000), progress bars, remaining target calculation, direct wallet-to-goal contribution. |
| 8 | **Reminders & Alerts** | ✅ Complete | Notification sheet for daily expense logging reminders and near-limit budget warnings. |
| 9 | **Data Backup & Export** | ✅ Complete | Cloud sync state simulation and CSV / PDF financial summary export options. |

---

## 🎨 Visual Design & UI Alignment

The app implements the visual identity from the attached Figma designs:

- **Primary Emerald Green:** `#0F5944`
- **Sub-card Container Green:** `#094031`
- **Quick Action Container Mint:** `#E2F1EC`
- **Category Badges:**
  - 🍔 **Food (Lunch):** Peach `#FDE8CD` container with warm amber `#D97706` icon
  - 🚌 **Transport (Bus fare):** Soft blue `#DBEAFE` container with royal blue `#2563EB` icon
  - 🎓 **Tuition payment (Income):** Pastel green `#D1FAE5` container with emerald `#059669` icon
  - 🛍️ **Shopping:** Lavender `#EDE9FE` container with violet `#7C3AED` icon
  - 🧾 **Bills & Utilities:** Soft rose `#FFE4E6` container with crimson `#E11D48` icon
- **Currency:** Bangladeshi Taka symbol (`৳`) formatted consistently.

---

## 📂 Project Architecture

```
my cash/
├── lib/
│   ├── main.dart                       # App entry point & MultiProvider setup
│   ├── core/
│   │   ├── app_colors.dart             # Color constants from Figma specs
│   │   ├── app_constants.dart          # Currency symbols, categories, constants
│   │   ├── app_theme.dart              # Material 3 light theme definition
│   │   └── currency_formatters.dart    # Formatters for ৳, dates, and signed amounts
│   ├── models/
│   │   ├── user_model.dart             # User profile & preferences
│   │   ├── wallet_model.dart           # Cash, Bank, bKash, Nagad
│   │   ├── transaction_model.dart      # Income & Expense models
│   │   ├── category_model.dart         # Category styling & classification
│   │   ├── budget_model.dart           # Monthly budget limits & spend tracking
│   │   └── savings_goal_model.dart     # Savings target & progress tracking
│   ├── providers/
│   │   ├── auth_provider.dart          # Auth & biometric state
│   │   ├── wallet_provider.dart        # Multi-wallet balance & transfer state
│   │   ├── transaction_provider.dart   # Transaction CRUD & calculations
│   │   ├── budget_provider.dart        # Budget monitoring & alerts
│   │   └── savings_goal_provider.dart  # Goal tracking & contributions
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── login_screen.dart       # Exact Figma Login Screen
│   │   │   └── register_screen.dart    # Registration screen
│   │   ├── home/
│   │   │   └── home_screen.dart        # Exact Figma Home Dashboard Screen
│   │   ├── transactions/
│   │   │   ├── add_transaction_screen.dart # Quick transaction entry
│   │   │   └── all_transactions_screen.dart # Filter & search transaction list
│   │   ├── wallets/
│   │   │   └── wallets_screen.dart     # Wallet balances & transfers
│   │   ├── budgets/
│   │   │   └── budget_screen.dart      # Budget planner & near-limit warnings
│   │   ├── goals/
│   │   │   └── savings_goals_screen.dart # Savings goals tracker
│   │   ├── reports/
│   │   │   └── reports_screen.dart     # Weekly/Monthly cash flow & category chart
│   │   ├── profile/
│   │   │   └── profile_screen.dart     # Settings, biometrics, export & logout
│   │   └── main_nav_screen.dart        # 4-tab bottom navigation
│   ├── services/
│   │   └── mock_data_service.dart      # Pre-seeded matching Figma sample data
│   └── widgets/
│       ├── total_balance_card.dart     # Figma-matched green balance card
│       ├── quick_actions_row.dart      # [Add], [Budget], [Goals], [Reports]
│       └── transaction_tile.dart       # Color-coded transaction list tile
├── web/                                # Web support files
├── android/                            # Android configuration & manifest
├── pubspec.yaml                        # Dependencies configuration
└── README.md                           # Documentation
```

---

## 🚀 How to Run the App

Ensure Flutter is installed on your machine (`flutter --version`):

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on Chrome (Web)
flutter run -d chrome

# 3. Run on Android Emulator or connected physical device
flutter run -d android

# 4. Run on iOS Simulator (macOS only)
flutter run -d ios
```

