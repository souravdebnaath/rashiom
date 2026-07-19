import 'dart:io';

import 'package:in_app_update/in_app_update.dart';

class InAppUpdateService {
  InAppUpdateService._();

  static final instance = InAppUpdateService._();

  Future<bool> downloadFlexibleUpdate() async {
    if (!Platform.isAndroid) return false;

    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.installStatus == InstallStatus.downloaded) return true;
      if (info.updateAvailability != UpdateAvailability.updateAvailable ||
          !info.flexibleUpdateAllowed) {
        return false;
      }

      await InAppUpdate.startFlexibleUpdate();
      return true;
    } catch (_) {
      // Play in-app updates are unavailable for locally installed builds.
      return false;
    }
  }

  Future<void> completeFlexibleUpdate() async {
    if (!Platform.isAndroid) return;
    try {
      await InAppUpdate.completeFlexibleUpdate();
    } catch (_) {
      // The Play Store owns update completion and may cancel the operation.
    }
  }
}
