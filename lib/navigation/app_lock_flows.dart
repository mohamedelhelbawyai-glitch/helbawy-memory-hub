import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

/// The PIN screens that guard every change to the lock.
extension AppLockFlows on BuildContext {
  void requestAppLock({required bool isEnabled}) => push(
    isEnabled ? AppRoutes.pinSetup : AppRoutes.pinVerifyFor(PinPurpose.turnOff),
  );

  void requestPinChange() => push(AppRoutes.pinVerifyFor(PinPurpose.change));
}
