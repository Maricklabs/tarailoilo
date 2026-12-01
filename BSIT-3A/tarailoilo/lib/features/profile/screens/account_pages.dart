import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../app/providers.dart' show PrefKeys;
import '../../map/controllers/places_tracker.dart';
import '../../../widgets/icons.dart';
import '../../../data/account_content.dart';
import '../../../app/theme.dart';
import '../widgets/account_widgets.dart';
import '../../../widgets/element_design.dart' show AppCheckbox, AvatarPicker;

/* ------------------------------------------------- Notification Settings */

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _on = false;
  bool _expanded = false;
  // which categories are selected (ids from kNotificationOptions)
  final Set<String> _selected = {for (final o in kNotificationOptions) o.id};

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) setState(() => _on = prefs.getBool(PrefKeys.notificationsOn) ?? false);
    });
  }

  Future<void> _toggle(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value) {
      // Stays off if the phone's permission is refused.
      final allowed = await PlacesTracker.instance.requestNotificationPermission();
      await prefs.setBool(PrefKeys.notificationsOn, allowed);
      if (mounted) setState(() => _on = allowed);
      return;
    }
    // Turning off needs confirmation; Cancel leaves everything as it was.
    if (!mounted) return;
    final confirmed = await showNotificationOffDialog(context);
    if (!mounted || !confirmed) return;
    await prefs.setBool(PrefKeys.notificationsOn, false);
    setState(() {
      _on = false;
      _expanded = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AccountScaffold(
      route: AccountRoute.notifications,
      onBack: widget.onBack,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: rgba(205, 123, 180, .55), width: 1.5),
          boxShadow: [BoxShadow(color: rgba(165, 70, 136, .13), blurRadius: 18, offset: const Offset(0, 6))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kNotificationHeading,
                        style: jost(size: 17, weight: FontWeight.w700, letterSpacing: 0.4, color: AppColors.deep),
                      ),
                      const SizedBox(height: 8),
                      Text(kNotificationBody, style: jost(size: 14.4, height: 1.55, color: AppColors.soft)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                AppToggle(value: _on, onChanged: _toggle, label: 'Notifications'),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.ease,
              alignment: Alignment.topCenter,
              child: !_on
                  ? const SizedBox(width: double.infinity)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 14),
                        Divider(height: 1, color: rgba(205, 123, 180, .35)),
                        Semantics(
                          button: true,
                          expanded: _expanded,
                          label: kNotificationExpandLabel,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _expanded = !_expanded),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      kNotificationExpandLabel,
                                      style: jost(size: 15.2, weight: FontWeight.w600, color: AppColors.pur),
                                    ),
                                  ),
                                  AnimatedRotation(
                                    turns: _expanded ? 0.5 : 0,
                                    duration: const Duration(milliseconds: 280),
                                    child: Icn(AcIc.chevron, size: 22, color: AppColors.pur),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.ease,
                          alignment: Alignment.topCenter,
                          child: !_expanded
                              ? const SizedBox(width: double.infinity)
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (final o in kNotificationOptions)
                                      AppCheckbox(
                                        checked: _selected.contains(o.id),
                                        onChanged: (v) => setState(() {
                                          if (v) {
                                            _selected.add(o.id);
                                          } else {
                                            _selected.remove(o.id);
                                          }
                                        }),
                                        label: Text(o.label, style: jost(size: 15.2, height: 1.4)),
                                      ),
                                  ],
                                ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ----------------------------------------------------------------- Feedback */

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key, required this.onBack, required this.onDone});
  final VoidCallback onBack;

  /// Called after the thank-you modal closes; the flow returns to the Account page.
  final VoidCallback onDone;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  String _text = '';
  String? _error;
  bool _sending = false;

  Future<void> _submit() async {
    if (_text.trim().isEmpty) {
      setState(() => _error = 'Please write your feedback first.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _error = null;
      _sending = true;
    });
    await Future.delayed(const Duration(milliseconds: 600)); // TODO(backend): send the feedback
    if (!mounted) return;
    setState(() => _sending = false);
    await showThankYouDialog(context, kFeedbackThanks);
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return AccountScaffold(
      route: AccountRoute.feedback,
      onBack: widget.onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            kFeedbackHeading,
            textAlign: TextAlign.center,
            style: jost(size: 21, weight: FontWeight.w700, height: 1.3, color: AppColors.deep),
          ),
          const SizedBox(height: 20),
          AppTextArea(label: null, minLines: 9, onChanged: (v) => _text = v, error: _error),
          const SizedBox(height: 24),
          TintButton(
            label: _sending ? 'Submitting...' : kSubmitLabel,
            tint: TintColor.purple,
            onPressed: _sending ? null : _submit,
          ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------- TARA Guide / About */

/// TARA Guide and About Us. Header only for now; when paragraphs are added to
/// [kGuideParagraphs] / [kAboutParagraphs] they are shown here automatically.
class InfoPageScreen extends StatelessWidget {
  const InfoPageScreen({super.key, required this.route, required this.onBack});

  /// AccountRoute.guide or AccountRoute.aboutUs.
  final AccountRoute route;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final paragraphs = route == AccountRoute.guide ? kGuideParagraphs : kAboutParagraphs;
    return AccountScaffold(
      route: route,
      onBack: onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(p, style: jost(size: 16, height: 1.7, color: AppColors.ink)),
            ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------ Change Avatar */

/// Guests can't edit their profile, but they can pick any of the six built-in avatars.
/// No photo upload here (allowCustom is off).
class ChangeAvatarScreen extends StatefulWidget {
  const ChangeAvatarScreen({super.key, required this.initial, required this.onBack, required this.onSave});
  final String initial;
  final VoidCallback onBack;
  final ValueChanged<String> onSave;

  @override
  State<ChangeAvatarScreen> createState() => _ChangeAvatarScreenState();
}

class _ChangeAvatarScreenState extends State<ChangeAvatarScreen> {
  late String _avatar = widget.initial;

  @override
  Widget build(BuildContext context) {
    return AccountScaffold(
      route: AccountRoute.changeAvatar,
      onBack: widget.onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: ProfileAvatar(name: _avatar, size: 110)),
          const SizedBox(height: 10),
          AvatarPicker(
            value: _avatar,
            customPath: null,
            allowCustom: false,
            showLabel: false,
            onChanged: (v, _) => setState(() => _avatar = v),
          ),
          const SizedBox(height: 24),
          TintButton(
            label: kChangeAvatarSave,
            tint: TintColor.purple,
            // TODO(backend): save the guest's avatar
            onPressed: () => widget.onSave(_avatar),
          ),
        ],
      ),
    );
  }
}