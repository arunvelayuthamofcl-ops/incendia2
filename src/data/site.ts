// Everything the site says lives here. Edit text, fees and modules in this
// file; the pages pick the changes up automatically.

export const site = {
  name: 'Incendia',
  url: 'https://incendia.in',
  tagline: 'Tuition that shows, not just tells.',
  description:
    'Demonstration-led tuition for Grades 9–12 (CBSE, ICSE, IB, State) in Indiranagar, Bengaluru — plus life skills and career guidance. Book a free demo class.',
  whatsapp: '916361596877',
  phoneDisplay: '+91 63615 96877',
  phoneHref: 'tel:+916361596877',
  area: 'Indiranagar, Bengaluru',
  mapsUrl: 'https://maps.app.goo.gl/m6bMEkJgmfFU8QcBA',
  since: 2020,
  /** Google Analytics 4 measurement ID (looks like G-XXXXXXX). Leave empty for none. */
  ga4: '',
};

export const nav = [
  { label: 'Academics', href: '/academics' },
  { label: 'Life Skills', href: '/life-skills' },
  { label: 'Career Guidance', href: '/career-guidance' },
  { label: 'Admissions & Fees', href: '/admissions' },
  { label: 'About', href: '/about' },
  { label: 'Contact', href: '/contact' },
];

export const grades = ['Grade 9', 'Grade 10', 'Grade 11', 'Grade 12'];
export const boards = ['CBSE', 'ICSE', 'IB', 'State Board'];

/** The three things Incendia does. */
export const programmes = [
  {
    id: 'academics',
    icon: 'flask-conical',
    name: 'Academics',
    pitch: 'Board coaching taught through live, practical demonstrations.',
    points: [
      'Grades 9–12 · CBSE, ICSE, IB, State',
      'Maths and Sciences, and more',
      'Weekday batches · weekly tests',
    ],
    price: 'From ₹18,000 for 3 months',
    href: '/academics',
    accent: 'blue',
  },
  {
    id: 'life-skills',
    icon: 'sprout',
    name: 'Life Skills',
    pitch: '12 hands-on modules on money, communication, well-being and more.',
    points: [
      'Grades 9–12 · any board',
      'Practical, activity-based sessions',
      'Weekend batches',
    ],
    price: '₹9,500 for 6 weeks',
    href: '/life-skills',
    accent: 'green',
  },
  {
    id: 'career',
    icon: 'compass',
    name: 'Career Guidance',
    pitch: 'Clarity on streams, courses, colleges and entrance exams.',
    points: [
      'Stream choice after Grade 10',
      'Courses and exams after Grade 12',
      'For students, with parents welcome',
    ],
    price: 'Ask us for details',
    href: '/career-guidance',
    accent: 'violet',
  },
] as const;

/**
 * Fee plans, as published on the previous site. `approx` breaks the fee
 * down the way parents compare tuition; `who` and `interest` feed the
 * plan's details panel and the demo form.
 */
export const plans = [
  {
    id: 'board-prep',
    name: 'Board Prep',
    for: 'CBSE / ICSE',
    price: '₹18,000',
    duration: '3 months',
    approx: 'About ₹6,000 a month',
    who: 'CBSE and ICSE students in Grades 9–12 who want strong board marks and a real understanding of Maths and Science.',
    interest: 'Academics',
    includes: ['Demonstration-led classes', 'Weekly tests', 'Doubt-clearing'],
  },
  {
    id: 'ib',
    name: 'IB Support',
    for: 'IB',
    price: '₹24,000',
    duration: '3 months',
    approx: 'About ₹8,000 a month',
    who: 'IB students who need subject coaching plus guidance on Internal Assessments and the Extended Essay.',
    interest: 'Academics',
    includes: ['Subject coaching', 'IA & Extended Essay support', 'Weekly tests'],
  },
  {
    id: 'life-skills',
    name: 'Life Skills + Entrepreneurship',
    for: 'Any board',
    price: '₹9,500',
    duration: '6 weeks',
    approx: 'About ₹1,600 a week',
    who: 'Students from any board who want practical skills: money, communication, well-being and more.',
    interest: 'Life Skills',
    includes: ['Hands-on weekend modules', 'Real-world projects', 'Small groups'],
  },
  {
    id: 'full',
    name: 'Full Pathway',
    for: 'Academics + Life Skills',
    price: '₹42,000',
    duration: '6 months',
    approx: 'About ₹7,000 a month',
    who: 'Families who want board coaching and life skills together, with monthly updates on progress.',
    interest: 'Academics',
    includes: ['Everything in Board Prep', 'Life-skills modules', 'Monthly parent updates'],
    featured: true,
  },
];

/**
 * How a demonstration-led class runs. The examples show the teaching
 * style; replace them with real lessons from your classes.
 */
export const method = [
  { step: 'See it', text: 'Every new concept starts with a live demonstration or experiment.' },
  { step: 'Understand it', text: 'We unpack why it happened, then connect it to the textbook.' },
  { step: 'Practise it', text: 'Board-style problems, assignments and weekly tests.' },
  { step: 'Apply it', text: 'Students explain it back and use it in a new situation.' },
];

export const demoExamples = [
  {
    subject: 'Physics',
    icon: 'zap',
    title: 'Watch light bend',
    clip: 'demo-light',
    text: 'A beam through a glass of water — before anyone writes Snell’s law.',
  },
  {
    subject: 'Chemistry',
    icon: 'test-tube',
    title: 'See an indicator change',
    clip: 'demo-indicator',
    text: 'Colour changes in real solutions — before balancing acid–base equations.',
  },
  {
    subject: 'Maths',
    icon: 'chart-spline',
    title: 'Will the six clear the rope?',
    clip: 'demo-six',
    text: 'Pause a real cricket shot, plot the ball’s path — then let a quadratic predict where it lands.',
  },
];

export const boardDetails = [
  {
    id: 'cbse',
    name: 'CBSE',
    icon: 'book-open',
    text: 'Analytical thinking, NCERT-aligned learning and a strong foundation for JEE and NEET.',
    tags: ['NCERT-aligned', 'JEE / NEET foundation'],
  },
  {
    id: 'icse',
    name: 'ICSE',
    icon: 'book-marked',
    text: 'A broad syllabus across sciences, maths, humanities and languages, with a strong focus on English.',
    tags: ['Strong English', 'Project work'],
  },
  {
    id: 'ib',
    name: 'IB',
    icon: 'globe',
    text: 'Inquiry-led learning with support for internal assessments and the Extended Essay.',
    tags: ['IA & EE support', 'Inquiry-led'],
  },
  {
    id: 'state',
    name: 'State Boards',
    icon: 'landmark',
    text: 'Regionally relevant teaching across all core subjects, with plenty of exam practice.',
    tags: ['Core subjects', 'Exam practice'],
  },
];

export const lifeSkills = [
  { id: 'money', icon: 'piggy-bank', title: 'Financial Literacy', tag: 'Money', color: 'teal',
    topics: ['Budgeting and saving', 'Digital payments (UPI, wallets)', 'How banks work', 'Spotting and avoiding scams'] },
  { id: 'digital', icon: 'shield-check', title: 'Digital Citizenship', tag: 'Internet safety', color: 'blue',
    topics: ['Cyberbullying', 'Privacy settings', 'Spotting fake news', 'Screen-time balance', 'Your digital footprint'] },
  { id: 'speaking', icon: 'mic', title: 'Public Speaking', tag: 'Communication', color: 'red',
    topics: ['Storytelling', 'Debates', 'Presentations', 'Body language', 'Active listening'] },
  { id: 'study', icon: 'timer', title: 'Time & Study Skills', tag: 'Productivity', color: 'orange',
    topics: ['Prioritising tasks', 'Using planners', 'The Pomodoro technique', 'Beating distractions'] },
  { id: 'leadership', icon: 'users', title: 'Leadership & Teamwork', tag: 'Leadership', color: 'violet',
    topics: ['Group roles', 'Collaboration', 'Leading projects', 'Resolving conflicts'] },
  { id: 'eq', icon: 'heart', title: 'Emotional Intelligence', tag: 'EQ', color: 'pink',
    topics: ['Identifying feelings', 'Managing emotions', 'Self-awareness', 'Empathy exercises'] },
  { id: 'civic', icon: 'scale', title: 'Legal & Civic Awareness', tag: 'Citizenship', color: 'slate',
    topics: ['Student rights', 'Voting basics', 'Equality', 'Safety laws', 'RTI and digital consent'] },
  { id: 'goals', icon: 'target', title: 'Goal Setting', tag: 'Motivation', color: 'amber',
    topics: ['SMART goals', 'Vision boards', 'Intrinsic vs extrinsic motivation', 'Habit loops'] },
  { id: 'first-aid', icon: 'heart-pulse', title: 'First Aid & Safety', tag: 'Safety', color: 'red',
    topics: ['CPR basics', 'Handling minor injuries', 'Emergency contacts', 'Street safety'] },
  { id: 'mindfulness', icon: 'flower-2', title: 'Mindfulness', tag: 'Well-being', color: 'cyan',
    topics: ['Meditation', 'Stress management', 'Gratitude journaling', 'Self-reflection'] },
  { id: 'nutrition', icon: 'salad', title: 'Nutrition & Fireless Cooking', tag: 'Health', color: 'green',
    topics: ['Healthy eating habits', 'Reading food labels', 'Simple no-flame recipes'] },
  { id: 'career-ready', icon: 'rocket', title: 'Career Readiness', tag: 'Future', color: 'indigo',
    topics: ['Exploring careers', '21st-century jobs', 'Freelancing basics', 'Writing a resume'] },
];

export const careerTopics = [
  {
    icon: 'git-fork',
    title: 'Choosing a stream after Grade 10',
    text: 'Science, Commerce or Humanities — matched to your child’s interests and strengths, not peer pressure.',
  },
  {
    icon: 'graduation-cap',
    title: 'Courses after Grade 12',
    text: 'Engineering, medicine, design, law, commerce, liberal arts and newer fields — what each involves and where it leads.',
  },
  {
    icon: 'clipboard-list',
    title: 'Entrance exams',
    text: 'Which exams lead where — JEE, NEET, CUET, CLAT, design entrances and more — and when to start preparing.',
  },
  {
    icon: 'file-user',
    title: 'Profile and applications',
    text: 'Projects, activities and a first resume — what colleges actually look for.',
  },
];

export const week = [
  { when: 'Weekday batches', what: 'Academics', detail: 'Demonstration-led lessons, practice and doubt-clearing', tag: 'Academics', color: 'blue' },
  { when: 'Every week', what: 'Test', detail: 'A short test to check what stuck', tag: 'Academics', color: 'blue' },
  { when: 'Weekends', what: 'Life skills', detail: 'One hands-on module at a time', tag: 'Life Skills', color: 'green' },
  { when: 'Through the year', what: 'Career guidance', detail: 'Streams, courses and exams, at the right time for each grade', tag: 'Career', color: 'violet' },
  { when: 'Every month', what: 'Parent update', detail: 'Assessment results and a progress conversation', tag: 'Parents', color: 'orange' },
];

export const faqs = [
  { q: 'What is a demonstration-led class?',
    a: 'Instead of starting with definitions on a board, we start by showing the idea — an experiment, a model or a real-world example. Students see it happen, then we connect it to the textbook and practise board-style questions.' },
  { q: 'Who can join?',
    a: 'Students in Grades 9–12 from CBSE, ICSE, IB and State boards. Life skills and career guidance are open to every board.' },
  { q: 'Is the demo class really free?',
    a: 'Yes. Book a free demo class, sit in on a session and meet the mentors. There is no commitment.' },
  { q: 'Are classes online or offline?',
    a: 'Classes are held at our Indiranagar centre, with live online sessions available. Ask us which works best for your child.' },
  { q: 'How big are the batches?',
    a: 'Batches are kept small so every student gets personal attention.' },
  { q: 'How will I know how my child is doing?',
    a: 'Weekly tests, monthly assessments and regular parent updates and meetings.' },
  { q: 'How do fees work?',
    a: 'Fees depend on the programme and duration — see Admissions & Fees. Message us for a breakdown for your child.' },
];

export const values = [
  { title: 'Every student is seen.', text: 'Small batches mean no one hides at the back. Mentors know each student’s strengths, gaps and goals.' },
  { title: 'Every question matters.', text: 'Asking “why” is encouraged, never judged. Curiosity is where understanding begins.' },
  { title: 'Show, don’t just tell.', text: 'Students remember what they see and do. Demonstrations come first; formulas follow.' },
  { title: 'Marks open doors. Mindset shapes destinies.', text: 'We care about results, and about the person who earns them.' },
];

export const team = [
  { name: 'Isha A.', role: 'Founder & Academic Lead', bio: 'Drives curriculum design across CBSE, ICSE and IB with a focus on clarity and rigour.' },
  { name: 'Arjun M.', role: 'Life Skills & Entrepreneurship Coach', bio: 'Guides students on communication, critical thinking and building real-world projects.' },
  { name: 'Priya S.', role: 'Student Success Mentor', bio: 'Partners with families to personalise learning plans and track progress.' },
];
