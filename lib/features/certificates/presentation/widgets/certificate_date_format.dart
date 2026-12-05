import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

/// A calendar date such as `14 Mar 2025`, in the screen's language.
String formatCertificateDate(BuildContext context, DateTime date) => DateFormat(
  'd MMM y',
  Localizations.localeOf(context).toString(),
).format(date);
