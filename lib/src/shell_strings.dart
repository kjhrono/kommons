import 'package:flutter/material.dart';

/// The user-facing languages the shell ships. [code] is the BCP-47 tag
/// persisted in SharedPreferences and handed to `Locale` by hosts;
/// [nativeName] is how the language calls itself — always rendered in its
/// own language, so a player who cannot read the current UI can still find
/// their language in the picker.
enum ShellLanguage {
  english('en', 'English'),
  italiano('it', 'Italiano'),
  deutsch('de', 'Deutsch'),
  francais('fr', 'Français'),
  espanol('es', 'Español');

  const ShellLanguage(this.code, this.nativeName);

  final String code;
  final String nativeName;

  /// The language as a MaterialApp locale.
  Locale get locale => Locale(code);
}

/// Every user-facing string the shared shell renders, per language.
///
/// The default constructor IS the English catalog — the shell's historical
/// strings, kept byte-identical so the consumers' text pins (widget keys are
/// API, and so are the strings their tests find) keep passing. Other
/// languages arrive as additional named constructors; adding one means an
/// enum value, a constructor, and a line in [forLanguage].
///
/// Host-supplied text (the splash's `appName`/`description`/flavor lines,
/// step titles, game-section cards) is the host's to localize — the shell
/// only carries its own vocabulary. Interpolated strings are methods so the
/// word order can differ per language.
@immutable
class ShellStrings {
  const ShellStrings({
    // Top bar.
    this.switchThemeTooltip = 'Switch day/night theme',
    this.highContrastTooltip = 'High-contrast mode',
    this.settingsTooltip = 'Settings',
    this.themeSystemLabel = 'System',

    // Splash.
    this.newGame = 'NEW GAME',
    this.continueDefault = 'CONTINUE',
    this.noSavedGames = 'NO SAVED GAMES',
    // Settings screen.
    this.settingsTitle = 'SETTINGS',
    this.accountHeader = 'ACCOUNT',
    this.guest = 'Guest',
    this.checkYourInbox = 'CHECK YOUR INBOX',
    this.verificationCodeLabel = 'Verification code',
    this.verificationCodeHint = 'the 6 digits from the email',
    this.confirm = 'Confirm',
    this.resendEmail = 'Resend email',
    this.useDifferentAddress = 'Use a different address',
    this.accountSuspended = 'ACCOUNT SUSPENDED',
    this.accountSuspendedUntilPattern =
        'This account is suspended (until {until}). Sign in is disabled until the suspension is lifted.',
    this.signInPitch =
        'Sign in to keep your name, saves and shared games on the cloud. Email comes first; other providers can join later.',
    this.emailLabel = 'Email',
    this.emailHint = 'you@example.com',
    this.passwordLabel = 'Password (cloud account)',
    this.passwordHint = '6+ characters — registers on first use',
    this.signInWithEmail = 'Sign in with email',
    this.signInWithMediaSart = 'Sign in with MediaSart',
    this.serverOnboardingHint =
        'Cloud accounts register on your game server — connect once below (the same connection online multiplayer uses).',
    this.connectGameServer = 'Connect game server',
    this.createOrSignInCloud = 'Create / sign in to cloud account',
    this.cloudAccountReady =
        'Cloud account — verified by your game server, ready for cloud saves.',
    this.deviceLocalAccount =
        'Remembered on this device only. Add a password above for a cloud account.',
    this.signOut = 'Sign out',
    this.playerNameHeader = 'USER NAME',
    this.playerNameLabel = 'How the realm addresses you',
    this.saveName = 'Save name',
    this.language = 'Language',
    this.moreLanguagesComing = 'more languages coming',
    this.settingsFooter =
        'Settings are stored on this device. Signing in prepares them for cloud sync.',
    this.highContrastHint =
        'Thicker outlines and full-strength ink: text and structure stop depending on colour alone.',
    this.prefTheme = 'Theme',
    this.prefLanguage = 'Language',
    this.prefPlayerName = 'User name',
    this.prefFromAccount = 'from your account',
    this.prefFromDevice = 'from this device',
    this.prefFromDefault = 'app default',
    this.invalidEmail = 'Enter a valid email address',
    this.shortPassword = 'Choose a password of at least 6 characters.',
    this.enterCode = 'Enter the code from the email.',
    this.confirmationCodeFailedPattern =
        'Wrong code for {email}. The server received: {code}',
    this.confirmationResent = 'Confirmation email sent again.',
    this.forgotPassword = 'Forgot password?',
    this.resetTitle = 'RESET PASSWORD',
    this.resetSentPattern =
        'If an account exists for {email}, a reset email is on its way. Enter the code it carries — or open its link — to sign back in.',
    this.resetCodeLabel = 'Reset code',
    this.resetCodeHint = 'the code from the reset email',
    this.resendReset = 'Resend reset email',
    this.cancelReset = 'Cancel',
    this.resetEmailSent = 'Reset email sent.',
    this.changePassword = 'Change password',
    this.changePasswordHint =
        'You are signed in with a temporary password. Choose a new one to finish recovering your account.',
    this.recoveryLinkCompleted =
        'Signed back in. Pick a new password to finish recovering your account.',
    this.changePasswordSectionHint = 'Pick a new password for your account.',
    this.currentPasswordLabel = 'Current password',
    this.enterCurrentPassword = 'Enter your current password first.',
    this.newPasswordLabel = 'New password',
    this.newPasswordHint = '6+ characters',
    this.newPasswordConfirmLabel = 'Repeat the new password',
    this.passwordMismatch = 'The two passwords do not match.',
    this.passwordChanged = 'Password changed.',
    this.passwordChangeFailed = 'Could not change the password',
    this.cancel = 'Cancel',
    this.notNow = 'Not now',
    this.preferencesSynced = 'Preferences loaded from your account',
    // Lobby wizard.
    this.back = 'Back',
    this.continueLabel = 'Continue',
    this.chosenValues = 'CHOSEN VALUES',
    this.showAllValues = 'Show every chosen value',
    // Interpolated patterns ({tokens} replaced by the methods below).
    this.welcomePattern = 'Welcome, {name}, to {app}',
    this.welcomeBackPattern = 'Welcome back, {name} — {app} awaits',
    this.signedInAsPattern = 'Signed in as {email}',
    this.signedInWithProviderPattern = 'Signed in with {provider} · {email}',
    this.githubGrantNote =
        'GitHub access must also be revoked on github.com (Settings → Applications) — signing out here cannot reach it.',
    this.confirmationSentPattern =
        'We sent a confirmation to {email}. Enter the code from the email — or open its link — to finish registering.',
    this.stepHeaderPattern = 'Step {step} of {total} — {title}',
    this.editStepPattern = 'Edit {step}',
    // Multiplayer core (room card, handover section, server dialog).
    this.hostedHere = ' — hosted here',
    this.claimHost = 'Claim host',
    this.roomOptions = 'Room options',
    this.hostOfThisRoom = 'Host of this room',
    this.youSuffix = '(you)',
    this.readyLabel = 'is ready',
    this.notReadyLabel = 'has not readied up yet',
    this.passwordProtected = 'password-protected',
    this.notStartedYet = 'not started yet',
    this.cancelHandover = 'Cancel handover',
    this.handOverHost = 'Hand over host',
    this.promoteSeatHint = 'Promote a seat; the world continues',
    this.deleteRoom = 'Delete room',
    this.endsWorldHint = 'Ends the world for every seat',
    this.leaveRoom = 'Leave room',
    this.seatLeavesHint = 'Your seat leaves; the world continues',
    this.chooseHostBody =
        'Choose the seat that becomes the host. The world keeps running; they claim host powers from their device.',
    this.keepIt = 'Keep it',
    this.deleteForEveryone = 'Delete for everyone',
    this.stay = 'Stay',
    this.leave = 'Leave',
    this.pendingHandovers = 'PENDING HOST HANDOVERS',
    this.dialogServerTitle = 'Game server',
    this.serverUrlLabel = 'Server URL',
    this.serverUrlHint = 'e.g. https://games.example.org',
    this.anonKeyLabel = 'Supabase anon key',
    this.anonKeyHint = 'empty for a bare PostgREST',
    this.anonKeyHelper = 'VM: grep ANON_KEY env · Studio → Settings → API',
    this.connect = 'Connect',
    this.worldTitlePattern = 'World {code}',
    this.clockStatusPattern = 'clock {n}',
    this.hostHandoverPendingPattern = 'host handover to {name} pending',
    this.acceptPromotionPattern =
        'Accept the promotion of {name} on this device',
    this.withdrawPromotionPattern = 'Withdraw the pending promotion of {name}',
    this.handoverPickerTitlePattern = 'Hand over world {code}',
    this.deleteRoomTitlePattern = 'Delete world {code}?',
    this.deleteRoomBodyPattern =
        'The room is removed for every seat — {seats}. Their devices keep nothing but their local saves. This cannot be undone.',
    this.leaveRoomTitlePattern = 'Leave world {code}?',
    this.leaveRoomBodyAllPattern =
        'Your seat departs and the world keeps running for {seats} — your local save stays on this device.',
    this.leaveRoomBodySeatPattern =
        'Your seat ({name}) is removed from the roster. The world keeps running for {others}.',
    // Direct entry + shared lobby step.
    this.directEntry = 'PLAY',
    this.soloStart = 'START SOLO',
    this.addSeat = 'Add seat',
    this.seatsHeader = 'BANNERS',
    this.joinSectionHeader = 'JOIN A GAME',
    this.gameNumberLabel = 'Game number',
    this.gameNumberHint = 'e.g. K7QX2',
    this.joinGame = 'JOIN GAME',
    this.gameNumberMissing = 'Enter the game number the host shared.',
    this.gameRoomMissing =
        'No game answers at that number — check it with the host.',
    this.gameWrongPassword = 'Wrong game password.',
    this.gameJoinFailed = 'Could not reach the game server. Try again.',
    this.joinPasswordLabel = 'Game password (if the host set one)',
    this.hotSeatNote =
        'Same-device seats — pass the device around between banners.',
    this.removeSeatTooltip = 'Remove this seat',
    this.youMarker = '(you)',
    this.inviteHeader = 'Invite',
    this.inviteLinkLabel = 'Invite link',
    this.inviteLinkHint =
        'Send it to your players — opening it opens this lobby with the number filled in.',
    this.inviteCopy = 'Copy link',
    this.inviteCopied = 'Link copied — send it to your players.',
    this.inviteSendEmail = 'Send by email',
    this.inviteQrHint =
        'Phone players can scan this to join — no copying, no typing.',
    this.inviteShare = 'Share the QR',
    this.inviteQrSharedPattern = 'QR shared — players scan it to join {code}.',
    this.invitePaste = 'Paste a link you were sent',
    this.inviteScan = 'Scan a friend’s QR',
    this.inviteScanCameraUnavailable =
        'Camera unavailable — enter the number instead.',
    this.invitePastedJoin = 'Invite found — join as {name}?',
    this.inviteNothingToPaste = 'Nothing to paste — copy an invite link first.',
    this.inviteJoinedWith = 'Joining table {code} as {name}.',
    this.startingTable = 'Starting table {code}…',
    // Lobby entry: the proposed persona and the two front doors.
    this.lobbyNameLabel = 'Your name',
    this.lobbyNameHint = 'how other players will see you',
    this.lobbyBannerHint = 'Your banner color at the table',
    this.lobbySingle = 'SINGLE-PLAYER',
    this.lobbyMulti = 'MULTI-PLAYER',
    // Open seats: unclaimed roster slots another player takes by tap.
    this.openSeatPattern = 'SEAT {n} — open',
    this.claimSeatTooltip = 'Take this seat',
    this.claimSeatTitle = 'Take a seat',
    this.claimSeatHint = 'The name the table will see for this seat.',
    this.claimSeat = 'Take the seat',
    this.claimedSeatToast = 'Seat taken — welcome, {name}!',
    this.editSeatTooltip = 'Edit this seat',
    this.editSeatTitle = 'Edit seat',
    this.reopenSeat = 'Re-open seat',
  });

  /// The Italian catalog. Word order and idiom follow Italian, not the
  /// English source — the {token} patterns below carry their own phrasing.
  const ShellStrings.italian(
      {String? code,
      String? nativeName,
      String? switchThemeTooltip,
      String? highContrastTooltip,
      String? systemThemeLabelValue,
      String? settingsTooltip,
      String? newGame,
      String? continueDefault,
      String? noSavedGames,
      String? settingsTitle,
      String? accountHeader,
      String? guest,
      String? checkYourInbox,
      String? verificationCodeLabel,
      String? verificationCodeHint,
      String? confirm,
      String? resendEmail,
      String? useDifferentAddress,
      String? accountSuspended,
      String? accountSuspendedUntilPattern,
      String? signInPitch,
      String? emailLabel,
      String? emailHint,
      String? passwordLabel,
      String? passwordHint,
      String? signInWithEmail,
      String? signInWithMediaSart,
      String? serverOnboardingHint,
      String? connectGameServer,
      String? createOrSignInCloud,
      String? cloudAccountReady,
      String? deviceLocalAccount,
      String? signOut,
      String? playerNameHeader,
      String? playerNameLabel,
      String? saveName,
      String? language,
      String? moreLanguagesComing,
      String? settingsFooter,
      String? highContrastHint,
      String? prefTheme,
      String? prefLanguage,
      String? prefPlayerName,
      String? prefFromAccount,
      String? prefFromDevice,
      String? prefFromDefault,
      String? invalidEmail,
      String? shortPassword,
      String? enterCode,
      String? confirmationCodeFailedPattern,
      String? confirmationResent,
      String? forgotPassword,
      String? resetTitle,
      String? resetSentPattern,
      String? resetCodeLabel,
      String? resetCodeHint,
      String? resendReset,
      String? cancelReset,
      String? resetEmailSent,
      String? changePassword,
      String? changePasswordHint,
      String? recoveryLinkCompleted,
      String? changePasswordSectionHint,
      String? currentPasswordLabel,
      String? enterCurrentPassword,
      String? newPasswordLabel,
      String? newPasswordHint,
      String? newPasswordConfirmLabel,
      String? passwordMismatch,
      String? passwordChanged,
      String? passwordChangeFailed,
      String? cancel,
      String? notNow,
      String? preferencesSynced,
      String? back,
      String? continueLabel,
      String? chosenValues,
      String? showAllValues,
      String? welcomePattern,
      String? welcomeBackPattern,
      String? signedInAsPattern,
      String? signedInWithProviderPattern,
      String? githubGrantNote,
      String? confirmationSentPattern,
      String? stepHeaderPattern,
      String? editStepPattern,
      String? hostedHere,
      String? claimHost,
      String? roomOptions,
      String? hostOfThisRoom,
      String? youSuffix,
      String? readyLabel,
      String? notReadyLabel,
      String? passwordProtected,
      String? notStartedYet,
      String? cancelHandover,
      String? handOverHost,
      String? promoteSeatHint,
      String? deleteRoom,
      String? endsWorldHint,
      String? leaveRoom,
      String? seatLeavesHint,
      String? chooseHostBody,
      String? keepIt,
      String? deleteForEveryone,
      String? stay,
      String? leave,
      String? pendingHandovers,
      String? dialogServerTitle,
      String? serverUrlLabel,
      String? serverUrlHint,
      String? anonKeyLabel,
      String? anonKeyHint,
      String? anonKeyHelper,
      String? connect,
      String? worldTitlePattern,
      String? clockStatusPattern,
      String? hostHandoverPendingPattern,
      String? acceptPromotionPattern,
      String? withdrawPromotionPattern,
      String? handoverPickerTitlePattern,
      String? deleteRoomTitlePattern,
      String? deleteRoomBodyPattern,
      String? leaveRoomTitlePattern,
      String? leaveRoomBodyAllPattern,
      String? leaveRoomBodySeatPattern,
      String? directEntry,
      String? soloStart,
      String? addSeat,
      String? seatsHeader,
      String? joinSectionHeader,
      String? gameNumberLabel,
      String? gameNumberHint,
      String? joinGame,
      String? gameNumberMissing,
      String? gameRoomMissing,
      String? gameWrongPassword,
      String? gameJoinFailed,
      String? joinPasswordLabel,
      String? hotSeatNote,
      String? removeSeatTooltip,
      String? youMarker,
      String? inviteHeader,
      String? inviteLinkLabel,
      String? inviteLinkHint,
      String? inviteCopy,
      String? inviteCopied,
      String? inviteSendEmail,
      String? inviteQrHint,
      String? inviteShare,
      String? inviteQrSharedPattern,
      String? invitePaste,
      String? inviteScan,
      String? inviteScanCameraUnavailable,
      String? invitePastedJoin,
      String? inviteNothingToPaste,
      String? inviteJoinedWith,
      String? startingTable,
      String? lobbyNameLabel,
      String? lobbyNameHint,
      String? lobbyBannerHint,
      String? lobbySingle,
      String? lobbyMulti,
      String? openSeatPattern,
      String? claimSeatTooltip,
      String? claimSeatTitle,
      String? claimSeatHint,
      String? claimSeat,
      String? claimedSeatToast,
      String? editSeatTooltip,
      String? editSeatTitle,
      String? reopenSeat})
      : switchThemeTooltip = switchThemeTooltip ?? 'Cambia tema giorno/notte',
        highContrastTooltip =
            highContrastTooltip ?? 'Modalità ad alto contrasto',
        settingsTooltip = settingsTooltip ?? 'Impostazioni',
        themeSystemLabel = systemThemeLabelValue ?? 'Sistema',
        newGame = newGame ?? 'NUOVA PARTITA',
        continueDefault = continueDefault ?? 'CONTINUA',
        noSavedGames = noSavedGames ?? 'NESSUNA PARTITA SALVATA',
        settingsTitle = settingsTitle ?? 'IMPOSTAZIONI',
        accountHeader = accountHeader ?? 'ACCOUNT',
        guest = guest ?? 'Ospite',
        checkYourInbox = checkYourInbox ?? 'CONTROLLA LA TUA EMAIL',
        verificationCodeLabel = verificationCodeLabel ?? 'Codice di verifica',
        verificationCodeHint = verificationCodeHint ?? 'le 6 cifre della mail',
        confirm = confirm ?? 'Conferma',
        resendEmail = resendEmail ?? 'Reinvia email',
        useDifferentAddress = useDifferentAddress ?? 'Usa un altro indirizzo',
        accountSuspended = accountSuspended ?? 'ACCOUNT SOSPESO',
        accountSuspendedUntilPattern = accountSuspendedUntilPattern ??
            'Questo account è sospeso (fino a {until}). L\'accesso è disabilitato fino alla revoca della sospensione.',
        signInPitch =
            'Accedi per conservare nome, salvataggi e partite condivise sul cloud. Prima la email; gli altri provider potranno unirsi più avanti.',
        emailLabel = emailLabel ?? 'Email',
        emailHint = emailHint ?? 'tu@esempio.com',
        passwordLabel = passwordLabel ?? 'Password (account cloud)',
        passwordHint = passwordHint ?? '6+ caratteri — registra al primo uso',
        signInWithEmail = signInWithEmail ?? 'Accedi con email',
        signInWithMediaSart = signInWithMediaSart ?? 'Accedi con MediaSart',
        serverOnboardingHint =
            'Gli account cloud si registrano sul tuo game server — connettilo una volta qui sotto (la stessa connessione che usa il multiplayer online).',
        connectGameServer = connectGameServer ?? 'Connetti game server',
        createOrSignInCloud =
            createOrSignInCloud ?? 'Crea / accedi all\'account cloud',
        cloudAccountReady =
            'Account cloud — verificato dal tuo game server, pronto per i salvataggi sul cloud.',
        deviceLocalAccount =
            'Ricordato solo su questo dispositivo. Aggiungi una password qui sopra per un account cloud.',
        signOut = signOut ?? 'Esci',
        playerNameHeader = playerNameHeader ?? 'NOME UTENTE',
        playerNameLabel = playerNameLabel ?? 'Come il reame ti chiama',
        saveName = saveName ?? 'Salva nome',
        language = language ?? 'Lingua',
        moreLanguagesComing = moreLanguagesComing ?? 'altre lingue in arrivo',
        settingsFooter =
            'Le impostazioni sono salvate su questo dispositivo. L\'accesso le prepara alla sincronizzazione cloud.',
        highContrastHint = highContrastHint ??
            'Contorni più spessi e inchiostro a piena intensità: testo e struttura non dipendono più solo dal colore.',
        prefTheme = prefTheme ?? 'Tema',
        prefLanguage = prefLanguage ?? 'Lingua',
        prefPlayerName = prefPlayerName ?? 'Nome utente',
        prefFromAccount = prefFromAccount ?? 'dal tuo account',
        prefFromDevice = prefFromDevice ?? 'da questo dispositivo',
        prefFromDefault = prefFromDefault ?? 'predefinito dell\'app',
        invalidEmail = invalidEmail ?? 'Inserisci un indirizzo email valido',
        shortPassword =
            shortPassword ?? 'Scegli una password di almeno 6 caratteri.',
        enterCode = enterCode ?? 'Inserisci il codice dalla mail.',
        confirmationCodeFailedPattern = confirmationCodeFailedPattern ??
            'Codice errato per {email}. Il server ha ricevuto: {code}',
        confirmationResent =
            confirmationResent ?? 'Email di conferma inviata di nuovo.',
        forgotPassword = forgotPassword ?? 'Password dimenticata?',
        resetTitle = resetTitle ?? 'REIMPOSTA PASSWORD',
        resetSentPattern =
            'Se esiste un account per {email}, la email di reset è in arrivo. Inserisci il codice che contiene — o apri il suo link — per rientrare.',
        resetCodeLabel = resetCodeLabel ?? 'Codice di reset',
        resetCodeHint = resetCodeHint ?? 'il codice dalla email di reset',
        resendReset = resendReset ?? 'Reinvia la email di reset',
        cancelReset = cancelReset ?? 'Annulla',
        resetEmailSent = resetEmailSent ?? 'Email di reset inviata.',
        changePassword = changePassword ?? 'Cambia password',
        changePasswordHint =
            'Sei dentro con una password temporanea. Scegline una nuova per completare il recupero dell\'account.',
        recoveryLinkCompleted =
            'Accesso riuscito. Scegli una nuova password per completare il recupero dell\'account.',
        changePasswordSectionHint =
            'Scegli una nuova password per il tuo account.',
        currentPasswordLabel = currentPasswordLabel ?? 'Password attuale',
        enterCurrentPassword =
            enterCurrentPassword ?? 'Inserisci prima la password attuale.',
        newPasswordLabel = newPasswordLabel ?? 'Nuova password',
        newPasswordHint = newPasswordHint ?? '6+ caratteri',
        newPasswordConfirmLabel =
            newPasswordConfirmLabel ?? 'Ripeti la nuova password',
        passwordMismatch =
            passwordMismatch ?? 'Le due password non coincidono.',
        passwordChanged = passwordChanged ?? 'Password cambiata.',
        passwordChangeFailed =
            passwordChangeFailed ?? 'Impossibile cambiare la password',
        cancel = cancel ?? 'Annulla',
        notNow = notNow ?? 'Non ora',
        preferencesSynced =
            preferencesSynced ?? 'Preferenze caricate dal tuo account',
        back = back ?? 'Indietro',
        continueLabel = continueLabel ?? 'Continua',
        chosenValues = chosenValues ?? 'VALORI SCELTI',
        showAllValues = showAllValues ?? 'Mostra ogni valore scelto',
        welcomePattern = welcomePattern ?? 'Benvenuto, {name}, in {app}',
        welcomeBackPattern =
            welcomeBackPattern ?? 'Bentornato, {name} — {app} ti aspetta',
        signedInAsPattern =
            signedInAsPattern ?? 'Accesso effettuato come {email}',
        signedInWithProviderPattern = signedInWithProviderPattern ??
            'Accesso effettuato con {provider} · {email}',
        githubGrantNote = githubGrantNote ??
            'L\'accesso GitHub va revocato anche su github.com (Impostazioni → Applicazioni): il disconnessione qui non può arrivarci.',
        confirmationSentPattern =
            'Ti abbiamo inviato una conferma a {email}. Inserisci il codice dalla mail — o apri il suo link — per completare la registrazione.',
        stepHeaderPattern =
            stepHeaderPattern ?? 'Passo {step} di {total} — {title}',
        editStepPattern = editStepPattern ?? 'Modifica {step}',
        hostedHere = hostedHere ?? ' — host qui',
        claimHost = claimHost ?? 'Diventa host',
        roomOptions = roomOptions ?? 'Opzioni stanza',
        hostOfThisRoom = hostOfThisRoom ?? 'Host di questa stanza',
        youSuffix = youSuffix ?? '(tu)',
        readyLabel = readyLabel ?? 'è pronto',
        notReadyLabel = notReadyLabel ?? 'non si è ancora preparato',
        passwordProtected = passwordProtected ?? 'protetta da password',
        notStartedYet = notStartedYet ?? 'non ancora iniziata',
        cancelHandover = cancelHandover ?? 'Annulla passaggio di consegne',
        handOverHost = handOverHost ?? 'Passa l\'host',
        promoteSeatHint =
            promoteSeatHint ?? 'Promuovi un posto; il mondo continua',
        deleteRoom = deleteRoom ?? 'Elimina stanza',
        endsWorldHint = endsWorldHint ?? 'Termina il mondo per ogni posto',
        leaveRoom = leaveRoom ?? 'Lascia la stanza',
        seatLeavesHint =
            seatLeavesHint ?? 'Il tuo posto esce; il mondo continua',
        chooseHostBody =
            'Scegli il posto che diventa l\'host. Il mondo continua a girare; il prescelto rivendica i poteri di host dal suo dispositivo.',
        keepIt = keepIt ?? 'Conservala',
        deleteForEveryone = deleteForEveryone ?? 'Elimina per tutti',
        stay = stay ?? 'Resta',
        leave = leave ?? 'Esci',
        pendingHandovers = pendingHandovers ?? 'PASSAGGI DI CONSEGNE IN ATTESA',
        dialogServerTitle = dialogServerTitle ?? 'Game server',
        serverUrlLabel = serverUrlLabel ?? 'URL del server',
        serverUrlHint = serverUrlHint ?? 'es. https://games.example.org',
        anonKeyLabel = anonKeyLabel ?? 'Chiave anon Supabase',
        anonKeyHint = anonKeyHint ?? 'vuota per un PostgREST puro',
        anonKeyHelper = anonKeyHelper ??
            'VM: grep ANON_KEY env · Studio → Impostazioni → API',
        connect = connect ?? 'Connetti',
        worldTitlePattern = worldTitlePattern ?? 'Mondo {code}',
        clockStatusPattern = clockStatusPattern ?? 'orologio {n}',
        hostHandoverPendingPattern = hostHandoverPendingPattern ??
            'passaggio di consegne a {name} in attesa',
        acceptPromotionPattern =
            'Accetta la promozione di {name} su questo dispositivo',
        withdrawPromotionPattern = withdrawPromotionPattern ??
            'Ritira la promozione in attesa di {name}',
        handoverPickerTitlePattern =
            handoverPickerTitlePattern ?? 'Passa il mondo {code}',
        deleteRoomTitlePattern =
            deleteRoomTitlePattern ?? 'Eliminare il mondo {code}?',
        deleteRoomBodyPattern =
            'La stanza viene rimossa per ogni posto — {seats}. I loro dispositivi non conservano altro che i salvataggi locali. Non si può annullare.',
        leaveRoomTitlePattern =
            leaveRoomTitlePattern ?? 'Lasciare il mondo {code}?',
        leaveRoomBodyAllPattern =
            'Il tuo posto esce e il mondo continua per {seats} — il tuo salvataggio locale resta su questo dispositivo.',
        leaveRoomBodySeatPattern =
            'Il tuo posto ({name}) è rimosso dall\'elenco. Il mondo continua per {others}.',
        directEntry = directEntry ?? 'GIOCA',
        soloStart = soloStart ?? 'INIZIA DA SOLO',
        addSeat = addSeat ?? 'Aggiungi posto',
        seatsHeader = seatsHeader ?? 'BANNIERI',
        joinSectionHeader = joinSectionHeader ?? 'ENTRA IN UNA PARTITA',
        gameNumberLabel = gameNumberLabel ?? 'Numero della partita',
        gameNumberHint = gameNumberHint ?? 'es. K7QX2',
        joinGame = joinGame ?? 'ENTRA NELLA PARTITA',
        gameNumberMissing =
            'Inserisci il numero della partita che ti ha condiviso l\'host.',
        gameRoomMissing =
            'Nessuna partita risponde a quel numero — verificalo con l\'host.',
        gameWrongPassword =
            gameWrongPassword ?? 'Password della partita errata.',
        gameJoinFailed = gameJoinFailed ??
            'Impossibile raggiungere il game server. Riprova.',
        joinPasswordLabel =
            'Password della partita (se l\'host ne ha messa una)',
        hotSeatNote =
            'Posti sullo stesso dispositivo — passa il device tra i bannieri.',
        removeSeatTooltip = removeSeatTooltip ?? 'Rimuovi questo posto',
        youMarker = youMarker ?? '(tu)',
        inviteHeader = inviteHeader ?? 'Invita',
        inviteLinkLabel = inviteLinkLabel ?? 'Link di invito',
        inviteLinkHint =
            'Invialo ai tuoi giocatori: aprirlo apre questa lobby con il numero già inserito.',
        inviteCopy = inviteCopy ?? 'Copia link',
        inviteCopied =
            inviteCopied ?? 'Link copiato — invialo ai tuoi giocatori.',
        inviteSendEmail = inviteSendEmail ?? 'Invia per email',
        inviteQrHint =
            'Chi gioca da telefono può scansionarlo per entrare: niente copia, niente digitazione.',
        inviteShare = inviteShare ?? 'Condividi il QR',
        inviteQrSharedPattern = inviteQrSharedPattern ??
            'QR condiviso — i giocatori lo scansionano per entrare ({code}).',
        invitePaste = invitePaste ?? 'Incolla un link che ti è stato inviato',
        inviteScan = inviteScan ?? 'Scansiona il QR di un amico',
        inviteScanCameraUnavailable = inviteScanCameraUnavailable ??
            'Fotocamera non disponibile: inserisci il numero.',
        invitePastedJoin =
            invitePastedJoin ?? 'Invito trovato — entrare come {name}?',
        inviteNothingToPaste =
            'Niente da incollare: copia prima un link di invito.',
        inviteJoinedWith =
            inviteJoinedWith ?? 'Ingresso al tavolo {code} come {name}.',
        startingTable = startingTable ?? 'Avvio del tavolo {code}…',
        lobbyNameLabel = lobbyNameLabel ?? 'Il tuo nome',
        lobbyNameHint = lobbyNameHint ?? 'come ti vedranno gli altri giocatori',
        lobbyBannerHint =
            lobbyBannerHint ?? 'Il colore del tuo stendardo al tavolo',
        lobbySingle = lobbySingle ?? 'GIOCO SINGOLO',
        lobbyMulti = lobbyMulti ?? 'MULTIGIOCATORE',
        openSeatPattern = openSeatPattern ?? 'POSTO {n} — libero',
        claimSeatTooltip = claimSeatTooltip ?? 'Prendi questo posto',
        claimSeatTitle = claimSeatTitle ?? 'Prendi un posto',
        claimSeatHint =
            claimSeatHint ?? 'Il nome che vedrà il tavolo per questo posto.',
        claimSeat = claimSeat ?? 'Prendi il posto',
        claimedSeatToast =
            claimedSeatToast ?? 'Posto preso — benvenuto, {name}!',
        editSeatTooltip = editSeatTooltip ?? 'Modifica questo posto',
        editSeatTitle = editSeatTitle ?? 'Modifica posto',
        reopenSeat = reopenSeat ?? 'Rendi libero il posto';

  /// The German catalog.
  const ShellStrings.german()
      : this(
          switchThemeTooltip: "Tag-/Nachtmodus wechseln",
          highContrastTooltip: "Hoher Kontrast",
          settingsTooltip: "Einstellungen",
          themeSystemLabel: "System",
          newGame: "NEUES SPIEL",
          continueDefault: "FORTSETZEN",
          noSavedGames: "KEINE GESPEICHERTEN SPIELE",
          settingsTitle: "EINSTELLUNGEN",
          accountHeader: "KONTO",
          guest: "Gast",
          checkYourInbox: "PRÜFE DEIN POSTFACH",
          verificationCodeLabel: "Bestätigungscode",
          verificationCodeHint: "die 6 Ziffern aus der E-Mail",
          confirm: "Bestätigen",
          resendEmail: "E-Mail erneut senden",
          useDifferentAddress: "Andere Adresse verwenden",
          accountSuspended: "KONTO GESPERRT",
          accountSuspendedUntilPattern:
              "Dieses Konto ist gesperrt (bis {until}). Die Anmeldung ist deaktiviert, bis die Sperre aufgehoben wird.",
          signInPitch:
              "Melde dich an, um Namen, Spielstände und gemeinsame Spiele in der Cloud zu behalten. Zuerst per E-Mail; weitere Anbieter folgen später.",
          emailLabel: "E-Mail",
          emailHint: "du@beispiel.de",
          passwordLabel: "Passwort (Cloud-Konto)",
          passwordHint: "mind. 6 Zeichen — registriert beim ersten Mal",
          signInWithEmail: "Mit E-Mail anmelden",
          signInWithMediaSart: "Mit MediaSart anmelden",
          serverOnboardingHint:
              "Cloud-Konten werden auf deinem Spielserver registriert — verbinde ihn einmal unten (dieselbe Verbindung wie beim Online-Mehrspieler).",
          connectGameServer: "Spielserver verbinden",
          createOrSignInCloud: "Cloud-Konto erstellen / anmelden",
          cloudAccountReady:
              "Cloud-Konto — von deinem Spielserver bestätigt, bereit für Cloud-Spielstände.",
          deviceLocalAccount:
              "Nur auf diesem Gerät gespeichert. Füge oben ein Passwort hinzu für ein Cloud-Konto.",
          signOut: "Abmelden",
          playerNameHeader: "BENUTZERNAME",
          playerNameLabel: "Wie man dich nennt",
          saveName: "Namen speichern",
          language: "Sprache",
          moreLanguagesComing: "weitere Sprachen folgen",
          settingsFooter:
              "Die Einstellungen werden auf diesem Gerät gespeichert. Mit der Anmeldung werden sie für die Cloud-Synchronisierung vorbereitet.",
          highContrastHint:
              "Dickere Umrisse und volle Farbstärke: Text und Struktur hängen nicht mehr nur von der Farbe ab.",
          prefTheme: "Design",
          prefLanguage: "Sprache",
          prefPlayerName: "Benutzername",
          prefFromAccount: "aus deinem Konto",
          prefFromDevice: "von diesem Gerät",
          prefFromDefault: "App-Standard",
          invalidEmail: "Gib eine gültige E-Mail-Adresse ein",
          shortPassword: "Wähle ein Passwort mit mindestens 6 Zeichen.",
          enterCode: "Gib den Code aus der E-Mail ein.",
          confirmationCodeFailedPattern:
              "Falscher Code für {email}. Der Server hat erhalten: {code}",
          confirmationResent: "Bestätigungs-E-Mail erneut gesendet.",
          forgotPassword: "Passwort vergessen?",
          resetTitle: "PASSWORT ZURÜCKSETZEN",
          resetSentPattern:
              "Falls ein Konto für {email} existiert, ist eine E-Mail zum Zurücksetzen unterwegs. Gib den Code daraus ein — oder öffne den Link —, um dich wieder anzumelden.",
          resetCodeLabel: "Code zum Zurücksetzen",
          resetCodeHint: "der Code aus der E-Mail zum Zurücksetzen",
          resendReset: "E-Mail zum Zurücksetzen erneut senden",
          cancelReset: "Abbrechen",
          resetEmailSent: "E-Mail zum Zurücksetzen gesendet.",
          changePassword: "Passwort ändern",
          changePasswordHint:
              "Du bist mit einem temporären Passwort angemeldet. Wähle ein neues, um die Wiederherstellung deines Kontos abzuschließen.",
          recoveryLinkCompleted:
              "Wieder angemeldet. Wähle ein neues Passwort, um die Wiederherstellung deines Kontos abzuschließen.",
          changePasswordSectionHint: "Wähle ein neues Passwort für dein Konto.",
          currentPasswordLabel: "Aktuelles Passwort",
          enterCurrentPassword: "Gib zuerst dein aktuelles Passwort ein.",
          newPasswordLabel: "Neues Passwort",
          newPasswordHint: "mind. 6 Zeichen",
          newPasswordConfirmLabel: "Neues Passwort wiederholen",
          passwordMismatch: "Die beiden Passwörter stimmen nicht überein.",
          passwordChanged: "Passwort geändert.",
          passwordChangeFailed: "Das Passwort konnte nicht geändert werden",
          cancel: "Abbrechen",
          notNow: "Nicht jetzt",
          preferencesSynced: "Einstellungen aus deinem Konto geladen",
          back: "Zurück",
          continueLabel: "Weiter",
          chosenValues: "GEWÄHLTE WERTE",
          showAllValues: "Alle gewählten Werte zeigen",
          welcomePattern: "Willkommen bei {app}, {name}",
          welcomeBackPattern: "Willkommen zurück, {name} — {app} wartet",
          signedInAsPattern: "Angemeldet als {email}",
          signedInWithProviderPattern: "Angemeldet mit {provider} · {email}",
          githubGrantNote:
              "Der GitHub-Zugriff muss auch auf github.com widerrufen werden (Settings → Applications) — die Abmeldung hier erreicht ihn nicht.",
          confirmationSentPattern:
              "Wir haben eine Bestätigung an {email} gesendet. Gib den Code aus der E-Mail ein — oder öffne den Link —, um die Registrierung abzuschließen.",
          stepHeaderPattern: "Schritt {step} von {total} — {title}",
          editStepPattern: "{step} bearbeiten",
          hostedHere: " — hier gehostet",
          claimHost: "Host übernehmen",
          roomOptions: "Raumoptionen",
          hostOfThisRoom: "Host dieses Raums",
          youSuffix: "(du)",
          readyLabel: "ist bereit",
          notReadyLabel: "ist noch nicht bereit",
          passwordProtected: "passwortgeschützt",
          notStartedYet: "noch nicht gestartet",
          cancelHandover: "Übergabe abbrechen",
          handOverHost: "Host übergeben",
          promoteSeatHint: "Einen Platz befördern; die Welt läuft weiter",
          deleteRoom: "Raum löschen",
          endsWorldHint: "Beendet die Welt für alle Plätze",
          leaveRoom: "Raum verlassen",
          seatLeavesHint: "Dein Platz geht; die Welt läuft weiter",
          chooseHostBody:
              "Wähle den Platz, der Host wird. Die Welt läuft weiter; der Gewählte übernimmt die Host-Rechte auf seinem Gerät.",
          keepIt: "Behalten",
          deleteForEveryone: "Für alle löschen",
          stay: "Bleiben",
          leave: "Verlassen",
          pendingHandovers: "AUSSTEHENDE HOST-ÜBERGABEN",
          dialogServerTitle: "Spielserver",
          serverUrlLabel: "Server-URL",
          serverUrlHint: "z. B. https://games.example.org",
          anonKeyLabel: "Supabase-Anon-Key",
          anonKeyHint: "leer für ein reines PostgREST",
          anonKeyHelper: "VM: grep ANON_KEY env · Studio → Settings → API",
          connect: "Verbinden",
          worldTitlePattern: "Welt {code}",
          clockStatusPattern: "Uhr {n}",
          hostHandoverPendingPattern: "Host-Übergabe an {name} ausstehend",
          acceptPromotionPattern:
              "Die Beförderung von {name} auf diesem Gerät annehmen",
          withdrawPromotionPattern:
              "Die ausstehende Beförderung von {name} zurückziehen",
          handoverPickerTitlePattern: "Welt {code} übergeben",
          deleteRoomTitlePattern: "Welt {code} löschen?",
          deleteRoomBodyPattern:
              "Der Raum wird für alle Plätze entfernt — {seats}. Ihre Geräte behalten nur ihre lokalen Spielstände. Das kann nicht rückgängig gemacht werden.",
          leaveRoomTitlePattern: "Welt {code} verlassen?",
          leaveRoomBodyAllPattern:
              "Dein Platz geht und die Welt läuft für {seats} weiter — dein lokaler Spielstand bleibt auf diesem Gerät.",
          leaveRoomBodySeatPattern:
              "Dein Platz ({name}) wird aus der Liste entfernt. Die Welt läuft für {others} weiter.",
          directEntry: "SPIELEN",
          soloStart: "ALLEIN STARTEN",
          addSeat: "Platz hinzufügen",
          seatsHeader: "BANNER",
          joinSectionHeader: "EINEM SPIEL BEITRETEN",
          gameNumberLabel: "Spielnummer",
          gameNumberHint: "z. B. K7QX2",
          joinGame: "SPIEL BEITRETEN",
          gameNumberMissing:
              "Gib die Spielnummer ein, die der Host geteilt hat.",
          gameRoomMissing:
              "Unter dieser Nummer antwortet kein Spiel — prüfe sie mit dem Host.",
          gameWrongPassword: "Falsches Spielpasswort.",
          gameJoinFailed:
              "Der Spielserver ist nicht erreichbar. Versuche es erneut.",
          joinPasswordLabel: "Spielpasswort (falls der Host eines gesetzt hat)",
          hotSeatNote:
              "Plätze auf demselben Gerät — gebt das Gerät zwischen den Bannern weiter.",
          removeSeatTooltip: "Diesen Platz entfernen",
          youMarker: "(du)",
          inviteHeader: "Einladen",
          inviteLinkLabel: "Einladungslink",
          inviteLinkHint:
              "Schick ihn deinen Mitspielern — er öffnet diese Lobby mit bereits eingetragener Nummer.",
          inviteCopy: "Link kopieren",
          inviteCopied: "Link kopiert — schick ihn deinen Mitspielern.",
          inviteSendEmail: "Per E-Mail senden",
          inviteQrHint:
              "Wer am Handy spielt, kann diesen Code scannen — ohne Kopieren und Tippen.",
          inviteShare: "QR-Code teilen",
          inviteQrSharedPattern:
              "QR-Code geteilt — Mitspieler scannen ihn, um {code} beizutreten.",
          invitePaste: "Einen erhaltenen Link einfügen",
          inviteScan: "QR-Code eines Freundes scannen",
          inviteScanCameraUnavailable:
              "Kamera nicht verfügbar — gib stattdessen die Nummer ein.",
          invitePastedJoin: "Einladung gefunden — als {name} beitreten?",
          inviteNothingToPaste:
              "Nichts zum Einfügen — kopiere zuerst einen Einladungslink.",
          inviteJoinedWith: "Tisch {code} als {name} beitreten.",
          startingTable: "Tisch {code} wird gestartet…",
          lobbyNameLabel: "Dein Name",
          lobbyNameHint: "wie andere Spieler dich sehen",
          lobbyBannerHint: "Deine Bannerfarbe am Tisch",
          lobbySingle: "EINZELSPIELER",
          lobbyMulti: "MEHRSPIELER",
          openSeatPattern: "PLATZ {n} — frei",
          claimSeatTooltip: "Diesen Platz nehmen",
          claimSeatTitle: "Platz nehmen",
          claimSeatHint: "Der Name, den der Tisch für diesen Platz sieht.",
          claimSeat: "Platz nehmen",
          claimedSeatToast: "Platz genommen — willkommen, {name}!",
          editSeatTooltip: "Diesen Platz bearbeiten",
          editSeatTitle: "Platz bearbeiten",
          reopenSeat: "Platz wieder freigeben",
        );

  /// The French catalog.
  const ShellStrings.french()
      : this(
          switchThemeTooltip: "Basculer le thème jour/nuit",
          highContrastTooltip: "Contraste élevé",
          settingsTooltip: "Paramètres",
          themeSystemLabel: "Système",
          newGame: "NOUVELLE PARTIE",
          continueDefault: "CONTINUER",
          noSavedGames: "AUCUNE PARTIE SAUVEGARDÉE",
          settingsTitle: "PARAMÈTRES",
          accountHeader: "COMPTE",
          guest: "Invité",
          checkYourInbox: "CONSULTE TA BOÎTE MAIL",
          verificationCodeLabel: "Code de vérification",
          verificationCodeHint: "les 6 chiffres de l’e-mail",
          confirm: "Confirmer",
          resendEmail: "Renvoyer l’e-mail",
          useDifferentAddress: "Utiliser une autre adresse",
          accountSuspended: "COMPTE SUSPENDU",
          accountSuspendedUntilPattern:
              "Ce compte est suspendu (jusqu’au {until}). La connexion est désactivée jusqu’à la levée de la suspension.",
          signInPitch:
              "Connecte-toi pour garder ton nom, tes sauvegardes et tes parties partagées dans le cloud. L’e-mail d’abord ; d’autres fournisseurs suivront.",
          emailLabel: "E-mail",
          emailHint: "toi@exemple.fr",
          passwordLabel: "Mot de passe (compte cloud)",
          passwordHint:
              "6 caractères min. — crée le compte à la première utilisation",
          signInWithEmail: "Se connecter par e-mail",
          signInWithMediaSart: "Se connecter avec MediaSart",
          serverOnboardingHint:
              "Les comptes cloud s’inscrivent sur ton serveur de jeu — connecte-le une fois ci-dessous (la même connexion que le multijoueur en ligne).",
          connectGameServer: "Connecter le serveur de jeu",
          createOrSignInCloud: "Créer / se connecter au compte cloud",
          cloudAccountReady:
              "Compte cloud — vérifié par ton serveur de jeu, prêt pour les sauvegardes cloud.",
          deviceLocalAccount:
              "Mémorisé sur cet appareil seulement. Ajoute un mot de passe ci-dessus pour un compte cloud.",
          signOut: "Se déconnecter",
          playerNameHeader: "NOM D’UTILISATEUR",
          playerNameLabel: "Comment on t’appelle",
          saveName: "Enregistrer le nom",
          language: "Langue",
          moreLanguagesComing: "d’autres langues arrivent",
          settingsFooter:
              "Les paramètres sont enregistrés sur cet appareil. La connexion les prépare à la synchronisation cloud.",
          highContrastHint:
              "Contours plus épais et encre à pleine intensité : le texte et la structure ne dépendent plus seulement de la couleur.",
          prefTheme: "Thème",
          prefLanguage: "Langue",
          prefPlayerName: "Nom d’utilisateur",
          prefFromAccount: "de ton compte",
          prefFromDevice: "de cet appareil",
          prefFromDefault: "par défaut de l’app",
          invalidEmail: "Saisis une adresse e-mail valide",
          shortPassword: "Choisis un mot de passe d’au moins 6 caractères.",
          enterCode: "Saisis le code de l’e-mail.",
          confirmationCodeFailedPattern:
              "Code erroné pour {email}. Le serveur a reçu : {code}",
          confirmationResent: "E-mail de confirmation renvoyé.",
          forgotPassword: "Mot de passe oublié ?",
          resetTitle: "RÉINITIALISER LE MOT DE PASSE",
          resetSentPattern:
              "Si un compte existe pour {email}, un e-mail de réinitialisation est en route. Saisis le code qu’il contient — ou ouvre son lien — pour te reconnecter.",
          resetCodeLabel: "Code de réinitialisation",
          resetCodeHint: "le code de l’e-mail de réinitialisation",
          resendReset: "Renvoyer l’e-mail de réinitialisation",
          cancelReset: "Annuler",
          resetEmailSent: "E-mail de réinitialisation envoyé.",
          changePassword: "Changer le mot de passe",
          changePasswordHint:
              "Tu es connecté avec un mot de passe temporaire. Choisis-en un nouveau pour terminer la récupération de ton compte.",
          recoveryLinkCompleted:
              "Reconnecté. Choisis un nouveau mot de passe pour terminer la récupération de ton compte.",
          changePasswordSectionHint:
              "Choisis un nouveau mot de passe pour ton compte.",
          currentPasswordLabel: "Mot de passe actuel",
          enterCurrentPassword: "Saisis d’abord ton mot de passe actuel.",
          newPasswordLabel: "Nouveau mot de passe",
          newPasswordHint: "6 caractères min.",
          newPasswordConfirmLabel: "Répète le nouveau mot de passe",
          passwordMismatch: "Les deux mots de passe ne correspondent pas.",
          passwordChanged: "Mot de passe modifié.",
          passwordChangeFailed: "Impossible de changer le mot de passe",
          cancel: "Annuler",
          notNow: "Pas maintenant",
          preferencesSynced: "Préférences chargées depuis ton compte",
          back: "Retour",
          continueLabel: "Continuer",
          chosenValues: "VALEURS CHOISIES",
          showAllValues: "Afficher toutes les valeurs choisies",
          welcomePattern: "Bienvenue dans {app}, {name}",
          welcomeBackPattern: "Bon retour, {name} — {app} t’attend",
          signedInAsPattern: "Connecté en tant que {email}",
          signedInWithProviderPattern: "Connecté avec {provider} · {email}",
          githubGrantNote:
              "L’accès GitHub doit aussi être révoqué sur github.com (Settings → Applications) — la déconnexion ici ne peut pas l’atteindre.",
          confirmationSentPattern:
              "Nous avons envoyé une confirmation à {email}. Saisis le code de l’e-mail — ou ouvre son lien — pour terminer l’inscription.",
          stepHeaderPattern: "Étape {step} sur {total} — {title}",
          editStepPattern: "Modifier {step}",
          hostedHere: " — hébergé ici",
          claimHost: "Devenir hôte",
          roomOptions: "Options du salon",
          hostOfThisRoom: "Hôte de ce salon",
          youSuffix: "(toi)",
          readyLabel: "est prêt",
          notReadyLabel: "n’est pas encore prêt",
          passwordProtected: "protégé par mot de passe",
          notStartedYet: "pas encore commencée",
          cancelHandover: "Annuler la passation",
          handOverHost: "Passer l’hôte",
          promoteSeatHint: "Promouvoir une place ; le monde continue",
          deleteRoom: "Supprimer le salon",
          endsWorldHint: "Termine le monde pour toutes les places",
          leaveRoom: "Quitter le salon",
          seatLeavesHint: "Ta place part ; le monde continue",
          chooseHostBody:
              "Choisis la place qui devient hôte. Le monde continue de tourner ; elle récupère les pouvoirs d’hôte depuis son appareil.",
          keepIt: "Le garder",
          deleteForEveryone: "Supprimer pour tous",
          stay: "Rester",
          leave: "Quitter",
          pendingHandovers: "PASSATIONS D’HÔTE EN ATTENTE",
          dialogServerTitle: "Serveur de jeu",
          serverUrlLabel: "URL du serveur",
          serverUrlHint: "ex. https://games.example.org",
          anonKeyLabel: "Clé anon Supabase",
          anonKeyHint: "vide pour un PostgREST seul",
          anonKeyHelper: "VM : grep ANON_KEY env · Studio → Settings → API",
          connect: "Connecter",
          worldTitlePattern: "Monde {code}",
          clockStatusPattern: "horloge {n}",
          hostHandoverPendingPattern: "passation d’hôte à {name} en attente",
          acceptPromotionPattern:
              "Accepter la promotion de {name} sur cet appareil",
          withdrawPromotionPattern: "Retirer la promotion en attente de {name}",
          handoverPickerTitlePattern: "Passer le monde {code}",
          deleteRoomTitlePattern: "Supprimer le monde {code} ?",
          deleteRoomBodyPattern:
              "Le salon est supprimé pour toutes les places — {seats}. Leurs appareils ne gardent que leurs sauvegardes locales. Action irréversible.",
          leaveRoomTitlePattern: "Quitter le monde {code} ?",
          leaveRoomBodyAllPattern:
              "Ta place part et le monde continue pour {seats} — ta sauvegarde locale reste sur cet appareil.",
          leaveRoomBodySeatPattern:
              "Ta place ({name}) est retirée de la liste. Le monde continue pour {others}.",
          directEntry: "JOUER",
          soloStart: "JOUER EN SOLO",
          addSeat: "Ajouter une place",
          seatsHeader: "BANNIÈRES",
          joinSectionHeader: "REJOINDRE UNE PARTIE",
          gameNumberLabel: "Numéro de partie",
          gameNumberHint: "ex. K7QX2",
          joinGame: "REJOINDRE LA PARTIE",
          gameNumberMissing: "Saisis le numéro de partie partagé par l’hôte.",
          gameRoomMissing:
              "Aucune partie ne répond à ce numéro — vérifie-le avec l’hôte.",
          gameWrongPassword: "Mot de passe de partie erroné.",
          gameJoinFailed: "Impossible de joindre le serveur de jeu. Réessaie.",
          joinPasswordLabel:
              "Mot de passe de la partie (si l’hôte en a mis un)",
          hotSeatNote:
              "Places sur le même appareil — passez-vous l’appareil entre bannières.",
          removeSeatTooltip: "Retirer cette place",
          youMarker: "(toi)",
          inviteHeader: "Inviter",
          inviteLinkLabel: "Lien d’invitation",
          inviteLinkHint:
              "Envoie-le à tes joueurs — il ouvre ce salon avec le numéro déjà saisi.",
          inviteCopy: "Copier le lien",
          inviteCopied: "Lien copié — envoie-le à tes joueurs.",
          inviteSendEmail: "Envoyer par e-mail",
          inviteQrHint:
              "Les joueurs sur téléphone peuvent scanner ce code — sans copier ni taper.",
          inviteShare: "Partager le QR",
          inviteQrSharedPattern:
              "QR partagé — les joueurs le scannent pour rejoindre {code}.",
          invitePaste: "Coller un lien reçu",
          inviteScan: "Scanner le QR d’un ami",
          inviteScanCameraUnavailable:
              "Caméra indisponible — saisis plutôt le numéro.",
          invitePastedJoin:
              "Invitation trouvée — rejoindre en tant que {name} ?",
          inviteNothingToPaste:
              "Rien à coller — copie d’abord un lien d’invitation.",
          inviteJoinedWith: "Tu rejoins la table {code} en tant que {name}.",
          startingTable: "Lancement de la table {code}…",
          lobbyNameLabel: "Ton nom",
          lobbyNameHint: "comment les autres joueurs te verront",
          lobbyBannerHint: "La couleur de ta bannière à la table",
          lobbySingle: "SOLO",
          lobbyMulti: "MULTIJOUEUR",
          openSeatPattern: "PLACE {n} — libre",
          claimSeatTooltip: "Prendre cette place",
          claimSeatTitle: "Prendre une place",
          claimSeatHint: "Le nom que la table verra pour cette place.",
          claimSeat: "Prendre la place",
          claimedSeatToast: "Place prise — bienvenue, {name} !",
          editSeatTooltip: "Modifier cette place",
          editSeatTitle: "Modifier la place",
          reopenSeat: "Libérer la place",
        );

  /// The Spanish catalog.
  const ShellStrings.spanish()
      : this(
          switchThemeTooltip: "Cambiar tema día/noche",
          highContrastTooltip: "Alto contraste",
          settingsTooltip: "Ajustes",
          themeSystemLabel: "Sistema",
          newGame: "NUEVA PARTIDA",
          continueDefault: "CONTINUAR",
          noSavedGames: "NO HAY PARTIDAS GUARDADAS",
          settingsTitle: "AJUSTES",
          accountHeader: "CUENTA",
          guest: "Invitado",
          checkYourInbox: "REVISA TU CORREO",
          verificationCodeLabel: "Código de verificación",
          verificationCodeHint: "los 6 dígitos del correo",
          confirm: "Confirmar",
          resendEmail: "Reenviar correo",
          useDifferentAddress: "Usar otra dirección",
          accountSuspended: "CUENTA SUSPENDIDA",
          accountSuspendedUntilPattern:
              "Esta cuenta está suspendida (hasta {until}). El acceso está desactivado hasta que se levante la suspensión.",
          signInPitch:
              "Inicia sesión para conservar tu nombre, tus partidas guardadas y compartidas en la nube. Primero por correo; otros proveedores llegarán después.",
          emailLabel: "Correo",
          emailHint: "tu@ejemplo.es",
          passwordLabel: "Contraseña (cuenta en la nube)",
          passwordHint: "6+ caracteres — se registra en el primer uso",
          signInWithEmail: "Iniciar sesión con correo",
          signInWithMediaSart: "Iniciar sesión con MediaSart",
          serverOnboardingHint:
              "Las cuentas en la nube se registran en tu servidor de juego — conéctalo una vez abajo (la misma conexión que usa el multijugador en línea).",
          connectGameServer: "Conectar servidor de juego",
          createOrSignInCloud: "Crear / acceder a la cuenta en la nube",
          cloudAccountReady:
              "Cuenta en la nube — verificada por tu servidor de juego, lista para guardar en la nube.",
          deviceLocalAccount:
              "Guardado solo en este dispositivo. Añade una contraseña arriba para una cuenta en la nube.",
          signOut: "Cerrar sesión",
          playerNameHeader: "NOMBRE DE USUARIO",
          playerNameLabel: "Cómo te llaman",
          saveName: "Guardar nombre",
          language: "Idioma",
          moreLanguagesComing: "más idiomas en camino",
          settingsFooter:
              "Los ajustes se guardan en este dispositivo. Iniciar sesión los prepara para sincronizarse en la nube.",
          highContrastHint:
              "Contornos más gruesos y tinta a plena intensidad: el texto y la estructura ya no dependen solo del color.",
          prefTheme: "Tema",
          prefLanguage: "Idioma",
          prefPlayerName: "Nombre de usuario",
          prefFromAccount: "de tu cuenta",
          prefFromDevice: "de este dispositivo",
          prefFromDefault: "predeterminado de la app",
          invalidEmail: "Introduce una dirección de correo válida",
          shortPassword: "Elige una contraseña de al menos 6 caracteres.",
          enterCode: "Introduce el código del correo.",
          confirmationCodeFailedPattern:
              "Código incorrecto para {email}. El servidor recibió: {code}",
          confirmationResent: "Correo de confirmación reenviado.",
          forgotPassword: "¿Olvidaste la contraseña?",
          resetTitle: "RESTABLECER CONTRASEÑA",
          resetSentPattern:
              "Si existe una cuenta para {email}, va de camino un correo para restablecerla. Introduce el código que contiene — o abre su enlace — para volver a entrar.",
          resetCodeLabel: "Código de restablecimiento",
          resetCodeHint: "el código del correo de restablecimiento",
          resendReset: "Reenviar correo de restablecimiento",
          cancelReset: "Cancelar",
          resetEmailSent: "Correo de restablecimiento enviado.",
          changePassword: "Cambiar contraseña",
          changePasswordHint:
              "Has entrado con una contraseña temporal. Elige una nueva para terminar de recuperar tu cuenta.",
          recoveryLinkCompleted:
              "Has vuelto a entrar. Elige una nueva contraseña para terminar de recuperar tu cuenta.",
          changePasswordSectionHint:
              "Elige una nueva contraseña para tu cuenta.",
          currentPasswordLabel: "Contraseña actual",
          enterCurrentPassword: "Introduce primero tu contraseña actual.",
          newPasswordLabel: "Nueva contraseña",
          newPasswordHint: "6+ caracteres",
          newPasswordConfirmLabel: "Repite la nueva contraseña",
          passwordMismatch: "Las dos contraseñas no coinciden.",
          passwordChanged: "Contraseña cambiada.",
          passwordChangeFailed: "No se pudo cambiar la contraseña",
          cancel: "Cancelar",
          notNow: "Ahora no",
          preferencesSynced: "Preferencias cargadas desde tu cuenta",
          back: "Atrás",
          continueLabel: "Continuar",
          chosenValues: "VALORES ELEGIDOS",
          showAllValues: "Mostrar todos los valores elegidos",
          welcomePattern: "Bienvenido a {app}, {name}",
          welcomeBackPattern: "Bienvenido de nuevo, {name} — {app} te espera",
          signedInAsPattern: "Sesión iniciada como {email}",
          signedInWithProviderPattern:
              "Sesión iniciada con {provider} · {email}",
          githubGrantNote:
              "El acceso de GitHub también debe revocarse en github.com (Settings → Applications) — cerrar sesión aquí no llega hasta allí.",
          confirmationSentPattern:
              "Hemos enviado una confirmación a {email}. Introduce el código del correo — o abre su enlace — para terminar el registro.",
          stepHeaderPattern: "Paso {step} de {total} — {title}",
          editStepPattern: "Editar {step}",
          hostedHere: " — alojado aquí",
          claimHost: "Ser anfitrión",
          roomOptions: "Opciones de la sala",
          hostOfThisRoom: "Anfitrión de esta sala",
          youSuffix: "(tú)",
          readyLabel: "está listo",
          notReadyLabel: "aún no está listo",
          passwordProtected: "protegida con contraseña",
          notStartedYet: "aún no empezada",
          cancelHandover: "Cancelar el traspaso",
          handOverHost: "Traspasar el anfitrión",
          promoteSeatHint: "Asciende un puesto; el mundo sigue",
          deleteRoom: "Eliminar sala",
          endsWorldHint: "Termina el mundo para todos los puestos",
          leaveRoom: "Salir de la sala",
          seatLeavesHint: "Tu puesto se va; el mundo sigue",
          chooseHostBody:
              "Elige el puesto que será anfitrión. El mundo sigue funcionando; ese puesto reclama los poderes de anfitrión desde su dispositivo.",
          keepIt: "Conservarla",
          deleteForEveryone: "Eliminar para todos",
          stay: "Quedarse",
          leave: "Salir",
          pendingHandovers: "TRASPASOS DE ANFITRIÓN PENDIENTES",
          dialogServerTitle: "Servidor de juego",
          serverUrlLabel: "URL del servidor",
          serverUrlHint: "p. ej. https://games.example.org",
          anonKeyLabel: "Clave anon de Supabase",
          anonKeyHint: "vacía para un PostgREST puro",
          anonKeyHelper: "VM: grep ANON_KEY env · Studio → Settings → API",
          connect: "Conectar",
          worldTitlePattern: "Mundo {code}",
          clockStatusPattern: "reloj {n}",
          hostHandoverPendingPattern:
              "traspaso de anfitrión a {name} pendiente",
          acceptPromotionPattern:
              "Aceptar el ascenso de {name} en este dispositivo",
          withdrawPromotionPattern: "Retirar el ascenso pendiente de {name}",
          handoverPickerTitlePattern: "Traspasar el mundo {code}",
          deleteRoomTitlePattern: "¿Eliminar el mundo {code}?",
          deleteRoomBodyPattern:
              "La sala se elimina para todos los puestos — {seats}. Sus dispositivos solo conservan sus partidas locales. No se puede deshacer.",
          leaveRoomTitlePattern: "¿Salir del mundo {code}?",
          leaveRoomBodyAllPattern:
              "Tu puesto se va y el mundo sigue para {seats} — tu partida local se queda en este dispositivo.",
          leaveRoomBodySeatPattern:
              "Tu puesto ({name}) se quita de la lista. El mundo sigue para {others}.",
          directEntry: "JUGAR",
          soloStart: "EMPEZAR EN SOLITARIO",
          addSeat: "Añadir puesto",
          seatsHeader: "ESTANDARTES",
          joinSectionHeader: "UNIRSE A UNA PARTIDA",
          gameNumberLabel: "Número de partida",
          gameNumberHint: "p. ej. K7QX2",
          joinGame: "UNIRSE A LA PARTIDA",
          gameNumberMissing:
              "Introduce el número de partida que compartió el anfitrión.",
          gameRoomMissing:
              "Ninguna partida responde a ese número — compruébalo con el anfitrión.",
          gameWrongPassword: "Contraseña de partida incorrecta.",
          gameJoinFailed:
              "No se pudo conectar con el servidor de juego. Inténtalo de nuevo.",
          joinPasswordLabel:
              "Contraseña de la partida (si el anfitrión puso una)",
          hotSeatNote:
              "Puestos en el mismo dispositivo — pasaos el dispositivo entre estandartes.",
          removeSeatTooltip: "Quitar este puesto",
          youMarker: "(tú)",
          inviteHeader: "Invitar",
          inviteLinkLabel: "Enlace de invitación",
          inviteLinkHint:
              "Envíalo a tus jugadores — al abrirlo se abre esta sala con el número ya escrito.",
          inviteCopy: "Copiar enlace",
          inviteCopied: "Enlace copiado — envíalo a tus jugadores.",
          inviteSendEmail: "Enviar por correo",
          inviteQrHint:
              "Quien juegue desde el móvil puede escanearlo para unirse — sin copiar ni escribir.",
          inviteShare: "Compartir el QR",
          inviteQrSharedPattern:
              "QR compartido — los jugadores lo escanean para unirse a {code}.",
          invitePaste: "Pegar un enlace que te enviaron",
          inviteScan: "Escanear el QR de un amigo",
          inviteScanCameraUnavailable:
              "Cámara no disponible — introduce el número.",
          invitePastedJoin: "Invitación encontrada — ¿unirte como {name}?",
          inviteNothingToPaste:
              "Nada que pegar — copia primero un enlace de invitación.",
          inviteJoinedWith: "Uniéndote a la mesa {code} como {name}.",
          startingTable: "Iniciando la mesa {code}…",
          lobbyNameLabel: "Tu nombre",
          lobbyNameHint: "cómo te verán los demás jugadores",
          lobbyBannerHint: "El color de tu estandarte en la mesa",
          lobbySingle: "UN JUGADOR",
          lobbyMulti: "MULTIJUGADOR",
          openSeatPattern: "PUESTO {n} — libre",
          claimSeatTooltip: "Ocupar este puesto",
          claimSeatTitle: "Ocupar un puesto",
          claimSeatHint: "El nombre que verá la mesa para este puesto.",
          claimSeat: "Ocupar el puesto",
          claimedSeatToast: "Puesto ocupado — ¡bienvenido, {name}!",
          editSeatTooltip: "Editar este puesto",
          editSeatTitle: "Editar puesto",
          reopenSeat: "Liberar el puesto",
        );

  /// The catalog for [language] (unknown codes fall back to English, the
  /// same rule the persisted-locale loader applies). A host-installed
  /// override (see [installOverrides]) wins over the built-in catalog.
  static ShellStrings forLanguage(ShellLanguage language) {
    final override = _overrides[language];
    if (override != null) return override;
    return switch (language) {
      ShellLanguage.english => const ShellStrings(),
      ShellLanguage.italiano => const ShellStrings.italian(),
      ShellLanguage.deutsch => const ShellStrings.german(),
      ShellLanguage.francais => const ShellStrings.french(),
      ShellLanguage.espanol => const ShellStrings.spanish(),
    };
  }

  /// Host-installed catalog overrides, keyed by language.
  static final Map<ShellLanguage, ShellStrings> _overrides = {};

  /// Replaces what the shell says in [language] with [strings] — most
  /// usefully a *partial* instance. Every field of the constructors has a
  /// default, so one line overrides one string and keeps the rest of the
  /// language's wording:
  ///
  /// ```dart
  /// ShellStrings.installOverrides({
  ///   ShellLanguage.english: const ShellStrings(
  ///       preferencesSynced: 'Your look, language and name just synced.'),
  ///   ShellLanguage.italiano: const ShellStrings.italian(
  ///       preferencesSynced: 'Aspetto, lingua e nome sono arrivati dal cloud.'),
  /// });
  /// ```
  ///
  /// Reads happen per frame through [AppLocaleNotifier.strings], so calls
  /// land as soon as they run — but installing before `runApp` is the
  /// dependable spot. Call [resetOverrides] to go back to the built-in
  /// catalogs (tests do this in their setup).
  static void installOverrides(Map<ShellLanguage, ShellStrings> catalogs) {
    _overrides.addAll(catalogs);
  }

  /// Forgets every host override (see [installOverrides]).
  static void resetOverrides() => _overrides.clear();

  // -- Top bar ------------------------------------------------------------
  final String switchThemeTooltip;
  final String highContrastTooltip;
  final String settingsTooltip;
  final String themeSystemLabel;

  // -- Splash -------------------------------------------------------------
  final String newGame;
  final String continueDefault;
  final String noSavedGames;

  // -- Settings screen ----------------------------------------------------
  final String settingsTitle;
  final String accountHeader;
  final String guest;
  final String checkYourInbox;
  final String verificationCodeLabel;
  final String verificationCodeHint;
  final String confirm;
  final String resendEmail;
  final String useDifferentAddress;

  /// Account-card banner: a centrally suspended account (terminal — the
  /// identity server refuses every auth call for it).
  final String accountSuspended;

  /// {until} is the suspension window when the server sent one ('—' otherwise).
  final String accountSuspendedUntilPattern;
  final String signInPitch;
  final String emailLabel;
  final String emailHint;
  final String passwordLabel;
  final String passwordHint;
  final String signInWithEmail;

  /// The hub sign-in button ([AccountController.signInWithMediaSart]).
  final String signInWithMediaSart;
  final String serverOnboardingHint;
  final String connectGameServer;
  final String createOrSignInCloud;
  final String cloudAccountReady;
  final String deviceLocalAccount;
  final String signOut;
  final String playerNameHeader;
  final String playerNameLabel;
  final String saveName;
  final String language;
  final String moreLanguagesComing;
  final String settingsFooter;

  /// Settings card subtitle under [highContrastTooltip]: what the mode
  /// changes, in words rather than a sample tint.
  final String highContrastHint;
  final String prefTheme;
  final String prefLanguage;
  final String prefPlayerName;
  final String prefFromAccount;
  final String prefFromDevice;
  final String prefFromDefault;
  final String invalidEmail;
  final String shortPassword;
  final String enterCode;
  final String confirmationCodeFailedPattern;
  final String confirmationResent;

  // -- Password reset + change --------------------------------------------
  final String forgotPassword;
  final String resetTitle;
  final String resetSentPattern;
  final String resetCodeLabel;
  final String resetCodeHint;
  final String resendReset;
  final String cancelReset;
  final String resetEmailSent;
  final String changePassword;
  final String changePasswordHint;

  /// Shown when a recovery link (or code) completes: the player is back
  /// in, but must pick a new password to finish.
  final String recoveryLinkCompleted;
  final String changePasswordSectionHint;
  final String currentPasswordLabel;
  final String enterCurrentPassword;
  final String newPasswordLabel;
  final String newPasswordHint;
  final String newPasswordConfirmLabel;
  final String passwordMismatch;
  final String passwordChanged;
  final String passwordChangeFailed;
  final String cancel;
  final String notNow;

  /// Shown when a sign-in pulls cloud preferences in (theme, language,
  /// name): the cross-project sync made itself visible.
  final String preferencesSynced;

  // -- Lobby wizard -------------------------------------------------------
  final String back;
  final String continueLabel;

  /// The heading of the compact sheet behind the rail's count pill: every
  /// step's chosen value in one place, including the chips a narrow rail hid.
  final String chosenValues;

  /// The count pill's own label. It names the action rather than repeating
  /// the hidden values, which the rail's nodes already announce.
  final String showAllValues;

  /// The hover/long-press hint on a wizard summary chip whose owner named
  /// none: 'Edit {step}'. The step title is host text, so only this frame
  /// around it is the shell's to translate.
  final String editStepPattern;

  // -- Interpolated patterns ----------------------------------------------
  // Word order differs per language, so these strings carry {tokens} the
  // methods below substitute. Keeping them as fields (not per-language
  // method overrides) is what keeps every catalog a const instance.

  /// 'Welcome, {name}, to {app}'
  final String welcomePattern;

  /// 'Welcome back, {name} — {app} awaits'
  final String welcomeBackPattern;

  /// 'Signed in as {email}'
  final String signedInAsPattern;

  /// The signed-in line when the session came from an OAuth provider.
  final String signedInWithProviderPattern;

  /// Shown under a GitHub session: the provider grant cannot be revoked
  /// client-side (see `oauth_revoke.dart`) — the player does it themselves
  /// on github.com.
  final String githubGrantNote;

  /// The signup confirmation line with the {email} spelled out.
  final String confirmationSentPattern;

  /// The lobby wizard's step header: 'Step {step} of {total} — {title}'.
  final String stepHeaderPattern;

  // -- Multiplayer core ---------------------------------------------------
  final String hostedHere;
  final String claimHost;
  final String roomOptions;
  final String hostOfThisRoom;
  final String youSuffix;
  final String readyLabel;
  final String notReadyLabel;
  final String passwordProtected;
  final String notStartedYet;
  final String cancelHandover;
  final String handOverHost;
  final String promoteSeatHint;
  final String deleteRoom;
  final String endsWorldHint;
  final String leaveRoom;
  final String seatLeavesHint;
  final String chooseHostBody;
  final String keepIt;
  final String deleteForEveryone;
  final String stay;
  final String leave;
  final String pendingHandovers;
  final String dialogServerTitle;
  final String serverUrlLabel;
  final String serverUrlHint;
  final String anonKeyLabel;
  final String anonKeyHint;
  final String anonKeyHelper;
  final String connect;

  /// 'World {code}'
  final String worldTitlePattern;

  /// 'clock {n}'
  final String clockStatusPattern;

  /// 'host handover to {name} pending'
  final String hostHandoverPendingPattern;

  /// 'Accept the promotion of {name} on this device'
  final String acceptPromotionPattern;

  /// 'Withdraw the pending promotion of {name}'
  final String withdrawPromotionPattern;

  /// 'Hand over world {code}'
  final String handoverPickerTitlePattern;

  /// 'Delete world {code}?'
  final String deleteRoomTitlePattern;

  /// The delete confirmation with the seat list spelled out.
  final String deleteRoomBodyPattern;

  /// 'Leave world {code}?'
  final String leaveRoomTitlePattern;

  /// The leave warning when the departing seat is unknown.
  final String leaveRoomBodyAllPattern;

  /// The leave warning personalized with the seat name.
  final String leaveRoomBodySeatPattern;

  // -- Direct entry + shared lobby step ------------------------------------
  final String directEntry;
  final String soloStart;
  final String addSeat;
  final String seatsHeader;
  final String joinSectionHeader;
  final String gameNumberLabel;
  final String gameNumberHint;
  final String joinGame;
  final String gameNumberMissing;
  final String gameRoomMissing;
  final String gameWrongPassword;
  final String gameJoinFailed;
  final String joinPasswordLabel;
  final String hotSeatNote;

  /// Tooltip on a guest seat's remove button.
  final String removeSeatTooltip;

  /// The '(you)' marker beside the local player's seat.
  final String youMarker;
  final String inviteHeader;
  final String inviteLinkLabel;
  final String inviteLinkHint;
  final String inviteCopy;
  final String inviteCopied;
  final String inviteSendEmail;

  /// Caption under the lobby's invite QR code.
  final String inviteQrHint;
  final String inviteShare;

  /// Confirmation after the invite QR image was shared successfully.
  final String inviteQrSharedPattern;

  String inviteQrShared(String code) =>
      inviteQrSharedPattern.replaceAll('{code}', code);
  final String invitePaste;
  final String invitePastedJoin;
  final String inviteNothingToPaste;
  final String inviteScan;
  final String inviteScanCameraUnavailable;
  final String inviteJoinedWith;
  final String startingTable;

  // -- Lobby entry + open seats -------------------------------------------
  final String lobbyNameLabel;
  final String lobbyNameHint;
  final String lobbyBannerHint;
  final String lobbySingle;
  final String lobbyMulti;
  final String openSeatPattern;
  final String claimSeatTooltip;
  final String claimSeatTitle;
  final String claimSeatHint;
  final String claimSeat;
  final String claimedSeatToast;
  final String editSeatTooltip;
  final String editSeatTitle;
  final String reopenSeat;

  /// The open-seat label: 'SEAT 2 — open' — an unclaimed roster slot
  /// waiting for the friend who will sit there.
  String openSeat(int n) => openSeatPattern.replaceAll('{n}', '$n');

  /// The welcome after a seat is claimed: 'Seat taken — welcome, Rook!'.
  String claimedSeatWelcome(String name) =>
      claimedSeatToast.replaceAll('{name}', name);

  /// The confirm dialog asking the pasted/received invite's player to
  /// take the seat as their persisted persona: 'Invito trovato — entrare
  /// come {name}?' → the name substituted.
  String invitePastedJoinAs(String name) =>
      invitePastedJoin.replaceAll('{name}', name);

  /// The snackbar once a received invite is accepted — the table and
  /// the persona named together, so the jump is visible:
  /// 'Ingresso al tavolo {code} come {name}.' → both substituted.
  String inviteJoinedAs(String name, String code) =>
      inviteJoinedWith.replaceAll('{name}', name).replaceAll('{code}', code);

  /// The exit confirmation as the table starts, riding the handoff
  /// transition onto the game screen:
  /// 'Avvio del tavolo {code}…' → the code substituted.
  String startingTableAs(String code) =>
      startingTable.replaceAll('{code}', code);

  // -- Interpolated phrasing ----------------------------------------------

  /// The splash greeting for an anonymous (or first-visit) player.
  String welcome(String name, String appName) =>
      welcomePattern.replaceAll('{name}', name).replaceAll('{app}', appName);

  /// The splash greeting for a signed-in player.
  String welcomeBack(String name, String appName) => welcomeBackPattern
      .replaceAll('{name}', name)
      .replaceAll('{app}', appName);

  /// The settings line under a signed-in address.
  String signedInAs(String email) =>
      signedInAsPattern.replaceAll('{email}', email);

  String signedInWithProvider(String provider, String email) =>
      signedInWithProviderPattern
          .replaceAll('{provider}', provider)
          .replaceAll('{email}', email);

  /// The signup confirmation line with the address spelled out.
  String confirmationSent(String email) =>
      confirmationSentPattern.replaceAll('{email}', email);

  /// The reset-email-sent line with the address spelled out.
  String resetSent(String email) =>
      resetSentPattern.replaceAll('{email}', email);

  /// The confirm-code failure line with the address and the code the
  /// server actually received, so a wrong / expired / already-used code is
  /// diagnosable instead of mysterious.
  String confirmationCodeFailed(String email, String code) =>
      confirmationCodeFailedPattern
          .replaceAll('{email}', email)
          .replaceAll('{code}', code);

  /// The account-suspension line with the window spelled out ('—' when the
  /// server sent none).
  String accountSuspendedUntil(String until) =>
      accountSuspendedUntilPattern.replaceAll('{until}', until);

  /// The hint on a summary chip with no tooltip of its own ('Edit Avatar').
  String editStep(String step) => editStepPattern.replaceAll('{step}', step);

  /// The lobby wizard's step header.
  String stepHeader(int step, int total, String title) => stepHeaderPattern
      .replaceAll('{step}', '$step')
      .replaceAll('{total}', '$total')
      .replaceAll('{title}', title);

  // -- Multiplayer phrasing -----------------------------------------------

  /// The room card's title ('World KZ9Q2').
  String worldTitle(String code) =>
      worldTitlePattern.replaceAll('{code}', code);

  /// The local seat's chip label ('Mara (you)').
  String youName(String name) => '$name $youSuffix';

  /// The room status clock ('clock 42').
  String clockStatus(int hour) => clockStatusPattern.replaceAll('{n}', '$hour');

  /// A pending host handover, as the status line shows it.
  String hostHandoverPending(String name) =>
      hostHandoverPendingPattern.replaceAll('{name}', name);

  /// The Claim button's tooltip.
  String acceptPromotion(String name) =>
      acceptPromotionPattern.replaceAll('{name}', name);

  /// The cancel-handover menu entry's subtitle.
  String withdrawPromotion(String name) =>
      withdrawPromotionPattern.replaceAll('{name}', name);

  /// The handover seat picker's title.
  String handoverPickerTitle(String code) =>
      handoverPickerTitlePattern.replaceAll('{code}', code);

  /// The delete confirmation's title.
  String deleteRoomTitle(String code) =>
      deleteRoomTitlePattern.replaceAll('{code}', code);

  /// The delete confirmation's body, with the seat list spelled out.
  String deleteRoomBody(String seats) =>
      deleteRoomBodyPattern.replaceAll('{seats}', seats);

  /// The leave confirmation's title.
  String leaveRoomTitle(String code) =>
      leaveRoomTitlePattern.replaceAll('{code}', code);

  /// The leave warning when the departing seat is unknown.
  String leaveRoomBodyAll(String seats) =>
      leaveRoomBodyAllPattern.replaceAll('{seats}', seats);

  /// The leave warning personalized with the seat name.
  String leaveRoomBodySeat(String name, String others) =>
      leaveRoomBodySeatPattern
          .replaceAll('{name}', name)
          .replaceAll('{others}', others);
}
