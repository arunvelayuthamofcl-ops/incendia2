// Site-wide behaviour: demo form, dialogs, rails and scroll reveals.
import { buildMessage, openWhatsApp } from './whatsapp';

const WHATSAPP = document.documentElement.dataset.whatsapp ?? '';

// ---------- Dialogs ----------
function openDialog(dialog: HTMLDialogElement) {
  if (!dialog.open) dialog.showModal();
}

document.querySelectorAll<HTMLDialogElement>('dialog').forEach((dialog) => {
  dialog.querySelectorAll('[data-close]').forEach((b) =>
    b.addEventListener('click', () => dialog.close()),
  );
  // Click on the backdrop closes the dialog.
  dialog.addEventListener('click', (e) => {
    if (e.target === dialog) dialog.close();
  });
});

document.addEventListener('click', (e) => {
  const trigger = (e.target as HTMLElement).closest<HTMLElement>('[data-open-dialog]');
  if (!trigger) return;
  const dialog = document.getElementById(trigger.dataset.openDialog!) as HTMLDialogElement | null;
  if (dialog) {
    e.preventDefault();
    openDialog(dialog);
  }
});

// ---------- Demo form ----------
const demoDialog = document.getElementById('demo-dialog') as HTMLDialogElement | null;

/** Any element with data-demo opens the demo form; its value pre-ticks an interest. */
document.addEventListener('click', (e) => {
  const trigger = (e.target as HTMLElement).closest<HTMLElement>('[data-demo]');
  if (!trigger || !demoDialog) return;
  e.preventDefault();
  const form = demoDialog.querySelector<HTMLFormElement>('form')!;
  // Start fresh each time, ticking only the programme the button was for.
  const interest = trigger.dataset.demo;
  form.querySelectorAll<HTMLInputElement>('input[name="interest"]').forEach((c) => {
    c.checked = !!interest && c.value === interest;
  });
  form.querySelector<HTMLElement>('[data-sent]')?.setAttribute('hidden', '');
  (form.elements.namedItem('note') as HTMLInputElement).value = trigger.dataset.demoNote ?? '';
  // Close any other open dialog (e.g. a module's details) first.
  document.querySelectorAll<HTMLDialogElement>('dialog[open]').forEach((d) => d !== demoDialog && d.close());
  openDialog(demoDialog);
  form.querySelector<HTMLInputElement>('input[name="student"]')?.focus();
});

function showError(form: HTMLFormElement, name: string, show: boolean) {
  const err = form.querySelector<HTMLElement>(`[data-error-for="${name}"]`);
  const field = form.elements.namedItem(name) as HTMLInputElement | null;
  if (err) err.hidden = !show;
  field?.setAttribute('aria-invalid', String(show));
}

document.querySelectorAll<HTMLFormElement>('form[data-demo-form]').forEach((form) => {
  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const data = new FormData(form);
    const student = String(data.get('student') ?? '').trim();
    const grade = String(data.get('grade') ?? '');
    showError(form, 'student', !student);
    showError(form, 'grade', !grade);
    if (!student) return (form.elements.namedItem('student') as HTMLElement).focus();
    if (!grade) return (form.elements.namedItem('grade') as HTMLElement).focus();

    const message = buildMessage("Hi Incendia! I'd like to book a free demo class.", {
      Student: student,
      Grade: grade,
      Board: String(data.get('board') ?? ''),
      'Interested in': data.getAll('interest').join(', '),
      About: String(data.get('note') ?? ''),
    });
    openWhatsApp(WHATSAPP, message);
    form.querySelector<HTMLElement>('[data-sent]')?.removeAttribute('hidden');
  });
  form.addEventListener('input', (e) => {
    const name = (e.target as HTMLInputElement).name;
    if (name === 'student' || name === 'grade') showError(form, name, false);
  });
});

// ---------- WhatsApp buttons with a prepared message ----------
document.addEventListener('click', (e) => {
  const el = (e.target as HTMLElement).closest<HTMLElement>('[data-whatsapp-message]');
  if (!el) return;
  e.preventDefault();
  openWhatsApp(WHATSAPP, el.dataset.whatsappMessage!);
});

// ---------- Rails ----------
document.querySelectorAll<HTMLElement>('[data-rail]').forEach((root) => {
  const track = root.querySelector<HTMLElement>('.rail');
  if (!track) return; // grid layout has no scrolling track
  const prev = root.querySelector<HTMLButtonElement>('[data-rail-prev]');
  const next = root.querySelector<HTMLButtonElement>('[data-rail-next]');
  const update = () => {
    if (prev) prev.disabled = track.scrollLeft <= 4;
    if (next) next.disabled = track.scrollLeft + track.clientWidth >= track.scrollWidth - 4;
  };
  const by = () => track.clientWidth * 0.8;
  prev?.addEventListener('click', () => track.scrollBy({ left: -by(), behavior: 'smooth' }));
  next?.addEventListener('click', () => track.scrollBy({ left: by(), behavior: 'smooth' }));
  track.addEventListener('scroll', update, { passive: true });
  update();
});

// ---------- Reveal on scroll ----------
const io = 'IntersectionObserver' in window
  ? new IntersectionObserver((entries) => {
      entries.forEach((en) => {
        if (en.isIntersecting) {
          en.target.classList.add('is-in');
          io?.unobserve(en.target);
        }
      });
    }, { rootMargin: '0px 0px -8% 0px' })
  : null;
document.querySelectorAll('.reveal').forEach((el) => (io ? io.observe(el) : el.classList.add('is-in')));
