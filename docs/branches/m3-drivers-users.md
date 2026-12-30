# Branch: `feature/m3-drivers-users`

## Module Scope
**M3 – User & Driver Management**

## Owned Files
- **Backend**
  - `cecilgo-backend/src/models/Driver.js`
  - `cecilgo-backend/src/controllers/userManagementController.js`
  - `cecilgo-backend/src/routes/userManagementRoutes.js`
- **Mobile**
  - `cecilgo-mobile/lib/models/user_management_model.dart`
  - `cecilgo-mobile/lib/services/user_management_service.dart`
  - `cecilgo-mobile/lib/widgets/dashboard/admin_vehicle_management_view.dart` (User Management tab UI)

## Tasks
1. Mount `userManagementRoutes` at `/api/users` in `cecilgo-backend/src/app.js`.
2. Support creating Estate Managers (`CG-MGR-*`), Admins (`CG-ADM-*`), and Drivers (name, mobile, status).
3. Connect the Add New User modal and User Management list cards to `UserManagementService`.
4. Add unit/integration tests for role-filtered user & driver creation.
