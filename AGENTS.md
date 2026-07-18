# Financial Planner Mobile App

## Technology

- Flutter
- Dart
- Supabase
- Riverpod
- GoRouter
- Material 3
- fl_chart

## Architecture

Use feature-based architecture.

Each feature should contain:

- data
- models
- providers
- screens
- widgets

## Rules

- Use null-safe Dart.
- Use reusable widgets.
- Keep business logic outside screens.
- Use Riverpod providers for application state.
- Use GoRouter for navigation.
- Use Supabase Row Level Security.
- Never expose the Supabase service-role key.
- Use RM as the default currency.
- Format currency using the intl package.
- Add loading, error and empty states.
- Validate all financial inputs.
- Do not use double for sensitive calculation logic without proper rounding.
- Avoid modifying unrelated files.
- Run flutter analyze after major changes.
- Explain database migrations before applying them.

## Design

The app should feel:

- modern
- trustworthy
- clean
- calm
- easy to understand

Use:

- rounded cards
- readable charts
- progress indicators
- clear transaction colours
- accessible text sizes
- mobile-first layouts
