import 'package:flutter/widgets.dart';

import '../../domain/entities/learning_title_order.dart';

/// A to Z for the app language: Arabic titles first when the app is in Arabic.
LearningTitleOrder learningTitleOrderOf(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar'
    ? LearningTitleOrder.arabicFirst
    : LearningTitleOrder.latinFirst;
