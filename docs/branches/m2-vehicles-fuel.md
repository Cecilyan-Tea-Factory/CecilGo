# Branch: `feature/m2-vehicles-fuel`

## Module Scope
**M2 – Vehicle Management & Fuel Fill Logs**

## Owned Files
- **Backend**
  - `cecilgo-backend/src/models/Vehicle.js`
  - `cecilgo-backend/src/models/FuelLog.js`
  - `cecilgo-backend/src/controllers/vehicleController.js`
  - `cecilgo-backend/src/routes/vehicleRoutes.js`
- **Mobile**
  - `cecilgo-mobile/lib/models/vehicle_model.dart`
  - `cecilgo-mobile/lib/services/vehicle_service.dart`
  - `cecilgo-mobile/lib/widgets/dashboard/admin_vehicle_management_view.dart` (existing UI)

## Tasks
1. Mount `vehicleRoutes` at `/api/vehicles` in `cecilgo-backend/src/app.js`.
2. Implement CRUD for vehicles (`Active`, `Idle`, `Maintenance`) and fuel fill log entries.
3. Connect `admin_vehicle_management_view.dart` (Add Vehicle modal & Log Fill Entry form) to `VehicleService`.
4. Add backend and widget tests for vehicle registration and fuel logging.
