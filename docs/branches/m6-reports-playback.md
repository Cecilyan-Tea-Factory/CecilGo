# Branch: `feature/m6-reports-playback`

## Module Scope
**M6 & M7 – Route History, Playback & Fuel/Idle Analytics Reports**

## Owned Files
- **Backend**
  - `cecilgo-backend/src/models/TripReport.js`
  - `cecilgo-backend/src/controllers/reportController.js`
  - `cecilgo-backend/src/routes/reportRoutes.js`
- **Mobile**
  - `cecilgo-mobile/lib/models/report_model.dart`
  - `cecilgo-mobile/lib/services/report_service.dart`
  - `cecilgo-mobile/lib/widgets/dashboard/admin_reports_history_view.dart` (existing UI)

## Tasks
1. Mount `reportRoutes` at `/api/reports` in `cecilgo-backend/src/app.js`.
2. Implement route history queries by vehicle & date range, plus fuel consumption & idle-time aggregations.
3. Connect `admin_reports_history_view.dart` (Fuel Consumption breakdown & trip history) to `ReportService`.
4. Add CSV/PDF export support and unit tests.
