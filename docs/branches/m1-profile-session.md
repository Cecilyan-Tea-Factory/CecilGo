# Branch: `feature/m1-profile-session`

## Module Scope
**M1 – User Authentication, Profile & Session Management**

## Owned Files
- **Backend**
  - `cecilgo-backend/src/controllers/profileController.js`
  - `cecilgo-backend/src/routes/profileRoutes.js`
  - `cecilgo-backend/src/controllers/authController.js` (existing)
  - `cecilgo-backend/src/routes/authRoutes.js` (existing)
- **Mobile**
  - `cecilgo-mobile/lib/services/profile_service.dart`
  - `cecilgo-mobile/lib/widgets/dashboard/admin_profile_view.dart` (existing UI)

## Tasks
1. Mount `profileRoutes` at `/api/profile` in `cecilgo-backend/src/app.js`.
2. Implement `getProfile`, `updateProfile`, and `updatePreferences` in `profileController.js`.
3. Connect `admin_profile_view.dart` (Personal Information, Language, Notifications, Idling Alert) to `ProfileService`.
4. Add unit/widget tests for profile updates and session persistence.
