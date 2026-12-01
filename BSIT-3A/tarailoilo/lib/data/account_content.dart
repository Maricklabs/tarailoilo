// ALL Account-section content lives here, separate from the UI.
// To add an FAQ, change an answer, add a troubleshooting issue, a Help option or a
// dropdown category, edit ONLY this file. The pages just render what is listed here.
//
// Frontend only: the user and passed-landmark data below are placeholders that the
// backend will replace later.

/* ------------------------------------------------------------ Navigation ids */

/// Every page inside the Account section.
enum AccountRoute {
  account,
  editProfile,
  notifications,
  feedback,
  guide,
  faq,
  help,
  aboutUs,
  reportProblem,
  reportInfo,
  troubleshooting,
  changeAvatar,
}

/// Places outside the Account section that an FAQ card can send the user to.
/// The Dashboard decides what each one does (see Dashboard._navigateTo).
enum AppDestination { home, lens, journey, phrasebook, events, chat }

/* ------------------------------------------------------------ Account type */

/// Guests (Log in as Guest) have limited permissions; registered users have everything.
/// TODO(backend): set this from the real session. For now the app sets it from how the user logged in.
enum AccountType { registered, guest }

/// Account pages a guest can NOT open (they are hidden/disabled and blocked in AccountFlow).
const Set<AccountRoute> kGuestBlockedRoutes = {
  AccountRoute.editProfile,
};

/// Places a guest can NOT be sent to (FAQ cards, dashboard shortcuts, ...).
const Set<AppDestination> kGuestBlockedDestinations = {
  AppDestination.lens,
  AppDestination.journey,
  AppDestination.chat,
};

bool canOpenRoute(AccountType type, AccountRoute route) =>
    type == AccountType.registered || !kGuestBlockedRoutes.contains(route);

bool canOpenDestination(AccountType type, AppDestination destination) =>
    type == AccountType.registered || !kGuestBlockedDestinations.contains(destination);

const String kGuestLockedNote = 'Log in to unlock this feature.';
const String kLoginRequiredTitle = 'Log in to unlock';
const String kLoginRequiredConfirm = 'Log in';
const String kLoginRequiredCancel = 'Maybe later';
String loginRequiredBody(String feature) =>
    '$feature is available to registered accounts only. Log in or sign in to unlock it.';

/// Names shown in the "Log in to unlock" prompt.
const Map<AppDestination, String> kDestinationNames = {
  AppDestination.lens: 'TARA Lens',
  AppDestination.journey: 'My Journey',
  AppDestination.chat: 'Ask TATA',
};
const String kGuestAccountLabel = 'Guest account';
const String kChangeAvatarSave = 'Save Avatar';

/* ---------------------------------------------------------------------- User */

/// The person shown on the Account page.
class AccountUser {
  const AccountUser({
    required this.firstName,
    required this.fullName,
    required this.avatar,
    required this.memberSince,
    this.photoUrl,
  });
  final String firstName;
  final String fullName;
  final String avatar; // name from kAvatars (assets/avatars/<name>.png), or 'custom'
  final int memberSince;

  /// Uploaded profile photo, used when [avatar] is 'custom'.
  final String? photoUrl;

  /// Builds the user from a Supabase `profiles` row.
  factory AccountUser.fromProfile(Map<String, dynamic> p) {
    final first = (p['first_name'] as String?)?.trim() ?? '';
    final last = (p['last_name'] as String?)?.trim() ?? '';
    return AccountUser(
      firstName: first.isEmpty ? 'Traveler' : first,
      fullName: '$first $last'.trim().isEmpty ? 'Traveler' : '$first $last'.trim(),
      avatar: (p['avatar'] as String?) ?? '',
      memberSince: DateTime.tryParse(p['created_at'] as String? ?? '')?.year ?? DateTime.now().year,
      photoUrl: p['avatar_url'] as String?,
    );
  }

  AccountUser copyWith({String? avatar}) => AccountUser(
        firstName: firstName,
        fullName: fullName,
        avatar: avatar ?? this.avatar,
        memberSince: memberSince,
        photoUrl: photoUrl,
      );
}

/// Placeholder guest profile (guests have no name of their own).
const AccountUser kPlaceholderGuest = AccountUser(
  firstName: 'Guest',
  fullName: 'Guest',
  avatar: 'banana',
  memberSince: 2026,
);

const AccountUser kPlaceholderUser = AccountUser(
  firstName: 'Juan',
  fullName: 'Juan Dela Cruz',
  avatar: 'mango',
  memberSince: 2026,
);

String welcomeText(AccountUser u) => 'Welcome, ${u.firstName}!';

/* ---------------------------------------------------------------- Page titles */

class PageInfo {
  const PageInfo(this.title, this.backLabel, {this.subtitle});
  final String title;
  final String backLabel;

  /// Under the heading. When null the page shows "Welcome, <name>!".
  final String? subtitle;
}

const Map<AccountRoute, PageInfo> kPageInfo = {
  AccountRoute.account: PageInfo('Account', 'Back to Home'),
  AccountRoute.help: PageInfo('Help and Support', 'Back to Account'),
  AccountRoute.reportProblem: PageInfo(
    'Report a Problem',
    'Back to Help and Support',
    subtitle: "Report bugs, errors, or features that aren't working properly.",
  ),
  AccountRoute.reportInfo: PageInfo(
    'Report Incorrect Information',
    'Back to Help and Support',
    subtitle: 'Notify us about inaccurate landmark details, food descriptions, or event information.',
  ),
  AccountRoute.troubleshooting: PageInfo(
    'App Troubleshooting',
    'Back to Help and Support',
    subtitle: 'Find solutions to common technical problems, such as camera, GPS, or login issues.',
  ),
  AccountRoute.faq: PageInfo('Frequently Asked Questions', 'Back to Account'),
  AccountRoute.guide: PageInfo('TARA Guide', 'Back to Account'),
  AccountRoute.aboutUs: PageInfo('About Us', 'Back to Account'),
  AccountRoute.notifications: PageInfo('Notification Settings', 'Back to Account'),
  AccountRoute.feedback: PageInfo('Feedback', 'Back to Account'),
  AccountRoute.changeAvatar: PageInfo(
    'Change Avatar',
    'Back to Account',
    subtitle: 'Choose one of our avatars.',
  ),
  // editProfile reuses the Information screen, which has its own header.
};

/* ------------------------------------------------------------- Account menu */

enum SettingsAction { deleteAccount }

class SettingsEntry {
  const SettingsEntry(this.label, this.icon, {this.route, this.action});
  final String label;

  /// Icon key, see AcIc in widgets/account_widgets.dart.
  final String icon;
  final AccountRoute? route;
  final SettingsAction? action;
}

class SettingsGroup {
  const SettingsGroup(this.title, this.entries);
  final String title;
  final List<SettingsEntry> entries;
}

const List<SettingsGroup> kSettingsGroups = [
  SettingsGroup('Settings', [
    SettingsEntry('Notifications Settings', 'bell', route: AccountRoute.notifications),
    SettingsEntry('Feedback', 'feedback', route: AccountRoute.feedback),
    SettingsEntry('Delete Account', 'trash', action: SettingsAction.deleteAccount),
  ]),
  SettingsGroup('Help and Information', [
    SettingsEntry('TARA Guide', 'book', route: AccountRoute.guide),
    SettingsEntry('FAQ', 'faq', route: AccountRoute.faq),
    SettingsEntry('Help and Support', 'support', route: AccountRoute.help),
    SettingsEntry('About Us', 'info', route: AccountRoute.aboutUs),
  ]),
];

/* ----------------------------------------------------------- Help & Support */

class HelpOption {
  const HelpOption(this.title, this.description, this.route);
  final String title;
  final String description;
  final AccountRoute route;
}

const List<HelpOption> kHelpOptions = [
  HelpOption(
    'Report a Problem',
    "Report bugs, errors, or features that aren't working properly.",
    AccountRoute.reportProblem,
  ),
  HelpOption(
    'Report Incorrect Information',
    'Notify us about inaccurate landmark details, food descriptions, or event information.',
    AccountRoute.reportInfo,
  ),
  HelpOption(
    'App Troubleshooting',
    'Find solutions to common technical problems, such as camera, GPS, or login issues.',
    AccountRoute.troubleshooting,
  ),
];

/* -------------------------------------------------------------- Report forms */

const String kProblemCategoryLabel = 'Problem Category';
const String kProblemCategoryPlaceholder = 'Select a Problem to report';
const String kProblemDescribeLabel = 'Describe the Problem';
const List<String> kProblemCategories = [
  'App Crashing',
  'Login & Account Issues',
  'Navigation Issues',
  'Tara Lens Issues',
  'Map & Location Issues',
  'Notification Issues',
  'Chatbot Issues',
  'Other',
];

const String kInfoCategoryLabel = 'Problem Category';
const String kInfoCategoryPlaceholder = 'Select a category';
const String kInfoDescribeLabel = 'Describe the Incorrect Information';
const String kInfoCorrectionLabel = 'Suggested Correction';
const List<String> kIncorrectInfoCategories = ['Landmarks', 'Local Food', 'Phrasebook'];

const String kTextAreaHint = 'Write something here...';
const String kSubmitLabel = 'Submit';

/* ------------------------------------------------------------ Confirmations */

/// How long a thank-you modal stays before the app moves on.
const Duration kConfirmationDuration = Duration(seconds: 5);

class ModalCopy {
  const ModalCopy(this.title, this.description);
  final String title;
  final String description;
}

const ModalCopy kReportProblemThanks = ModalCopy(
  'Thank you for reporting the problem!',
  'You may check our FAQ, App Troubleshooting, or ask our AI Chatbot TATA to see if your problem is already addressed.',
);

const ModalCopy kReportInfoThanks = ModalCopy(
  'Thank you for reporting the incorrect information!',
  'We will review this problem and make changes.',
);

const ModalCopy kFeedbackThanks = ModalCopy(
  'Thank you for helping us make our app even better!',
  'TARA ILOILO would take this to our highest priority for you to enjoy using our app.',
);

/* ------------------------------------------------------------ Troubleshooting */

const String kTroubleshootHeading = 'Having trouble?';
const String kTroubleshootSubheading = 'Select an issue to view possible solutions.';
const String kSolutionLabel = 'Possible Solution:';

class TroubleshootItem {
  const TroubleshootItem(this.title, this.description, this.solutions);
  final String title;
  final String description;
  final List<String> solutions;
}

const List<TroubleshootItem> kTroubleshootItems = [
  TroubleshootItem('Camera Not Working', 'TARA Lens cannot access or open your camera.', [
    'Check your device settings and allow TARA Iloilo to access your camera.',
    'Close and reopen the app.',
  ]),
  TroubleshootItem('Location Not Detected', "Your current location isn't showing correctly.", [
    "Turn on your device's location services and allow location permission for TARA Iloilo.",
    'Make sure GPS is enabled.',
  ]),
  TroubleshootItem('Notifications Not Appearing', "You aren't receiving place or event notifications.", [
    "Check that notifications are enabled in both your device settings and TARA Iloilo's Notification Settings.",
  ]),
  TroubleshootItem('Unable to Log In', 'You cannot access your account.', [
    'Double-check your login credentials and internet connection.',
    'If the issue continues, use Help and Support to report it.',
  ]),
  TroubleshootItem('App Not Loading', "Pages or information aren't loading properly.", [
    'Check your internet connection.',
    'Close and reopen the app, then try again.',
  ]),
  TroubleshootItem('TATA Not Responding', "The chatbot isn't generating a response.", [
    'Check your internet connection and try sending your question again.',
  ]),
];

/* ----------------------------------------------------------------------- FAQ */

const String kFaqHeading = 'FAQs';

/// A card under an FAQ answer that sends the user somewhere in the app.
class FaqAction {
  const FaqAction(this.label, this.destination);
  final String label;
  final AppDestination destination;
}

class FaqItem {
  const FaqItem(this.question, this.answer, {this.action});
  final String question;
  final String answer;
  final FaqAction? action;
}

/// SAMPLE questions and answers. Replace with the real FAQ content later.
const List<FaqItem> kFaqItems = [
  FaqItem(
    'How can I use TARA Lens?',
    'Open TARA Lens, point your camera at a food or landmark, and TARA Iloilo will tell you more about it.',
    action: FaqAction('Go to TARA Lens', AppDestination.lens),
  ),
  FaqItem(
    'Where can I see events happening in Iloilo?',
    'Ongoing events are shown on the Home page. Tap See All to view the full list.',
    action: FaqAction('Go to Events', AppDestination.events),
  ),
  FaqItem(
    'How do I ask TATA a question?',
    'Tap the Ask TATA button, type your question, and TATA will answer or suggest where to look.',
    action: FaqAction('Ask TATA', AppDestination.chat),
  ),
  FaqItem(
    'Can I use the app without an account?',
    'Yes. You can continue as a guest to explore selected features. Some features are only for registered users.',
  ),
  FaqItem(
    'How do I change my profile information?',
    'Open Account and tap Edit Profile to update your details.',
  ),
];

/* ---------------------------------------------------------- Guide and About */

/// Empty for now. When content is added, each string becomes a paragraph on the page.
const List<String> kGuideParagraphs = [];
const List<String> kAboutParagraphs = [];

/* ------------------------------------------------------------ Notifications */

const String kNotificationHeading = 'TARA ILO NOTIFICATION';
const String kNotificationBody =
    'Tap the button to allow TARA Iloilo to send you notifications.\nOr you may choose which updates and notifications you want to receive from TARA Iloilo.';
const String kNotificationExpandLabel = 'Choose what to receive';

class NotificationOption {
  const NotificationOption(this.id, this.label);
  final String id;
  final String label;
}

const List<NotificationOption> kNotificationOptions = [
  NotificationOption('events', 'Events only'),
  NotificationOption('journey', 'My Journey only'),
];

const String kNotificationOffTitle = 'Turn Off Notifications?';
const String kNotificationOffDescription = 'You can always turn notifications back on in Settings.';
const String kNotificationOffIntro = 'If you turn them off, you will no longer receive notifications about:';
const List<String> kNotificationOffList = [
  'Places and landmarks you pass.',
  'Newly available events in Iloilo.',
];
const String kNotificationOffConfirm = 'Turn off Notifications';

const String kNotificationAskTitle = 'Turn On Notifications?';
const String kNotificationAskDescription =
    'TaraIlo can tell you when you pass a place or landmark. You can change this anytime in Settings.';
const String kNotificationAskConfirm = 'Turn on Notifications';
const String kNotificationAskLater = 'Not now';

/* ----------------------------------------------------------- Delete account */

const String kDeleteTitle = 'ARE YOU SURE YOU WANT TO DELETE THIS ACCOUNT?';
const String kDeleteDescription =
    "Deleting this account would make you lose all your saved activities and data in the app. You'll have to sign in again.";
const String kDeleteWarning =
    'Account deletion is permanent. Once deleted, your account and associated data cannot be recovered.';
const String kDeleteCheckbox = 'I understand this, and will proceed.';
const String kDeleteConfirm = 'Delete This Account';
const String kCancelLabel = 'Cancel';

/* ------------------------------------------------------------------ Feedback */

const String kFeedbackHeading = 'Let us know how we can improve our app even better!';
