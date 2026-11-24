# Project Plan

Build a high-fidelity Native Android UI prototype using pure Kotlin and Jetpack Compose (Material3) for MyGP App.
Requirements:
1. LoginScreen.kt:
   - GP branded header with language switch (EN/BN).
   - OutlinedTextField for mobile number with leading '+880' prefix and BD flag icon.
   - 4-digit OTP Code input boxes with timer readout.
   - Gradient action button 'Continue with OTP' and Biometric Face/Fingerprint auth row.
2. HomeScreen.kt:
   - Header with user greeting, avatar, and Star status badge.
   - Hero Card showing main balance (Tk 184.50) with validity and quick recharge button.
   - Circular progress indicators for Data (GB), Voice (Minutes), and SMS.
   - LazyVerticalGrid of quick services (Flexiplan, Internet Packs, History, GP Points).
   - BottomNavigationBar with 5 items (Home, Offers, Flexiplan, Lifestyle, Menu).
3. Theme (Color.kt, Theme.kt) with authentic Grameenphone cyan/blue palette and clean reusable composables.
No non-ASCII chars or emojis in UI code/strings.

## Project Brief

# MyGP App - Project Brief

## Features
1. **OTP & Biometric Authentication**: Phone-number login screen with +880 BD prefix, EN/BN language toggle, 4-digit OTP verification with timer readout, and biometric authentication options.
2. **Account Balance & Status Summary**: Hero dashboard displaying user profile details, Star status badge, current balance (Tk 184.50), validity details, and instant recharge button.
3. **Usage Metrics Dashboard**: Circular progress indicators showcasing real-time consumption for Data (GB), Voice (Minutes), and SMS bundles.
4. **Quick Services Grid**: Responsive grid layout featuring quick access to core utilities including Flexiplan, Internet Packs, History, and GP Points.
5. **Main Navigation**: 5-item bottom navigation bar enabling switching across Home, Offers, Flexiplan, Lifestyle, and Menu tabs.

## High-Level Tech Stack
- **Language**: Kotlin
- **UI Framework**: Jetpack Compose with Material 3 (Grameenphone cyan/blue palette)
- **Navigation Strategy**: Jetpack Navigation 3 (State-driven)
- **Adaptive Layouts**: Compose Material Adaptive library
- **State Management & Concurrency**: Kotlin Coroutines, StateFlow, ViewModel

## Implementation Steps
**Total Duration:** 34m 14s

### Task_1_ThemeAndStateSetup: Set up Grameenphone cyan/blue Material3 theme, domain data models, state management ViewModels, and navigation structure.
- **Status:** COMPLETED
- **Updates:** Grameenphone Material3 cyan/blue theme created (Color.kt, Theme.kt). Domain data models (User, BalanceInfo, QuickAction, PackItem, OfferItem) and ViewModels (LoginViewModel, HomeViewModel) created. Navigation routes defined. Build verified. No non-ASCII characters or emojis used.
- **Acceptance Criteria:**
  - Grameenphone theme and color palette implemented
  - ViewModels and UI StateFlow models created for Login and Home screens
  - Navigation routes and state management structured
- **Duration:** 6m 7s

### Task_2_LoginScreen: Implement LoginScreen with +880 BD prefix phone input, EN/BN language toggle, 4-digit OTP verification with timer readout, and biometric auth option.
- **Status:** COMPLETED
- **Updates:** LoginScreen.kt implemented with GP header, EN/BN toggle, +880 mobile input with vector BD flag Canvas icon, 4-digit OTP input boxes with interactive countdown timer readout, gradient Continue button, biometric auth row, and @Preview functions. Build and unit tests verified. Strict ASCII enforced.
- **Acceptance Criteria:**
  - LoginScreen UI built with +880 prefix and language toggle
  - 4-digit OTP input with countdown timer implemented
  - Biometric authentication UI options added
  - Compose Previews added and functioning
- **Duration:** 4m 41s

### Task_3_HomeScreenAndNavigation: Implement HomeScreen featuring Hero status summary, circular usage metrics dashboard, Quick Services grid, and 5-item bottom navigation bar.
- **Status:** COMPLETED
- **Updates:** HomeScreen.kt implemented with user header & Star badge, hero main balance card (Tk 184.50 + validity + recharge button), circular usage progress indicators (Data GB, Voice Mins, SMS), LazyVerticalGrid quick services, and 5-item BottomNavigationBar. AppNavigation wired up LoginScreen to HomeScreen. Interactive Previews created. Built and unit tested successfully. Strict ASCII enforced.
- **Acceptance Criteria:**
  - Hero dashboard displaying user profile, Star status, Tk 184.50 balance, validity, and recharge button
  - Usage metrics circular progress for Data, Voice, and SMS
  - Quick Services grid for Flexiplan, Internet Packs, History, GP Points
  - 5-item bottom navigation bar integrated
  - Compose Previews added and functioning
- **Duration:** 21m 57s

### Task_4_RunAndVerify: Build and run application, verify UI fidelity, stability, absence of non-ASCII characters/emojis in code, and overall application flow. Instruct critic_agent to verify application stability, alignment with requirements, and report any issues.
- **Status:** COMPLETED
- **Updates:** critic_agent QA verification completed successfully on phone emulator. All screens (LoginScreen, HomeScreen, AppNavigation), Hero balance card (Tk 184.50), usage circular progress rings, Quick Services grid, 5-item BottomNavBar, OTP timer readout, language switch, and biometric auth verified. Zero crashes, zero fatal errors, full build pass, and 100% strict ASCII compliance confirmed.
- **Acceptance Criteria:**
  - build pass
  - app does not crash
  - make sure all existing tests pass
  - All features match MyGP specification without non-ASCII or emoji code artifacts
- **Duration:** 1m 29s

