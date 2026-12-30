# Branch: `feature/m7-m8-alerts-admin`

## Module Scope
**M7 & M8 – Fleet Alerts, Audit Logs & System Administration**

## Owned Files
- **Backend**
  - `cecilgo-backend/src/models/Alert.js`
  - `cecilgo-backend/src/models/SystemSettings.js`
  - `cecilgo-backend/src/controllers/adminSettingsController.js`
  - `cecilgo-backend/src/routes/adminSettingsRoutes.js`
- **Mobile**
  - `cecilgo-mobile/lib/models/alert_model.dart`
  - `cecilgo-mobile/lib/services/admin_settings_service.dart`
  - `cecilgo-mobile/lib/screens/dashboard/dashboard_screen.dart` (home alerts & overview)

## Tasks
1. Mount `adminSettingsRoutes` at `/api/admin` in `cecilgo-backend/src/app.js`.
2. Implement alert generation & acknowledgement (idle time, route deviation, overspeed, GPS offline).
3. Implement configurable system settings (GPS update interval, idle threshold, data retention).
4. Connect dashboard alert bell & admin settings toggles to `AdminSettingsService`.
