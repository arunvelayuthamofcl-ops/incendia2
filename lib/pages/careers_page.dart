import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../theme/app_theme.dart';
import '../utils/whatsapp.dart';

class CareersPage extends StatelessWidget {
  const CareersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    return SiteScaffold(
      children: [
        const PageHero(
          eyebrow: 'Careers',
          title: 'Teach. Ignite. Transform.',
          lead: 'At Incendia, we believe great teachers don’t just teach — they '
              'ignite, mentor and transform.',
        ),
        Section(
          child: Reveal(
            child: ResponsiveGrid(
              children: const [
                NotionCard(icon: Icons.local_fire_department_rounded, title: 'Purpose-driven',
                    body: 'Make a real impact on students’ lives, not just their marks.'),
                NotionCard(icon: Icons.lightbulb_rounded, title: 'Innovation',
                    body: 'Use modern, interactive teaching methods.'),
                NotionCard(icon: Icons.trending_up_rounded, title: 'Growth',
                    body: 'Continuous learning opportunities for our educators.'),
              ],
            ),
          ),
        ),
        Section(
          background: AppColors.paperSoft,
          maxWidth: 860,
          child: Reveal(
            child: Column(
              children: [
                const SectionHeader(
                  eyebrow: 'Apply',
                  title: 'We’d love to meet you.',
                  lead: 'Submit the form and WhatsApp will open with your application ready to send.',
                  center: true,
                ),
                SizedBox(height: mobile ? 32 : 48),
                Container(
                  padding: EdgeInsets.all(mobile ? 22 : 40),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: const _ApplicationForm(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ApplicationForm extends StatefulWidget {
  const _ApplicationForm();

  @override
  State<_ApplicationForm> createState() => _ApplicationFormState();
}

class _ApplicationFormState extends State<_ApplicationForm> {
  static const _subjects = ['Maths', 'Physics', 'Chemistry', 'Biology', 'Hindi', 'Kannada', 'Others'];
  static const _grades = ['Grade 9', 'Grade 10', 'Grade 11', 'Grade 12'];
  static const _boards = ['CBSE', 'ICSE', 'IB', 'State Board', 'Others'];
  static const _availability = ['Yes', 'No', 'Maybe'];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _experience = TextEditingController();
  final _qualification = TextEditingController();
  final _notes = TextEditingController();
  final Set<String> _selSubjects = {};
  final Set<String> _selGrades = {};
  final Set<String> _selBoards = {};
  String? _offline;
  bool _showChipErrors = false;
  bool _sending = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _experience, _qualification, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  bool get _chipsValid =>
      _selSubjects.isNotEmpty &&
      _selGrades.isNotEmpty &&
      _selBoards.isNotEmpty &&
      _offline != null;

  Future<void> _submit() async {
    final fieldsValid = _formKey.currentState!.validate();
    setState(() => _showChipErrors = true);
    if (!fieldsValid || !_chipsValid) return;

    setState(() => _sending = true);
    final message = buildWhatsAppMessage(
      "Hi Incendia! I'd like to apply for a teaching role.",
      {
        'Name': _name.text,
        'Mobile': _phone.text,
        'Email': _email.text,
        'Subjects': _selSubjects.join(', '),
        'Grades': _selGrades.join(', '),
        'Boards': _selBoards.join(', '),
        'Experience': _experience.text,
        'Qualification': _qualification.text,
        'Can teach offline at Indiranagar (Mon–Fri, 6–9 PM)': _offline ?? '',
        'About me': _notes.text,
      },
    );
    final opened = await openWhatsApp(context, message);
    if (!mounted) return;
    setState(() => _sending = false);
    if (opened) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('WhatsApp opened with your application — press send to submit.'),
        ),
      );
    }
  }

  Widget _chips(String label, List<String> options, Set<String> selected) {
    final error = _showChipErrors && selected.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label(size: 14)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in options)
              FilterChip(
                label: Text(o),
                selected: selected.contains(o),
                showCheckmark: false,
                onSelected: (on) =>
                    setState(() => on ? selected.add(o) : selected.remove(o)),
              ),
          ],
        ),
        if (error)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Please select at least one option',
                style: AppText.body(color: AppColors.spark, size: 13)),
          ),
        const SizedBox(height: 22),
      ],
    );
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
          Text('About you', style: AppText.title(size: 20)),
          const SizedBox(height: 18),
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Full name *'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          pair(
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'Mobile number *', prefixText: '+91 '),
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]'))],
              validator: (v) {
                final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (d.isEmpty) return 'Required';
                return d.length < 10 || d.length > 12 ? 'Enter a valid mobile number' : null;
              },
            ),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email *'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
                    ? null
                    : 'Enter a valid email';
              },
            ),
          ),
          const SizedBox(height: 32),
          Text('What you teach', style: AppText.title(size: 20)),
          const SizedBox(height: 18),
          _chips('Subjects you can teach *', _subjects, _selSubjects),
          _chips('Grades you’re comfortable teaching *', _grades, _selGrades),
          _chips('Boards you’ve taught *', _boards, _selBoards),
          pair(
            TextFormField(
              controller: _experience,
              decoration: const InputDecoration(
                labelText: 'Teaching experience *',
                hintText: 'e.g. 2 years, Fresher',
              ),
              validator: _required,
            ),
            TextFormField(
              controller: _qualification,
              decoration: const InputDecoration(
                labelText: 'Qualification *',
                hintText: 'e.g. MSc Physics, B.Ed.',
              ),
              validator: _required,
            ),
          ),
          const SizedBox(height: 22),
          Text('Comfortable teaching offline at Indiranagar (Mon–Fri, 6–9 PM)? *',
              style: AppText.label(size: 14)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final a in _availability)
                ChoiceChip(
                  label: Text(a),
                  selected: _offline == a,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _offline = a),
                ),
            ],
          ),
          if (_showChipErrors && _offline == null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Please select an option',
                  style: AppText.body(color: AppColors.spark, size: 13)),
            ),
          const SizedBox(height: 22),
          TextFormField(
            controller: _notes,
            decoration: const InputDecoration(
              labelText: 'Anything else? (teaching philosophy, special skills…)',
              alignLabelWithHint: true,
            ),
            maxLines: 4,
          ),
          const SizedBox(height: 26),
          PillButton(
            label: _sending ? 'Opening WhatsApp…' : 'Send application on WhatsApp',
            icon: Icons.chat_rounded,
            style: PillStyle.whatsapp,
            large: true,
            expand: mobile,
            onPressed: _sending ? null : _submit,
          ),
          const SizedBox(height: 12),
          Text(
            'You can attach your CV in the WhatsApp chat after sending.',
            style: AppText.body(size: 13),
          ),
        ],
      ),
    );
  }
}
