import 'package:flutter/material.dart';
import '../../../data/account_content.dart';
import '../../../app/theme.dart';
import '../widgets/account_widgets.dart';

/* ------------------------------------------------------ Help and Support */

/// Three large cards, built from [kHelpOptions]. Add an option there and it appears here.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key, required this.onBack, required this.onNavigate});
  final VoidCallback onBack;
  final ValueChanged<AccountRoute> onNavigate;

  @override
  Widget build(BuildContext context) {
    return AccountScaffold(
      route: AccountRoute.help,
      onBack: onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < kHelpOptions.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            PressTile(
              large: true,
              title: kHelpOptions[i].title,
              description: kHelpOptions[i].description,
              onTap: () => onNavigate(kHelpOptions[i].route),
            ),
          ],
        ],
      ),
    );
  }
}

/* -------------------------------------------------------- Report a Problem */

class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({super.key, required this.onBack, required this.onDone});
  final VoidCallback onBack;

  /// Called after the thank-you modal closes; the flow returns to Help and Support.
  final VoidCallback onDone;

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  String? _category;
  String _text = '';
  String? _error;
  bool _sending = false;

  Future<void> _submit() async {
    if (_text.trim().isEmpty) {
      setState(() => _error = 'Please describe the problem.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _error = null;
      _sending = true;
    });
    await Future.delayed(const Duration(milliseconds: 600)); // TODO(backend): send the report
    if (!mounted) return;
    setState(() => _sending = false);
    await showThankYouDialog(context, kReportProblemThanks);
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return AccountScaffold(
      route: AccountRoute.reportProblem,
      onBack: widget.onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDropdown(
            label: kProblemCategoryLabel,
            placeholder: kProblemCategoryPlaceholder,
            options: kProblemCategories,
            value: _category,
            onChanged: (v) => setState(() => _category = v),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 320),
            curve: Curves.ease,
            alignment: Alignment.topCenter,
            child: _category == null
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 22),
                      AppTextArea(
                        label: kProblemDescribeLabel,
                        onChanged: (v) => _text = v,
                        error: _error,
                      ),
                      const SizedBox(height: 24),
                      TintButton(
                        label: _sending ? 'Submitting...' : kSubmitLabel,
                        tint: TintColor.purple,
                        onPressed: _sending ? null : _submit,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/* ----------------------------------------------- Report Incorrect Information */

class ReportInfoScreen extends StatefulWidget {
  const ReportInfoScreen({super.key, required this.onBack, required this.onDone});
  final VoidCallback onBack;
  final VoidCallback onDone;

  @override
  State<ReportInfoScreen> createState() => _ReportInfoScreenState();
}

class _ReportInfoScreenState extends State<ReportInfoScreen> {
  String? _category;
  String _describe = '';
  String _correction = '';
  String? _describeError;
  String? _correctionError;
  bool _sending = false;

  Future<void> _submit() async {
    final dErr = _describe.trim().isEmpty ? 'Please describe the incorrect information.' : null;
    final cErr = _correction.trim().isEmpty ? 'Please suggest a correction.' : null;
    setState(() {
      _describeError = dErr;
      _correctionError = cErr;
    });
    if (dErr != null || cErr != null) return;

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _sending = true);
    await Future.delayed(const Duration(milliseconds: 600)); // TODO(backend): send the report
    if (!mounted) return;
    setState(() => _sending = false);
    await showThankYouDialog(context, kReportInfoThanks);
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return AccountScaffold(
      route: AccountRoute.reportInfo,
      onBack: widget.onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDropdown(
            label: kInfoCategoryLabel,
            placeholder: kInfoCategoryPlaceholder,
            options: kIncorrectInfoCategories,
            value: _category,
            onChanged: (v) => setState(() => _category = v),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 320),
            curve: Curves.ease,
            alignment: Alignment.topCenter,
            child: _category == null
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 22),
                      AppTextArea(
                        label: kInfoDescribeLabel,
                        minLines: 5,
                        onChanged: (v) => _describe = v,
                        error: _describeError,
                      ),
                      const SizedBox(height: 20),
                      AppTextArea(
                        label: kInfoCorrectionLabel,
                        minLines: 5,
                        onChanged: (v) => _correction = v,
                        error: _correctionError,
                      ),
                      const SizedBox(height: 24),
                      TintButton(
                        label: _sending ? 'Submitting...' : kSubmitLabel,
                        tint: TintColor.purple,
                        onPressed: _sending ? null : _submit,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------- App Troubleshooting */

class TroubleshootingScreen extends StatefulWidget {
  const TroubleshootingScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  State<TroubleshootingScreen> createState() => _TroubleshootingScreenState();
}

class _TroubleshootingScreenState extends State<TroubleshootingScreen> {
  int? _open; // all collapsed at first; opening one closes the previous

  @override
  Widget build(BuildContext context) {
    return AccountScaffold(
      route: AccountRoute.troubleshooting,
      onBack: widget.onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(kTroubleshootHeading, style: jost(size: 22, weight: FontWeight.w700, color: AppColors.deep)),
          const SizedBox(height: 4),
          Text(kTroubleshootSubheading, style: jost(size: 15, color: AppColors.soft)),
          const SizedBox(height: 18),
          for (var i = 0; i < kTroubleshootItems.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            AccordionCard(
              title: '${i + 1}. ${kTroubleshootItems[i].title}',
              description: kTroubleshootItems[i].description,
              solutions: kTroubleshootItems[i].solutions,
              expanded: _open == i,
              onTap: () => setState(() => _open = _open == i ? null : i),
            ),
          ],
        ],
      ),
    );
  }
}

/* ---------------------------------------------------------------------- FAQ */

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key, required this.onBack, required this.onNavigate, required this.onLoginRequired});
  final VoidCallback onBack;

  /// Where an FAQ navigation card sends the user (decided by the Dashboard).
  final ValueChanged<AppDestination> onNavigate;

  /// A guest tapped a locked card and chose Log in.
  final VoidCallback onLoginRequired;

  @override
  Widget build(BuildContext context) {
    return AccountScaffold(
      route: AccountRoute.faq,
      onBack: onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(kFaqHeading, style: jost(size: 28, weight: FontWeight.w700, color: AppColors.deep)),
          ),
          const SizedBox(height: 22),
          for (var i = 0; i < kFaqItems.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: 18),
              Divider(height: 1, color: rgba(205, 123, 180, .35)),
              const SizedBox(height: 18),
            ],
            _FaqEntry(number: i + 1, item: kFaqItems[i], onNavigate: onNavigate, onLoginRequired: onLoginRequired),
          ],
        ],
      ),
    );
  }
}

class _FaqEntry extends StatelessWidget {
  const _FaqEntry({
    required this.number,
    required this.item,
    required this.onNavigate,
    required this.onLoginRequired,
  });
  final int number;
  final FaqItem item;
  final ValueChanged<AppDestination> onNavigate;
  final VoidCallback onLoginRequired;

  @override
  Widget build(BuildContext context) {
    final action = item.action;
    final type = AccountScope.of(context).type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(right: 12, top: 1),
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.pur),
              child: Center(
                child: Text('$number', style: jost(size: 14, weight: FontWeight.w700, color: Colors.white)),
              ),
            ),
            Expanded(
              child: Text(
                item.question,
                style: jost(size: 17.5, weight: FontWeight.w700, height: 1.3, color: AppColors.deep),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 40),
          child: Text(item.answer, style: jost(size: 15.2, height: 1.6, color: AppColors.ink)),
        ),
        if (action != null) ...[
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: PressTile(
              title: action.label,
              // e.g. TARA Lens is unavailable to guests
              disabled: !canOpenDestination(type, action.destination),
              onLockedTap: () async {
                final login = await showLoginRequiredDialog(
                  context,
                  feature: kDestinationNames[action.destination] ?? 'This feature',
                );
                if (login) onLoginRequired();
              },
              onTap: () => onNavigate(action.destination),
            ),
          ),
        ],
      ],
    );
  }
}