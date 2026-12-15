import 'package:flutter/material.dart';

import '../components/ui.dart';

/// Copy shared by several pages, kept in one place so it stays consistent.

const lifeSkills = <PosterData>[
  PosterData(
    icon: Icons.savings_rounded,
    title: 'Financial Literacy',
    body: 'Budgeting, saving, digital payments (UPI, wallets), understanding banks and avoiding scams.',
    colors: [Color(0xFF0F766E), Color(0xFF134E4A)],
    tag: 'Money',
  ),
  PosterData(
    icon: Icons.shield_rounded,
    title: 'Digital Citizenship',
    body: 'Cyberbullying, privacy settings, fake news, screen-time balance and your digital footprint.',
    colors: [Color(0xFF1D4ED8), Color(0xFF1E1B4B)],
    tag: 'Internet safety',
  ),
  PosterData(
    icon: Icons.mic_rounded,
    title: 'Public Speaking',
    body: 'Storytelling, debates, presentations, body language and active listening.',
    colors: [Color(0xFFDC2626), Color(0xFF450A0A)],
    tag: 'Communication',
  ),
  PosterData(
    icon: Icons.timer_rounded,
    title: 'Time & Study Skills',
    body: 'Prioritising tasks, planners, the Pomodoro technique and beating distractions.',
    colors: [Color(0xFFEA580C), Color(0xFF431407)],
    tag: 'Productivity',
  ),
  PosterData(
    icon: Icons.explore_rounded,
    title: 'Leadership & Teamwork',
    body: 'Group roles, collaboration, leading projects and resolving conflicts.',
    colors: [Color(0xFF7C3AED), Color(0xFF2E1065)],
    tag: 'Leadership',
  ),
  PosterData(
    icon: Icons.favorite_rounded,
    title: 'Emotional Intelligence',
    body: 'Identifying feelings, managing emotions, self-awareness and empathy exercises.',
    colors: [Color(0xFFDB2777), Color(0xFF500724)],
    tag: 'EQ',
  ),
  PosterData(
    icon: Icons.balance_rounded,
    title: 'Legal & Civic Awareness',
    body: 'Student rights, voting basics, equality, safety laws, RTI and digital consent.',
    colors: [Color(0xFF475569), Color(0xFF0F172A)],
    tag: 'Citizenship',
  ),
  PosterData(
    icon: Icons.track_changes_rounded,
    title: 'Goal Setting',
    body: 'SMART goals, vision boards, intrinsic vs extrinsic motivation and habit loops.',
    colors: [Color(0xFFCA8A04), Color(0xFF422006)],
    tag: 'Motivation',
  ),
  PosterData(
    icon: Icons.healing_rounded,
    title: 'First Aid & Safety',
    body: 'CPR basics, handling minor injuries, emergency contacts and street safety.',
    colors: [Color(0xFFB91C1C), Color(0xFF1F2937)],
    tag: 'Safety',
  ),
  PosterData(
    icon: Icons.self_improvement_rounded,
    title: 'Mindfulness',
    body: 'Meditation, stress management, gratitude journaling and self-reflection.',
    colors: [Color(0xFF0891B2), Color(0xFF083344)],
    tag: 'Well-being',
  ),
  PosterData(
    icon: Icons.restaurant_rounded,
    title: 'Nutrition & Fireless Cooking',
    body: 'Healthy eating habits, decoding food labels and simple no-flame recipes.',
    colors: [Color(0xFF16A34A), Color(0xFF052E16)],
    tag: 'Health',
  ),
  PosterData(
    icon: Icons.rocket_launch_rounded,
    title: 'Career Readiness',
    body: 'Career exploration, 21st-century jobs, freelancing basics and resume writing.',
    colors: [Color(0xFF4F46E5), Color(0xFF1E1B4B)],
    tag: 'Future',
  ),
];

class Board {
  final IconData icon;
  final String name;
  final String summary;
  final List<String> highlights;
  const Board(this.icon, this.name, this.summary, this.highlights);
}

const boards = <Board>[
  Board(
    Icons.menu_book_rounded,
    'CBSE',
    'A national board that builds analytical thinking, structured learning and a strong foundation for competitive exams like JEE and NEET.',
    ['Analytical focus', 'NCERT-aligned', 'JEE / NEET foundation'],
  ),
  Board(
    Icons.auto_stories_rounded,
    'ICSE',
    'A comprehensive syllabus balancing sciences, mathematics, humanities and languages, with special focus on English and creative expression.',
    ['Strong English', 'Balanced curriculum', 'Project work'],
  ),
  Board(
    Icons.public_rounded,
    'IB',
    'Global citizenship, critical thinking and interdisciplinary inquiry, with internal assessments and extended essays.',
    ['Global perspective', 'IA & EE support', 'Inquiry-led'],
  ),
  Board(
    Icons.account_balance_rounded,
    'State Boards',
    'Regionally relevant curricula covering all core subjects, made accessible and practical for every student.',
    ['Regional relevance', 'Core subjects', 'Exam practice'],
  ),
];

class Faq {
  final String q;
  final String a;
  const Faq(this.q, this.a);
}

const faqs = <Faq>[
  Faq('Who can apply?',
      'Students in Grades 9–12 from CBSE, ICSE, IB and State boards.'),
  Faq('Are classes online or offline?',
      'We offer blended learning: live sessions plus in-person classes and mentorship at our Indiranagar centre.'),
  Faq('How are the fees structured?',
      'Fees depend on the track and duration. See the Fees page for the current list, or message us for a personalised breakdown.'),
  Faq('Do you offer a trial class?',
      'Yes. Book a free demo class and we’ll set up a trial session or a centre visit.'),
  Faq('How big are the batches?',
      'Batches are kept small so every student gets personal attention.'),
  Faq('How will I know how my child is doing?',
      'We run weekly tests and monthly assessments, and share regular progress updates and parent–teacher meetings.'),
];
