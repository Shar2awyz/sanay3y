# Sanay3y (صنايعي) 🛠️

A premium, production-grade home services marketplace Flutter application connecting customers with skilled local craftsmen. Built with **Clean Architecture**, **BLoC/Cubit state management**, and integrated with a comprehensive **Supabase & PostgreSQL** backend.

---

## 📱 Features

- **User Authentication & Profiles**:
  - Welcome, Log In, and Sign Up pages with validation.
  - Role-based profile management (Customer, Craftsman, Admin) integrated with Supabase Auth.
- **Service Taxonomy & Navigation**:
  - Browse verified service categories (Plumbing, Electrical, Carpentry, Painting, etc.).
  - Search and filter craftsmen by rating, reviews, location, and specialization.
- **Craftsman Profiles & Portfolios**:
  - Interactive craftsman portfolios presenting detailed showcases of past work.
  - Review and rating system to ensure quality and trust.
- **Animated Custom UI**:
  - Features an animated, bubble-effect custom bottom navigation bar for seamless page transitions.
- **Theme & Styling System**:
  - Native Light, Dark, and System modes.
  - Extensible and unified theme tokens (spacing, radius, shadow, dimensions, custom text styles).
  - Theme state persistent across application sessions using `shared_preferences`.
- **Relational Supabase Backend**:
  - Structured, production-grade PostgreSQL database schema.
  - Integrated with Row-Level Security (RLS) policies for secure data access.

---

## 🏗️ Architecture & Project Structure

The project strictly follows **Clean Architecture** patterns separated by feature layers (Data, Domain, Presentation). State is managed via **BLoC/Cubit**, dependencies are resolved using **GetIt**, and routing is handled by **GoRouter**.

```
lib/
├── app/                      # Application entry, bootstrap, and routing setup
├── core/                     # Common core elements
│   ├── di/                   # Dependency injection configuration (GetIt)
│   └── theme/                # Centralized theme and styling design system
├── features/                 # Feature-specific modules
│   ├── auth/                 # Authentication features (Login, Register, Welcome)
│   ├── craftsmen/            # Craftsman browsing, profiles, and portfolios
│   ├── home/                 # Main dashboard, service categories, and bookings
│   └── showcase/             # Portfolio work items and showcases
└── shared/                   # Shared resources across multiple features
    ├── data/                 # Mock data structures for off-grid database testing
    ├── models/               # Domain data models (Booking, Category, Craftsman, Showcase)
    ├── repositories/         # Common repository abstractions and implementations
    └── widgets/              # Reusable UI widgets (Theme buttons, Custom TextFields, etc.)
```

---

## 🗄️ Database Architecture

The backend is built on **Supabase** with a fully normalized PostgreSQL schema. Database migrations are stored in `supabase/migrations/` and include:

1. **Extensions & Enums** (`20260715211001_extensions_enums.sql`): Sets up UUID extensions, geographical tooling (pg_net), and status/role enumerations.
2. **Identity & Profiles** (`20260715211002_identity_profiles.sql`): User profiles mapping to Supabase Auth UUIDs.
3. **Services & Taxonomy** (`20260715211003_services_taxonomy.sql`): Home service categories and detailed craftsman skills/prices.
4. **Bookings & Dispatch** (`20260715211004_bookings_dispatch.sql`): Booking lifecycle management (Pending, Accepted, In Progress, Completed, Cancelled).
5. **Reviews & Ratings** (`20260715211005_reviews_ratings.sql`): Secure rating system for verified customer bookings.
6. **Chat & Communication** (`20260715211006_chat_communication.sql`): Real-time chat messages between customers and craftsmen.
7. **Wallets & Financials** (`20260715211007_wallets_financials.sql`): Digital wallets, transaction ledger, and payment tracking.
8. **Disputes & Support** (`20260715211008_disputes_support.sql`): Customer service ticketing and booking dispute resolution.
9. **System Settings** (`20260715211009_system_settings.sql`): Application metadata, platform commission rates, and configurable parameters.

---

## ⚙️ Tech Stack & Dependencies

- **Frontend**: Flutter SDK & Dart
- **State Management**: `flutter_bloc` (Cubit pattern)
- **Routing**: `go_router`
- **Backend-as-a-Service**: `supabase_flutter`
- **Dependency Injection**: `get_it`
- **Local Persistence**: `shared_preferences`
- **Environment Management**: `flutter_dotenv`

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (version `^3.11.5` or later)
- A Supabase account and active project

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/Shar2awyz/sanay3y.git
   cd sanay3y
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure environment variables**:
   Create a `.env` file in the root directory and populate it with your Supabase credentials:
   ```env
   SUPABASE_URL=https://your-project-id.supabase.co
   SUPABASE_ANON_KEY=your-supabase-anon-key
   ```

4. **Run the application**:
   ```bash
   flutter run
   ```

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
