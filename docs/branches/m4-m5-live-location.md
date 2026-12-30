# Branch: `feature/m4-m5-live-location`

## Module Scope
**M4 & M5 – GPS Data Ingestion & Live Map Tracking**

## Owned Files
- **Backend**
  - `cecilgo-backend/src/models/GpsTelemetry.js`
  - `cecilgo-backend/src/controllers/trackingController.js`
  - `cecilgo-backend/src/routes/trackingRoutes.js`
- **Mobile**
  - `cecilgo-mobile/lib/models/live_location_model.dart`
  - `cecilgo-mobile/lib/services/tracking_service.dart`
  - `cecilgo-mobile/lib/widgets/dashboard/admin_location_map_view.dart` (existing UI)

## Tasks
1. Mount `trackingRoutes` at `/api/tracking` in `cecilgo-backend/src/app.js`.
2. Authenticate GPS devices by IMEI and store validated telemetry records (`lat`, `lng`, `speedKmh`, `ignitionOn`).
3. Expose `/api/tracking/live` to return the latest position of each active vehicle.
4. Connect `admin_location_map_view.dart` to `TrackingService` with periodic polling / real-time updates.
