/// The Kommons: everything a kjhrono app hosts before its own
/// content starts — the shared top bar (account, plan, storage, theme),
/// the account/auth flow (email sign-in plus provider seams), the settings
/// screen those controls open, and the persisted day/night theme.
///
/// Games consume this as a path (or later git) dependency and supply their
/// identity through the seams each widget exposes: [ShellTopBar.settingsBuilder]
/// decides which settings screen opens, [SettingsScreen]'s `extraSections`
/// append game-specific cards below the shared ones, and the OAuth provider
/// map turns the Google/GitHub buttons into live flows per app.
library;

export 'src/app_settings.dart';
export 'src/shell_top_bar.dart';
export 'src/shell_entitlements.dart';
export 'src/premium_offline_card.dart';
export 'src/shell_avatar.dart';
export 'src/shell_accent.dart';
export 'src/language_flags.dart';
export 'src/shell_backup.dart';
export 'src/delete_account_tile.dart';
export 'src/player_avatar_picker.dart';
export 'src/high_contrast.dart';
export 'src/high_contrast_toggle_button.dart';
export 'src/shell_inks.dart';
export 'src/reveal_highlight.dart';
export 'src/theme_toggle_button.dart';
export 'src/auth_service.dart';
export 'src/settings_screen.dart';
export 'src/identity_account_card.dart';
export 'src/shell_strings.dart';
export 'src/shell_preferences.dart';
export 'src/app_splash.dart';
export 'src/oauth_popup_launcher.dart';
export 'src/oauth_session_link.dart';
export 'src/oauth_revoke.dart';
export 'src/confirmation_link.dart';
export 'src/recovery_link.dart';
export 'src/shell_app.dart';

/// Email identity subpackage (RegisterLink, RegistrationFlow, SignInFlow...)
/// — import as `package:kommons/email_auth_kit.dart`.
///
/// `AuthSession` is hidden here: the kit and this shell each define their
/// own `AuthSession` (the kit's is the email-auth session slice; this
/// package's is the shell session in `src/auth_service.dart`). Re-exporting
/// both under one library made `package:kommons/kommons.dart` ambiguous.
/// Consumers that want the kit's session type import
/// `package:mediasart_auth_client/mediasart_auth_client.dart` (or
/// `package:kommons/email_auth_kit.dart`) directly.
export 'email_auth_kit.dart' hide AuthSession;

// Multiplayer core: seat model, sync transport contracts and implementations,
// room registry, server connection dialog, banner color picker.
export 'src/multiplayer/lobby_seat.dart';
export 'src/multiplayer/game_sync.dart';
export 'src/multiplayer/game_sync_service.dart';
export 'src/multiplayer/cloud_room_service.dart';
export 'src/multiplayer/game_server_dialog.dart';
export 'src/multiplayer/banner_color_picker.dart';
export 'src/multiplayer/lobby_wizard.dart';
export 'src/multiplayer/lobby_step.dart';
export 'src/multiplayer/lobby_entry.dart';
export 'src/multiplayer/lobby_roster.dart';
export 'src/multiplayer/qr_share.dart';
export 'src/multiplayer/join_link.dart';
export 'src/multiplayer/join_scan.dart';
export 'src/multiplayer/cloud_room_card.dart';
export 'src/multiplayer/cloud_handover_section.dart';
