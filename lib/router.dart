// Legacy shim — the app now uses lib/core/router/app_router.dart.
// This file is kept only so billing screens (Module 2) that still
// import '../../router.dart' do not break.  Remove it once every
// screen has been migrated to core/router/app_router.dart.

export 'core/router/app_router.dart';
