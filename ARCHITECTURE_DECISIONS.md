# Architecture Decisions

## AUTOGRILL-E2E-1784474122183: Health Endpoint Request — Rejected

### Decision
**No `/health` endpoint will be implemented in this project.**

### Rationale
This is an **offline-first Flutter mobile application**, not a backend API server. The IDEA requesting a `/health` endpoint to return process uptime as JSON assumes HTTP server infrastructure that does not exist in this project.

### Project Architecture
- **Type**: Mobile app (Flutter/Dart)
- **UI**: Flutter widgets (lib/features/)
- **State Management**: BLoC pattern (lib/controller/)
- **Persistence**: SQLite local database (lib/database/)
- **External Integration**: Sentry crash reporting only
- **Server Components**: None (no shelf, dio_server, HttpServer, or routing)

### What Would Be Required
Implementing this feature would demand:
1. Adding a Dart HTTP server framework (shelf + shelf_router)
2. Spawning a separate server process alongside the Flutter app
3. Port binding and route registration
4. Fundamentally changing the project from mobile-only to include backend infrastructure

This represents architectural scope creep and is out of bounds for this mobile application.

### Recommendation
- **Reassign AUTOGRILL-E2E-1784474122183** to the appropriate backend/API project
- If mobile-specific health checks are needed (BLoC readiness, database connectivity, Sentry status), open a separate IDEA scoped to this mobile app's architecture

### Date
2026-07-19
