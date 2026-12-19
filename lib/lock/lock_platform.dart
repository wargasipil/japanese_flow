import 'package:flutter/foundation.dart';

import '../preview/preview_mode.dart';

/// Only Android lets an app set the lock-screen picture (iOS does not), so
/// the card shows on Android only, and in the preview build.
bool get lockScreenAvailable =>
    kPreview || (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);
