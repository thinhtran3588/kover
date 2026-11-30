import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kover/generated/l10n/app_localizations.dart';
import 'package:kover/riverpod/providers/google_drive_auth.dart';
import 'package:kover/utils/constants/kover_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The Google Drive account: the email with a sign out menu when signed in, a
/// sign in button when not. Hidden when Drive is unavailable.
class DriveAccountButton extends HookConsumerWidget {
  const DriveAccountButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final busy = useState(false);

    return switch (ref.watch(googleDriveAuthProvider).value) {
      DriveSignedIn(:final email) => PopupMenuButton<void>(
        icon: const Icon(KoverIcons.cloud),
        itemBuilder: (context) => [
          PopupMenuItem(enabled: false, child: Text(email)),
          PopupMenuItem(
            onTap: () => ref.read(googleDriveAuthProvider.notifier).signOut(),
            child: Text(l.signOutGoogle),
          ),
        ],
      ),
      DriveSignedOut() => TextButton(
        onPressed: busy.value
            ? null
            : () async {
                final messenger = ScaffoldMessenger.of(context);
                busy.value = true;
                try {
                  await ref.read(googleDriveAuthProvider.notifier).signIn();
                } catch (e) {
                  messenger.showSnackBar(SnackBar(content: Text('$e')));
                }
                if (context.mounted) busy.value = false;
              },
        child: Text(l.signIn),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
