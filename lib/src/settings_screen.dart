import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app_settings.dart';
import 'shell_inks.dart';
import 'auth_service.dart';
import 'delete_account_tile.dart';
import 'language_flags.dart';
import 'shell_accent.dart';
import 'shell_backup.dart';
import 'shell_top_bar.dart'
    show ShellPlan, showShellAboutDialog, shellTopBarStrings;
import 'player_avatar_picker.dart';
import 'shell_preferences.dart';
import 'recovery_link.dart';
import 'shell_strings.dart';
import 'theme_toggle_button.dart';

/// A handler an app registers for an OAuth provider button ('google',
/// 'github', …). The shell renders the button and calls this on tap; the
/// provider flow itself (client IDs, redirects, server config) belongs to
/// the hosting app.
typedef OAuthProviderHandler = Future<void> Function();

/// The reference OAuth wiring for hosts using the shared web flow: maps
/// each provider id ('google', 'github' — anything the game server has
/// configured in its GoTrue/Supabase dashboard) to the account controller's
/// [AccountController.signInWithProvider], and 'mediasart' to
/// [AccountController.signInWithMediaSart] (the hub sign-in, shown as the
/// prominent "Sign in with MediaSart" button). Pass it straight in:
///
/// ```dart
/// SettingsScreen(oauthProviders: oauthPopupHandlers())
/// ```
///
/// Errors surface through the settings screen's snackbar; a dismissed
/// consent screen is a quiet no-op. Hosts running a custom flow (dedicated
/// callback page, a fully hand-rolled deep-link delivery) keep hand-rolling
/// their handlers map instead.
Map<String, OAuthProviderHandler> oauthPopupHandlers({
  List<String> providers = const ['mediasart', 'google', 'github'],
}) =>
    {
      for (final provider in providers)
        provider: provider == 'mediasart'
            ? () => account.signInWithMediaSart()
            : () => account.signInWithProvider(provider),
    };

/// Lets a hosting app wire the "connect your server" affordance inside the
/// account card: the shell asks [isConfigured] once on mount and shows the
/// hint + connect button until it answers true; [showConnectionDialog]
/// opens the app's own connection UI and reports whether a server ended up
/// configured (false/null = cancelled).
class ServerConnectionSetup {
  const ServerConnectionSetup(
      {required this.isConfigured, required this.showConnectionDialog});

  final Future<bool> Function() isConfigured;
  final Future<bool> Function(BuildContext context) showConnectionDialog;
}

/// The sections of [SettingsScreen], in the order every app shows them.
/// Pass the ones an app does not need in [SettingsScreen.hiddenSections].
enum ShellSettingsSection {
  /// Flags, one tap per language. First, so a player who cannot read the
  /// current language finds it at once.
  language,

  /// User name and avatar.
  profile,

  /// Sign-in, password, delete account.
  account,

  /// Day/night, colour, contrast.
  appearance,

  /// Backup and the app's data cards. Shown when there is something in it.
  data,

  /// The app's premium card. Shown when the app passes one.
  premium,

  /// Version and the About dialog.
  about,
}

/// The shared settings screen, hosted by the top bar's gear. Every app
/// shows the same sections in the same order ([ShellSettingsSection]):
///
///  * Language — flags for English, Italian, German, French, Spanish; one
///    tap switches ([appLocale]).
///  * Profile — user name and avatar (synced across apps).
///  * Account — the shared account card (or the host's own, through
///    [SettingsScreen.leadingSections]) and Delete account.
///  * Appearance — day/night, colour theme, high contrast.
///  * Data — backup export/import ([SettingsScreen.backup]) and the app's
///    data cards ([SettingsScreen.dataSections]).
///  * Premium — the app's [SettingsScreen.premiumSection].
///  * About — version and the About dialog.
///
/// Games append their own cards below these through [SettingsScreen.extraSections]
/// and wire server onboarding through [SettingsScreen.serverSetup] — the
/// shell itself never opens an app-specific dialog.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.gameId = 'app',
    this.extraSections = const <Widget>[],
    this.leadingSections = const <Widget>[],
    this.appearanceSection,
    this.oauthProviders = const <String, OAuthProviderHandler>{},
    this.serverSetup,
    this.showAccountCard = true,
    this.showEmailOnlySignIn = true,
    this.hiddenSections = const {},
    this.backup,
    this.dataSections = const <Widget>[],
    this.premiumSection,
    this.onRemoveAppData,
    this.showDeleteAccount = true,
    this.appName,
    this.onUpgradeToPremium,
    this.plan,
  });

  /// What "Upgrade to Premium" does in this app (open its store page or
  /// purchase flow). The button sits at the bottom of the screen; null
  /// hides it.
  final void Function(BuildContext context)? onUpgradeToPremium;

  /// The app's plan (usually its [ShellEntitlements]). Once it reads
  /// premium the upgrade button disappears. Null always shows the button.
  final ValueListenable<ShellPlan>? plan;

  /// Sections this app does not show.
  final Set<ShellSettingsSection> hiddenSections;

  /// The app's data, for the backup card (Data section).
  final ShellBackupSource? backup;

  /// The app's own cards in the Data section (e.g. local/cloud storage).
  final List<Widget> dataSections;

  /// The app's premium card (usually [PremiumOfflineCard]).
  final Widget? premiumSection;

  /// Deletes everything the app keeps for the player, when they choose
  /// "Remove my data from this app" in Delete account. Runs first, while
  /// the token still opens the app's database; throwing stops the removal.
  /// The app's id on the server is [gameId].
  final Future<void> Function()? onRemoveAppData;

  /// Shows "Delete account" while signed in. App stores require it for
  /// apps with accounts: keep it unless the host offers it elsewhere.
  final bool showDeleteAccount;

  /// The app name in the About dialog (defaults to the package's).
  final String? appName;

  /// Which game is hosting the screen. Tags the route so games can share
  /// the account/options plumbing while extending their own.
  final String gameId;

  /// Game-specific section cards, rendered below the shared ones (before
  /// the footer note).
  final List<Widget> extraSections;

  /// Host cards at the top of the Account section — for hosts that own
  /// identity themselves ([showAccountCard] false), such as
  /// [IdentityAccountCard].
  final List<Widget> leadingSections;

  /// Replaces the shared theme toggle and high-contrast card with one host
  /// card, for hosts that pick more of the look (a colour theme, say) and
  /// want it in a single place. The host then owns both controls.
  final Widget? appearanceSection;

  /// Provider handlers keyed by provider id ('google', 'github', …). A
  /// provider without a handler renders its button disabled.
  final Map<String, OAuthProviderHandler> oauthProviders;

  /// The app's server-connection onboarding, shown inside the account card
  /// while no game server is configured. Omitted on hosts that onboard
  /// elsewhere (cloud sign-in then explains itself through its error).
  final ServerConnectionSetup? serverSetup;

  /// Hosts that handle identity elsewhere (their own auth stack or screen)
  /// hide the shared email/sign-up card entirely; name and language cards
  /// still render, and the host appends its own sections below them.
  final bool showAccountCard;

  /// Hides the email-only "Sign in with email" button (the device-local
  /// record, no password, no server). Hosts with real cloud accounts set
  /// this false — the button would otherwise sit beside the cloud button
  /// and accept any address without proof, which players read as the
  /// cloud sign-in working with no password. Games without accounts keep
  /// the default.
  final bool showEmailOnlySignIn;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  String? _emailError;
  bool _cloudBusy = false;

  /// Whether a game-server connection is configured. Checked on init and
  /// after the app's connect dialog returns, so the cloud button can
  /// explain itself (and retry) before asking the player to host a room
  /// first.
  bool _serverConfigured = false;

  /// A registration awaiting its email confirmation (mirrors the account
  /// controller's parked signup; the mirror updates in setState paths).
  String? _pendingSignupEmail;
  final _codeController = TextEditingController();

  // -- Password reset + change ----------------------------------------------
  final _resetCodeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _currentPasswordController = TextEditingController();

  /// The address a reset email was sent to (mirrors the account
  /// controller's parked reset; non-null switches the account card to the
  /// reset sub-form).
  String? _resetEmail;

  /// True opens the change-password section on the signed-in card. It
  /// starts open when the player signed in with the server's temporary
  /// password (the forced-change UX) and stays reachable from a link on
  /// the card afterwards.
  bool _showChangePassword = false;

  /// A one-shot "Not now" on the flag-driven change form: the section
  /// closes until the player re-opens it from the card's link (or a new
  /// flagged session arms it again). Recovery ignores this — that form is
  /// mandatory until a new password is chosen.
  bool _changePasswordDismissed = false;

  @override
  void initState() {
    super.initState();
    _emailController.text = account.value?.email ?? '';
    _nameController.text = account.playerName;
    // The server flagged this session (must_change_password in the user
    // metadata — an admin-issued temporary password): open the
    // change-password form before the first frame.
    _showChangePassword = account.mustChangePassword;
    // Seed from the current state so the snackbar fires on a completion
    // that happens *while this screen is open* — not on a screen opened
    // after the fact (that player gets the amber hint instead).
    _wasResetPending = account.passwordResetPending;
    account.addListener(_onAccountChanged);
    // A flag tap switches the language from inside this screen: repaint
    // every section in it right away.
    appLocale.addListener(_onLocaleChanged);
    widget.serverSetup?.isConfigured().then((configured) {
      if (mounted) setState(() => _serverConfigured = configured);
    });
    // The splash and the top bar preload the locale; this covers settings
    // as the first screen (deep links, tests). No-op when already loaded.
    unawaited(appLocale.load());
    if (account.isLoaded) {
      _pendingSignupEmail = account.pendingSignupEmail;
      if (_pendingSignupEmail != null) {
        _emailController.text = _pendingSignupEmail!;
      }
      _resetEmail = account.pendingResetEmail;
    } else {
      account.load().then((_) {
        if (!mounted) return;
        final pending = account.pendingSignupEmail;
        final reset = account.pendingResetEmail;
        if (pending == null && reset == null) return;
        setState(() {
          _pendingSignupEmail = pending;
          if (pending != null) _emailController.text = pending;
          _resetEmail = reset;
        });
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _codeController.dispose();
    _resetCodeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _currentPasswordController.dispose();
    account.removeListener(_onAccountChanged);
    appLocale.removeListener(_onLocaleChanged);
    super.dispose();
  }

  /// The change-password form should be open (and stay reachable) while a
  /// recovery session is being completed.
  bool _wasResetPending = false;

  /// Every completion path for a recovery flow — the typed 6-digit code,
  /// a pasted whole link, a shell-delivered cold-start link — lands in the
  /// same place: [AccountController.passwordResetPending] flipping false →
  /// true. Watching the transition (not the individual calls) gives every
  /// path the same localized "pick a new password" snackbar, once per
  /// completion, without the calls knowing about the UI. The forced
  /// change-password form opens itself through the card's
  /// `passwordResetPending` condition — this only announces it.
  void _onAccountChanged() {
    final pending = account.passwordResetPending;
    final completed = pending && !_wasResetPending;
    _wasResetPending = pending;
    if (!completed || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(appLocale.strings.recoveryLinkCompleted),
      duration: const Duration(seconds: 4),
    ));
  }

  bool _providerEnabled(String id) => widget.oauthProviders.containsKey(id);

  /// Provider buttons follow what the app wires: an app offering Google
  /// alone shows no dead GitHub button. With nothing wired, both show
  /// disabled, as before, so the card still tells the player they exist.
  bool _showProvider(String id) =>
      _providerEnabled(id) ||
      !widget.oauthProviders.keys.any((k) => k == 'google' || k == 'github');

  /// Runs a provider flow the hosting app registered. Errors surface as a
  /// snackbar; success simply re-renders (the account notifier already
  /// carries the signed-in state).
  Future<void> _runProvider(String id) async {
    final handler = widget.oauthProviders[id];
    if (handler == null) return;
    try {
      await handler();
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  bool shown(ShellSettingsSection section) =>
      !widget.hiddenSections.contains(section);

  @override
  Widget build(BuildContext context) {
    final strings = appLocale.strings;
    final sectionTitles = settingsSectionTitles;
    // -- Player name ---------------------------------------------------------
    // Built once, placed in one of two spots (see [leadingSections]).
    final playerName = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.badge_outlined),
            const SizedBox(width: 8),
            Text(strings.playerNameHeader,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          ]),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('player-name-field'),
            controller: _nameController,
            decoration: InputDecoration(
              labelText: strings.playerNameLabel,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: _saveName,
          ),
          ProviderNameSuggestion(onUse: (name) {
            _nameController.text = name;
            _saveName(name);
          }),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('save-name'),
            onPressed: () => _saveName(_nameController.text),
            icon: const Icon(Icons.check),
            label: Text(strings.saveName),
          ),
          const SizedBox(height: 16),
          const PlayerAvatarPicker(),
        ]),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(strings.settingsTitle)),
      body: ListView(
          key: const ValueKey('settings-list'),
          padding: const EdgeInsets.all(16),
          children: [
            // -- Language (first: a player who cannot read the current
            // language must find this before anything else) --------------------
            if (shown(ShellSettingsSection.language)) ...[
              _SectionHeader(sectionTitles.language),
              const LanguageFlagPicker(),
            ],
            // -- Profile ---------------------------------------------------------
            if (shown(ShellSettingsSection.profile)) ...[
              _SectionHeader(sectionTitles.profile),
              playerName,
            ],
            // -- Account ---------------------------------------------------------
            if (shown(ShellSettingsSection.account)) ...[
              _SectionHeader(sectionTitles.account),
              ...widget.leadingSections,
              // -- Account (host may hide it and own identity elsewhere) ----------
              if (widget.showAccountCard) ...[
                ListenableBuilder(
                  listenable: account,
                  builder: (context, _) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              // The section header above names the card.
                              const Icon(Icons.person_outline),
                              const Spacer(),
                              Text(
                                account.value == null
                                    ? strings.guest
                                    : account.value!.provider,
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.mutedInk,
                                    fontSize: 12),
                              ),
                            ]),
                            const SizedBox(height: 12),
                            if (account.banned) ...[
                              // -- Centrally suspended account --------------------------------
                              Row(
                                  key: const ValueKey(
                                      'account-suspended-banner'),
                                  children: [
                                    Icon(Icons.block,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .dangerInk),
                                    const SizedBox(width: 8),
                                    Text(strings.accountSuspended,
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.2,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .dangerInk)),
                                  ]),
                              const SizedBox(height: 8),
                              Text(
                                strings.accountSuspendedUntil(
                                    account.bannedUntil.isEmpty
                                        ? '—'
                                        : account.bannedUntil),
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.mutedInk),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (_pendingSignupEmail != null) ...[
                              // -- Awaiting email confirmation ---------------------------------
                              Row(children: [
                                Icon(Icons.mark_email_unread_outlined,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .warningInk),
                                const SizedBox(width: 8),
                                Text(strings.checkYourInbox,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2)),
                              ]),
                              const SizedBox(height: 8),
                              Text(
                                strings.confirmationSent(_pendingSignupEmail!),
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.mutedInk),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                key: const ValueKey('verification-code-field'),
                                controller: _codeController,
                                decoration: InputDecoration(
                                  labelText: strings.verificationCodeLabel,
                                  hintText: strings.verificationCodeHint,
                                  border: const OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.number,
                                onSubmitted: (_) => _verifyCode(),
                              ),
                              const SizedBox(height: 8),
                              Row(children: [
                                FilledButton.icon(
                                  key: const ValueKey('verify-code'),
                                  onPressed: _cloudBusy ? null : _verifyCode,
                                  icon: _cloudBusy
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2))
                                      : const Icon(Icons.verified_outlined),
                                  label: Text(strings.confirm),
                                ),
                                const SizedBox(width: 8),
                                TextButton(
                                  key: const ValueKey('resend-confirmation'),
                                  onPressed:
                                      _cloudBusy ? null : _resendConfirmation,
                                  child: Text(strings.resendEmail),
                                ),
                              ]),
                              TextButton(
                                key: const ValueKey('cancel-pending'),
                                onPressed: _cancelPendingSignup,
                                child: Text(strings.useDifferentAddress),
                              ),
                            ] else if (_resetEmail != null &&
                                account.value == null) ...[
                              // -- Password reset in progress ----------------------------------
                              Row(children: [
                                Icon(Icons.lock_reset,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .warningInk),
                                const SizedBox(width: 8),
                                Text(strings.resetTitle,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2)),
                              ]),
                              const SizedBox(height: 8),
                              Text(
                                strings.resetSent(_resetEmail!),
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.mutedInk),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                key: const ValueKey('reset-code-field'),
                                controller: _resetCodeController,
                                decoration: InputDecoration(
                                  labelText: strings.resetCodeLabel,
                                  hintText: strings.resetCodeHint,
                                  border: const OutlineInputBorder(),
                                ),
                                onSubmitted: (_) => _verifyResetCode(),
                              ),
                              const SizedBox(height: 8),
                              Row(children: [
                                FilledButton.icon(
                                  key: const ValueKey('verify-reset'),
                                  onPressed:
                                      _cloudBusy ? null : _verifyResetCode,
                                  icon: _cloudBusy
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2))
                                      : const Icon(Icons.verified_outlined),
                                  label: Text(strings.confirm),
                                ),
                                const SizedBox(width: 8),
                                TextButton(
                                  key: const ValueKey('resend-reset'),
                                  onPressed: _cloudBusy ? null : _resendReset,
                                  child: Text(strings.resendReset),
                                ),
                              ]),
                              TextButton(
                                key: const ValueKey('cancel-reset'),
                                onPressed: _cloudBusy ? null : _cancelReset,
                                child: Text(strings.cancelReset),
                              ),
                            ] else if (account.value == null) ...[
                              Text(strings.signInPitch,
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .mutedInk)),
                              const SizedBox(height: 12),
                              TextField(
                                key: const ValueKey('email-field'),
                                controller: _emailController,
                                decoration: InputDecoration(
                                  labelText: strings.emailLabel,
                                  hintText: strings.emailHint,
                                  errorText: _emailError,
                                  border: const OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                key: const ValueKey('password-field'),
                                controller: _passwordController,
                                obscureText: true,
                                decoration: InputDecoration(
                                  labelText: strings.passwordLabel,
                                  hintText: strings.passwordHint,
                                  border: const OutlineInputBorder(),
                                ),
                                autofillHints: const [AutofillHints.password],
                              ),
                              const SizedBox(height: 8),
                              if (_providerEnabled('mediasart')) ...[
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton.tonalIcon(
                                    key: const ValueKey('oauth-mediasart'),
                                    onPressed: () => _runProvider('mediasart'),
                                    icon: const Icon(
                                        Icons.account_circle_outlined),
                                    label: Text(strings.signInWithMediaSart),
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                              Row(children: [
                                if (widget.showEmailOnlySignIn) ...[
                                  FilledButton.icon(
                                    key: const ValueKey('email-signin'),
                                    onPressed: _signIn,
                                    icon: const Icon(Icons.mail_outline),
                                    label: Text(strings.signInWithEmail),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                if (_showProvider('google')) ...[
                                  OutlinedButton(
                                    key: const ValueKey('oauth-google'),
                                    onPressed: _providerEnabled('google')
                                        ? () => _runProvider('google')
                                        : null,
                                    child: const Text('Google'),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                if (_showProvider('github'))
                                  OutlinedButton(
                                    key: const ValueKey('oauth-github'),
                                    onPressed: _providerEnabled('github')
                                        ? () => _runProvider('github')
                                        : null,
                                    child: const Text('GitHub'),
                                  ),
                              ]),
                              if (!_serverConfigured &&
                                  widget.serverSetup != null) ...[
                                const SizedBox(height: 8),
                                Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.dns_outlined,
                                          size: 16,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .warningInk),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          strings.serverOnboardingHint,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ]),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  key: const ValueKey('connect-server'),
                                  onPressed: () async {
                                    final configured = await widget.serverSetup!
                                        .showConnectionDialog(context);
                                    if (configured && mounted) {
                                      setState(() => _serverConfigured = true);
                                    }
                                  },
                                  icon: const Icon(Icons.lan_outlined),
                                  label: Text(strings.connectGameServer),
                                ),
                              ],
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  key: const ValueKey('cloud-signin'),
                                  onPressed: _cloudBusy ? null : _cloudSignIn,
                                  icon: _cloudBusy
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2))
                                      : const Icon(Icons.cloud_outlined),
                                  label: Text(strings.createOrSignInCloud),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  key: const ValueKey('forgot-password'),
                                  onPressed:
                                      _cloudBusy ? null : _startPasswordReset,
                                  child: Text(strings.forgotPassword),
                                ),
                              ),
                            ] else ...[
                              if (account.isCloudSignedIn &&
                                  (_showChangePassword ||
                                      account.passwordResetPending ||
                                      (account.mustChangePassword &&
                                          !_changePasswordDismissed))) ...[
                                // -- Change password: forced after recovery (the
                                // session has no password the player knows),
                                // forced by the server's must_change_password
                                // flag (an admin-issued temporary password),
                                // or opened from the card's link. The
                                // current-password field joins only when the
                                // player asked for it — the recovery and flag
                                // sessions already proved their password.
                                Text(strings.signedInAs(account.value!.email),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(
                                  account.passwordResetPending
                                      ? strings.changePasswordHint
                                      : strings.changePasswordSectionHint,
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .warningInk),
                                ),
                                const SizedBox(height: 12),
                                if (!account.passwordResetPending &&
                                    !account.mustChangePassword) ...[
                                  TextField(
                                    key: const ValueKey(
                                        'current-password-field'),
                                    controller: _currentPasswordController,
                                    obscureText: true,
                                    decoration: InputDecoration(
                                      labelText: strings.currentPasswordLabel,
                                      border: const OutlineInputBorder(),
                                    ),
                                    autofillHints: const [
                                      AutofillHints.password
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                TextField(
                                  key: const ValueKey('new-password-field'),
                                  controller: _newPasswordController,
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    labelText: strings.newPasswordLabel,
                                    hintText: strings.newPasswordHint,
                                    border: const OutlineInputBorder(),
                                  ),
                                  autofillHints: const [
                                    AutofillHints.newPassword
                                  ],
                                  onSubmitted: (_) =>
                                      (account.passwordResetPending ||
                                              account.mustChangePassword)
                                          ? _submitNewPassword()
                                          : _changePassword(),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  key: const ValueKey('confirm-password-field'),
                                  controller: _confirmPasswordController,
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    labelText: strings.newPasswordConfirmLabel,
                                    border: const OutlineInputBorder(),
                                  ),
                                  autofillHints: const [
                                    AutofillHints.newPassword
                                  ],
                                  onSubmitted: (_) =>
                                      (account.passwordResetPending ||
                                              account.mustChangePassword)
                                          ? _submitNewPassword()
                                          : _changePassword(),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton.icon(
                                    key: const ValueKey('save-new-password'),
                                    onPressed: _cloudBusy
                                        ? null
                                        : (account.passwordResetPending ||
                                                account.mustChangePassword)
                                            ? _submitNewPassword
                                            : _changePassword,
                                    icon: _cloudBusy
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2))
                                        : const Icon(Icons.save_outlined),
                                    label: Text(strings.changePassword),
                                  ),
                                ),
                                if (account.mustChangePassword) ...[
                                  // The flag nags but doesn't imprison: a
                                  // temporary-password session can be left
                                  // (the player knows that password), so the
                                  // card is one dismissal away.
                                  const SizedBox(height: 4),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      key: const ValueKey('not-now-password'),
                                      onPressed: _cloudBusy
                                          ? null
                                          : () => setState(() {
                                                _showChangePassword = false;
                                                _changePasswordDismissed = true;
                                              }),
                                      child: Text(strings.notNow),
                                    ),
                                  ),
                                ],
                              ] else ...[
                                if (account.value!.provider == 'email')
                                  Text(strings.signedInAs(account.value!.email),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600))
                                else
                                  Text(
                                      strings.signedInWithProvider(
                                          account.value!.provider,
                                          account.value!.email),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                Text(
                                  account.isCloudSignedIn
                                      ? strings.cloudAccountReady
                                      : strings.deviceLocalAccount,
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .mutedInk,
                                      fontSize: 12),
                                ),
                                if (account.value!.provider == 'github') ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    strings.githubGrantNote,
                                    key: const ValueKey('github-grant-note'),
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .warningInk,
                                        fontSize: 12),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  key: const ValueKey('signout'),
                                  // signOut is async (prefs write + best-effort server call)
                                  // but its notifier update is synchronous — call it outside
                                  // setState; wrapping it inside would return a Future from
                                  // the callback and throw.
                                  onPressed: () {
                                    account.signOut();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.logout),
                                  label: Text(strings.signOut),
                                ),
                                if (account.isCloudSignedIn) ...[
                                  const SizedBox(height: 4),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      key: const ValueKey(
                                          'open-change-password'),
                                      onPressed: _cloudBusy
                                          ? null
                                          : () => setState(() {
                                                _showChangePassword = true;
                                                _changePasswordDismissed =
                                                    false;
                                              }),
                                      child: Text(strings.changePassword),
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ]),
                    ),
                  ),
                ),
              ],
              if (widget.showDeleteAccount)
                ShellDeleteAccountTile(
                  appId: widget.gameId,
                  appName: widget.appName,
                  beforeRemove: widget.onRemoveAppData,
                ),
            ],
            // -- Appearance ------------------------------------------------------
            if (shown(ShellSettingsSection.appearance)) ...[
              _SectionHeader(sectionTitles.appearance),
              if (widget.appearanceSection != null) ...[
                widget.appearanceSection!,
                const SizedBox(height: 8),
              ] else ...[
                // -- Theme ----------------------------------------------------------
                Card(
                  child: ListTile(
                    key: const ValueKey('theme-tile'),
                    leading: const Icon(Icons.brightness_6_outlined),
                    title: Text(sectionTitles.dayNight),
                    trailing: ThemeToggleButton(),
                  ),
                ),
                // -- Colour ---------------------------------------------------------
                if (appAccent.available) const AccentPicker(),

                // -- Contrast -------------------------------------------------------
                // A switch, not just the bar's icon button: settings is where a
                // player looks for accessibility, and the subtitle says what the
                // mode changes rather than leaving it to inference from the tint.
                Card(
                  child: ListenableBuilder(
                    listenable: appContrast,
                    builder: (context, _) => SwitchListTile(
                      key: const ValueKey('contrast-tile'),
                      secondary: Icon(appContrast.enabled
                          ? Icons.contrast
                          : Icons.contrast_outlined),
                      title: Text(strings.highContrastTooltip),
                      subtitle: Text(strings.highContrastHint),
                      value: appContrast.enabled,
                      onChanged: (on) => appContrast.enabled = on,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
            // -- Data ------------------------------------------------------------
            if (shown(ShellSettingsSection.data) &&
                (widget.backup != null || widget.dataSections.isNotEmpty)) ...[
              _SectionHeader(sectionTitles.data),
              if (widget.backup != null)
                ShellBackupCard(source: widget.backup!),
              ...widget.dataSections,
            ],
            // -- Premium ---------------------------------------------------------
            if (shown(ShellSettingsSection.premium) &&
                widget.premiumSection != null) ...[
              _SectionHeader(sectionTitles.premium),
              widget.premiumSection!,
            ],
            // -- About -----------------------------------------------------------
            if (shown(ShellSettingsSection.about)) ...[
              _SectionHeader(sectionTitles.about),
              Card(
                child: ListTile(
                  key: const ValueKey('settings-about'),
                  leading: const Icon(Icons.info_outline),
                  title: Text(sectionTitles.aboutApp),
                  subtitle: _VersionLine(),
                  onTap: () =>
                      showShellAboutDialog(context, appName: widget.appName),
                ),
              ),
            ],
            const SizedBox(height: 8),
            // -- Game sections ---------------------------------------------------
            ...widget.extraSections,
            // -- Upgrade to Premium (the app wires what it does) ----------------
            if (widget.onUpgradeToPremium != null)
              ValueListenableBuilder<ShellPlan>(
                valueListenable: widget.plan ?? _alwaysFree,
                builder: (context, plan, _) => plan == ShellPlan.premium
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: FilledButton.icon(
                          key: const ValueKey('upgrade-premium'),
                          style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48)),
                          icon: const Icon(Icons.workspace_premium),
                          label: Text(sectionTitles.upgrade),
                          onPressed: () => widget.onUpgradeToPremium!(context),
                        ),
                      ),
              ),
            // Provenance line: where each shared preference currently comes
            // from (account / this device / default). Rebuilds on any of the
            // surfaces it reads: the controller (a sign-in's pull lands
            // mid-visit) and the notifiers (an edit while settings is open).
            AnimatedBuilder(
              key: const ValueKey('pref-provenance'),
              animation: Listenable.merge([account, appTheme, appLocale]),
              builder: (context, _) => Text(
                _provenanceLine(),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.mutedInk,
                    fontSize: 11),
              ),
            ),
            Text(
              strings.settingsFooter,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.mutedInk, fontSize: 11),
            ),
          ]),
    );
  }

  /// The provenance line: one comma-separated clause per shared
  /// preference, saying where its current value came from — the account,
  /// this device, or the app default. Keys on their defaults read
  /// "app default" so the line stays a stable, complete sentence.
  String _provenanceLine() {
    final strings = appLocale.strings;
    String clause(ShellPrefKey key, String label) {
      final from = switch (account.preferenceOrigin(key)) {
        ShellPrefOrigin.cloud => strings.prefFromAccount,
        ShellPrefOrigin.local => strings.prefFromDevice,
        ShellPrefOrigin.device => strings.prefFromDefault,
      };
      return '$label $from';
    }

    return [
      clause(ShellPrefKey.theme, strings.prefTheme),
      clause(ShellPrefKey.locale, strings.prefLanguage),
      clause(ShellPrefKey.playerName, strings.prefPlayerName),
    ].join(', ');
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!valid) {
      setState(() => _emailError = appLocale.strings.invalidEmail);
      return;
    }
    setState(() {
      _emailError = null;
      account.signInWithEmail(email);
    });
  }

  /// Cloud round-trip: registers the account on the game server on first
  /// use, verifies the password after that, and persists the session.
  /// Errors surface inline (validation) or as a snackbar (server answers).
  /// When no server connection exists yet and the app offers one, the
  /// connect dialog opens once and the attempt retries immediately — a
  /// fresh player can register straight from settings without visiting
  /// multiplayer first.
  Future<void> _cloudSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _emailError = appLocale.strings.invalidEmail);
      return;
    }
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(appLocale.strings.shortPassword)),
      );
      return;
    }
    if (!_serverConfigured && widget.serverSetup != null) {
      final configured =
          await widget.serverSetup!.showConnectionDialog(context);
      if (!mounted) return;
      if (!configured) return; // player cancelled
      setState(() => _serverConfigured = true);
    }
    setState(() {
      _emailError = null;
      _cloudBusy = true;
    });
    try {
      await account.signInWithPassword(email, password);
      if (mounted) setState(() {});
    } on AuthException catch (error) {
      if (!mounted) return;
      // The server registered the address but withheld the session until
      // the confirmation email is verified — switch to the inbox flow.
      if (error.code == 'email_not_confirmed') {
        await account.parkPendingSignup(email);
        setState(() => _pendingSignupEmail = email);
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _cloudBusy = false);
    }
  }

  /// Confirms the parked registration with the emailed code (or link token).
  ///
  /// The typed code is normalized to digits only before it is sent — the
  /// confirmation token is a short numeric code, and a paste can carry
  /// stray spaces, hyphens or newlines that should not make a correct code
  /// fail. On failure the snackbar names the email the shell sent the code
  /// to and the exact code it sent, so a wrong / expired / already-used
  /// code is diagnosable instead of mysterious.
  Future<void> _verifyCode() async {
    final raw = _codeController.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(appLocale.strings.enterCode)));
      return;
    }
    final code = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${appLocale.strings.enterCode} (digits only)')));
      return;
    }
    setState(() => _cloudBusy = true);
    try {
      await account.confirmSignupCode(code);
      if (mounted) {
        setState(() {
          _pendingSignupEmail = null;
          _codeController.clear();
        });
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).removeCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: AuthFailureSnack(
              key: const ValueKey('confirm-code-failure'),
              summary: appLocale.strings
                  .confirmationCodeFailed(_pendingSignupEmail ?? '', code),
              detail: error.detail,
              request: 'POST /auth/v1/verify',
              sent: '{email: ${_pendingSignupEmail ?? ""}, token: $code}',
            ),
            duration: const Duration(minutes: 3),
            behavior: SnackBarBehavior.floating));
      }
    } finally {
      if (mounted) setState(() => _cloudBusy = false);
    }
  }

  /// Re-sends the confirmation email for the parked registration.
  Future<void> _resendConfirmation() async {
    try {
      await account.resendSignupConfirmation();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(appLocale.strings.confirmationResent)));
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  /// Abandons the parked registration — back to the sign-in form.
  Future<void> _cancelPendingSignup() async {
    await account.cancelPendingSignup();
    if (mounted) {
      setState(() {
        _pendingSignupEmail = null;
        _codeController.clear();
      });
    }
  }

  // -- Password reset + change ----------------------------------------------

  /// Sends the reset email for the address in the email field and parks it
  /// — the card switches to the reset-code sub-form.
  Future<void> _startPasswordReset() async {
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _emailError = appLocale.strings.invalidEmail);
      return;
    }
    if (!_serverConfigured && widget.serverSetup != null) {
      final configured =
          await widget.serverSetup!.showConnectionDialog(context);
      if (!mounted || !configured) return; // player cancelled
      setState(() => _serverConfigured = true);
    }
    setState(() => _cloudBusy = true);
    try {
      await account.requestPasswordReset(email);
      await account.parkPasswordReset(email);
      if (mounted) {
        setState(() {
          _resetEmail = email;
          _resetCodeController.clear();
        });
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _cloudBusy = false);
    }
  }

  /// The change-password section on the signed-in card: verifies the
  /// current password with a plain sign-in, then PUTs the new one. Runs
  /// through the same `_submitNewPassword` as the forced form, so both
  /// paths share validation and error surfacing.
  Future<void> _changePassword() async {
    final current = _currentPasswordController.text;
    if (current.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(appLocale.strings.enterCurrentPassword)),
      );
      return;
    }
    setState(() => _cloudBusy = true);
    try {
      // Proves the current password (and re-locks the session):
      // a wrong one surfaces the server's own invalid-credentials error.
      await account.signInWithPassword(account.value!.email, current);
      final password = _newPasswordController.text;
      if (password.length < 6) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(appLocale.strings.shortPassword)),
          );
        }
        return;
      }
      if (password != _confirmPasswordController.text) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(appLocale.strings.passwordMismatch)),
          );
        }
        return;
      }
      await _submitNewPassword();
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _cloudBusy = false);
    }
  }

  /// Verifies the reset code: on success the player is signed in and the
  /// account card switches to the forced change-password form.
  Future<void> _verifyResetCode() async {
    final code = _resetCodeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(appLocale.strings.enterCode)));
      return;
    }
    // A whole pasted link (the `{{ .ConfirmationURL }}` template's email
    // copied instead of its code) completes the same flow.
    final pasted = recoveryLinkFromClipboardText(code);
    if (pasted != null) {
      setState(() => _cloudBusy = true);
      try {
        await account.completeRecoveryLink(pasted);
        if (mounted) {
          setState(() {
            _resetEmail = null;
            _resetCodeController.clear();
          });
        }
      } on AuthException catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message)));
        }
      } finally {
        if (mounted) setState(() => _cloudBusy = false);
      }
      return;
    }
    setState(() => _cloudBusy = true);
    try {
      await account.verifyRecoveryCode(code);
      if (mounted) {
        setState(() {
          _resetEmail = null;
          _resetCodeController.clear();
        });
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _cloudBusy = false);
    }
  }

  /// Re-sends the reset email for the parked address.
  Future<void> _resendReset() async {
    try {
      await account.resendPasswordReset();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(appLocale.strings.resetEmailSent)));
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  /// Abandons the reset — back to the sign-in form.
  Future<void> _cancelReset() async {
    await account.cancelPasswordReset();
    if (mounted) {
      setState(() {
        _resetEmail = null;
        _resetCodeController.clear();
      });
    }
  }

  /// Applies the new password: validates both fields agree and are long
  /// enough, calls the controller, and clears the form on success.
  Future<void> _submitNewPassword() async {
    final password = _newPasswordController.text;
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(appLocale.strings.shortPassword)),
      );
      return;
    }
    if (password != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(appLocale.strings.passwordMismatch)),
      );
      return;
    }
    setState(() => _cloudBusy = true);
    try {
      await account.changePassword(password);
      if (mounted) {
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        _currentPasswordController.clear();
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(appLocale.strings.passwordChanged)));
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _cloudBusy = false);
    }
  }

  Future<void> _saveName(String name) async {
    await account.setPlayerName(name);
    if (mounted) setState(() {});
  }
}

/// A snackbar for an auth failure that shows the usual one-line summary,
/// plus an expandable body with the raw server response when one was
/// captured. The body is what lets a player (or a dev reading the device)
/// match the failure against the server log.
///
/// Keep this in the settings screen for now: it is the place that
/// surfaces confirm-code and password-recovery failures, which are the
/// flows where a raw server response is most useful to a human.
class AuthFailureSnack extends StatefulWidget {
  const AuthFailureSnack({
    super.key,
    required this.summary,
    this.detail,
    required this.request,
    required this.sent,
  });

  final String summary;
  final AuthFailureDetail? detail;
  final String request;
  final String sent;

  @override
  State<AuthFailureSnack> createState() => _AuthFailureSnackState();
}

class _AuthFailureSnackState extends State<AuthFailureSnack> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = widget.detail;
    final hasDetail = detail != null &&
        (detail.isParsedJsonError || detail.rawBody?.isNotEmpty == true);

    Widget body = Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.summary,
            style: theme.textTheme.bodyMedium,
          ),
          if (hasDetail && _expanded) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 6),
            _mono('Server response', detail.statusCode.toString()),
            if (detail.errorCode != null)
              _mono('error_code', detail.errorCode!),
            if (detail.message != null) _mono('msg', detail.message!),
            const SizedBox(height: 6),
            _mono('Request', widget.request),
            _mono('Sent', widget.sent),
            if (detail.rawBody != null) _mono('Raw body', detail.rawBody!),
          ],
        ],
      ),
    );

    Widget action = hasDetail && !_expanded
        ? InkWell(
            onTap: () => setState(() => _expanded = true),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Show technical details',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_drop_down,
                  size: 16,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ],
            ),
          )
        : (hasDetail && _expanded)
            ? TextButton(
                onPressed: () => setState(() => _expanded = false),
                child: const Text('Hide technical details'),
              )
            : const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: body),
            const SizedBox(width: 8),
            action,
          ],
        ),
      ],
    );
  }

  Widget _mono(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              softWrap: true,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// The plan when the app passes none: the upgrade button always shows.
final _alwaysFree = ValueNotifier<ShellPlan>(ShellPlan.free);

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

/// "Version 1.2.3+45", once the platform answers.
class _VersionLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo?>(
      future: PackageInfo.fromPlatform()
          .then<PackageInfo?>((info) => info)
          .catchError((Object _) => null),
      builder: (context, snapshot) {
        final info = snapshot.data;
        return Text(info == null
            ? ''
            : '${shellTopBarStrings.version} ${info.version}+${info.buildNumber}');
      },
    );
  }
}

/// The section headers' text (and the upgrade button), in the app's language.
({
  String profile,
  String account,
  String appearance,
  String language,
  String data,
  String premium,
  String about,
  String aboutApp,
  String dayNight,
  String upgrade,
}) get settingsSectionTitles => switch (appLocale.value) {
      ShellLanguage.italiano => (
          profile: 'PROFILO',
          account: 'ACCOUNT',
          appearance: 'ASPETTO',
          language: 'LINGUA',
          data: 'DATI',
          premium: 'PREMIUM',
          about: 'INFORMAZIONI',
          aboutApp: 'Informazioni sull’app',
          dayNight: 'Giorno / notte',
          upgrade: 'Passa a Premium',
        ),
      ShellLanguage.deutsch => (
          profile: 'PROFIL',
          account: 'KONTO',
          appearance: 'DARSTELLUNG',
          language: 'SPRACHE',
          data: 'DATEN',
          premium: 'PREMIUM',
          about: 'INFO',
          aboutApp: 'Über diese App',
          dayNight: 'Tag / Nacht',
          upgrade: 'Auf Premium upgraden',
        ),
      ShellLanguage.francais => (
          profile: 'PROFIL',
          account: 'COMPTE',
          appearance: 'APPARENCE',
          language: 'LANGUE',
          data: 'DONNÉES',
          premium: 'PREMIUM',
          about: 'À PROPOS',
          aboutApp: 'À propos de cette app',
          dayNight: 'Jour / nuit',
          upgrade: 'Passer à Premium',
        ),
      ShellLanguage.espanol => (
          profile: 'PERFIL',
          account: 'CUENTA',
          appearance: 'APARIENCIA',
          language: 'IDIOMA',
          data: 'DATOS',
          premium: 'PREMIUM',
          about: 'ACERCA DE',
          aboutApp: 'Acerca de esta app',
          dayNight: 'Día / noche',
          upgrade: 'Pasar a Premium',
        ),
      ShellLanguage.english || null => (
          profile: 'PROFILE',
          account: 'ACCOUNT',
          appearance: 'APPEARANCE',
          language: 'LANGUAGE',
          data: 'DATA',
          premium: 'PREMIUM',
          about: 'ABOUT',
          aboutApp: 'About this app',
          dayNight: 'Day / night',
          upgrade: 'Upgrade to Premium',
        ),
    };
