import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../utils/whatsapp.dart';
import 'ui.dart';

const _grades = ['Grade 9', 'Grade 10', 'Grade 11', 'Grade 12'];
const _boards = ['CBSE', 'ICSE', 'IB', 'State Board'];
const _timings = ['Weekday evenings', 'Weekends', 'Life Skills (weekends)', 'Flexible'];
const _interests = ['Academics', 'Life Skills', 'Both', 'Free demo class'];

/// Admission enquiry form. On submit it opens WhatsApp with every answer
/// filled in, so the parent only has to press send.
class EnquiryForm extends StatefulWidget {
  /// Called after WhatsApp opened successfully (e.g. to close a sheet).
  final VoidCallback? onSent;

  const EnquiryForm({super.key, this.onSent});

  @override
  State<EnquiryForm> createState() => _EnquiryFormState();
}

class _EnquiryFormState extends State<EnquiryForm> {
  final _formKey = GlobalKey<FormState>();
  final _student = TextEditingController();
  final _parent = TextEditingController();
  final _phone = TextEditingController();
  final _subjects = TextEditingController();
  final _message = TextEditingController();
  String? _grade;
  String? _board;
  String _interest = 'Free demo class';
  final Set<String> _timing = {};
  bool _sending = false;

  @override
  void dispose() {
    _student.dispose();
    _parent.dispose();
    _phone.dispose();
    _subjects.dispose();
    _message.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  String? _validatePhone(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Required';
    if (digits.length < 10 || digits.length > 12) {
      return 'Enter a valid mobile number';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);
    final message = buildWhatsAppMessage(
      "Hi Incendia! I'd like to enquire about admission.",
      {
        'Interested in': _interest,
        'Student': _student.text,
        'Grade': _grade ?? '',
        'Board': _board ?? '',
        'Parent': _parent.text,
        'Phone': _phone.text,
        'Preferred timing': _timing.join(', '),
        'Subjects': _subjects.text,
        'Message': _message.text,
      },
    );
    final opened = await openWhatsApp(context, message);
    if (!mounted) return;
    setState(() => _sending = false);
    if (opened) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('WhatsApp opened with your details — just press send.'),
        ),
      );
      widget.onSent?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    Widget pair(Widget a, Widget b) => mobile
        ? Column(children: [a, const SizedBox(height: 14), b])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: a),
              const SizedBox(width: 14),
              Expanded(child: b),
            ],
          );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("I'm interested in", style: AppText.label(size: 14)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in _interests)
                ChoiceChip(
                  label: Text(i),
                  selected: _interest == i,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _interest = i),
                ),
            ],
          ),
          const SizedBox(height: 22),
          pair(
            TextFormField(
              controller: _student,
              decoration: const InputDecoration(labelText: "Student's name *"),
              textInputAction: TextInputAction.next,
              validator: _required,
            ),
            TextFormField(
              controller: _parent,
              decoration: const InputDecoration(labelText: "Parent's name *"),
              textInputAction: TextInputAction.next,
              validator: _required,
            ),
          ),
          const SizedBox(height: 14),
          pair(
            DropdownButtonFormField<String>(
              // `value` (not `initialValue`) so this builds on older Flutter SDKs too.
              value: _grade, // ignore: deprecated_member_use
              decoration: const InputDecoration(labelText: 'Grade *'),
              items: [
                for (final g in _grades) DropdownMenuItem(value: g, child: Text(g)),
              ],
              onChanged: (v) => setState(() => _grade = v),
              validator: _required,
            ),
            DropdownButtonFormField<String>(
              value: _board, // ignore: deprecated_member_use
              decoration: const InputDecoration(labelText: 'Board *'),
              items: [
                for (final b in _boards) DropdownMenuItem(value: b, child: Text(b)),
              ],
              onChanged: (v) => setState(() => _board = v),
              validator: _required,
            ),
          ),
          const SizedBox(height: 14),
          pair(
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(
                labelText: 'Mobile number *',
                prefixText: '+91 ',
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')),
              ],
              validator: _validatePhone,
            ),
            TextFormField(
              controller: _subjects,
              decoration: const InputDecoration(
                labelText: 'Subjects (e.g. Maths, Physics)',
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Preferred timing', style: AppText.label(size: 14)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _timings)
                FilterChip(
                  label: Text(t),
                  selected: _timing.contains(t),
                  showCheckmark: false,
                  onSelected: (on) => setState(
                    () => on ? _timing.add(t) : _timing.remove(t),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _message,
            decoration: const InputDecoration(
              labelText: 'Anything else we should know?',
              alignLabelWithHint: true,
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          PillButton(
            label: _sending ? 'Opening WhatsApp…' : 'Send enquiry on WhatsApp',
            icon: Icons.chat_rounded,
            style: PillStyle.whatsapp,
            large: true,
            expand: mobile,
            onPressed: _sending ? null : _submit,
          ),
          const SizedBox(height: 12),
          Text(
            'Opens WhatsApp with your details filled in — just press send. '
            'We usually reply within a few hours.',
            style: AppText.body(size: 13),
          ),
        ],
      ),
    );
  }
}

/// A bordered card wrapping [EnquiryForm] with a heading.
class EnquiryCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const EnquiryCard({
    super.key,
    this.title = 'Book a free demo class',
    this.subtitle = 'Tell us a little about your child and we’ll reach out on WhatsApp.',
  });

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    return Container(
      padding: EdgeInsets.all(mobile ? 22 : 40),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.hairline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.title(size: mobile ? 24 : 30)),
          const SizedBox(height: 8),
          Text(subtitle, style: AppText.body()),
          const SizedBox(height: 28),
          const EnquiryForm(),
        ],
      ),
    );
  }
}

/// Opens the enquiry form as a bottom sheet (mobile) or dialog (desktop).
Future<void> showEnquirySheet(BuildContext context) {
  final mobile = Breakpoints.isMobile(context);
  Widget body(BuildContext ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Book a free demo class',
                    style: AppText.title(size: mobile ? 22 : 28)),
              ),
              IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Close',
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Takes 30 seconds. We’ll reply on WhatsApp.',
            style: AppText.body(),
          ),
          const SizedBox(height: 24),
          EnquiryForm(onSent: () => Navigator.of(ctx).maybePop()),
        ],
      );

  if (mobile) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 16, 20, 20 + MediaQuery.viewInsetsOf(ctx).bottom),
        child: SingleChildScrollView(child: body(ctx)),
      ),
    );
  }
  return showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.paper,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(36),
          child: body(ctx),
        ),
      ),
    ),
  );
}
