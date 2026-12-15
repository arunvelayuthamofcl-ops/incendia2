// Recommends a programme from three answers. Fees come from data/site.ts.
import { plans } from '../data/site';

export interface Answers {
  grade: string;
  board: string;
  goal: string; // 'marks' | 'skills' | 'career' | 'all'
}

export interface Recommendation {
  name: string;
  why: string;
  price: string;
  per: string;
}

const plan = (id: string) => plans.find((p) => p.id === id)!;
const fromPlan = (id: string, why: string): Recommendation => {
  const p = plan(id);
  return { name: p.name, why, price: p.price, per: `for ${p.duration}` };
};

export function recommend(a: Answers): Recommendation | null {
  if (!a.grade || !a.board || !a.goal) return null;
  const senior = a.grade === 'Grade 11' || a.grade === 'Grade 12';

  switch (a.goal) {
    case 'skills':
      return fromPlan('life-skills', 'Hands-on weekend modules in money, communication, well-being and more.');
    case 'career':
      return {
        name: 'Career Guidance',
        why: senior
          ? 'Courses after Grade 12, entrance exams and college choices — mapped out together.'
          : 'Choosing the right stream after Grade 10, based on interests and strengths.',
        price: 'Ask us',
        per: 'We’ll share options on WhatsApp',
      };
    case 'all':
      return fromPlan('full', `${a.board} academics plus life skills, with monthly parent updates.`);
    case 'marks':
    default:
      if (a.board === 'IB') {
        return fromPlan('ib', 'Subject coaching with IA and Extended Essay support.');
      }
      if (a.board === 'State Board') {
        return {
          name: 'Board Prep (State Board)',
          why: 'Demonstration-led classes, weekly tests and doubt-clearing for your board.',
          price: 'Ask us',
          per: 'Fees for State boards on request',
        };
      }
      return fromPlan('board-prep', `Demonstration-led ${a.board} classes, weekly tests and doubt-clearing.`);
  }
}
