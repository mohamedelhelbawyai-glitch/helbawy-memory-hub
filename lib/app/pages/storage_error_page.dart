import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../shared/blocs/settings/settings_cubit.dart';
import '../../shared/widgets/layout/app_page.dart';
import '../../shared/widgets/stored_data_error.dart';

/// Stored data cannot be read. The app stays closed until a retry or a reset.
class StorageErrorPage extends StatelessWidget {
  const StorageErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      children: [
        SafeArea(
          child: StoredDataError(
            onRetry: () {
              context.read<SettingsCubit>().load();
              context.read<AppLockBloc>().add(const AppLockLoadEvent());
            },
          ),
        ),
      ],
    );
  }
}
