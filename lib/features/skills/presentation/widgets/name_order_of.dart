import 'package:flutter/widgets.dart';

import '../../domain/entities/name_order.dart';

/// A to Z for the app language: Arabic names first when the app is in Arabic.
NameOrder nameOrderOf(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar'
    ? NameOrder.arabicFirst
    : NameOrder.latinFirst;
