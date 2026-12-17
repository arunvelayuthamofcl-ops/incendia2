// Site-wide behaviour: demo form, dialogs, rails and scroll reveals.
import { buildMessage, openWhatsApp } from './whatsapp';
import { sourceOf, track, withRef } from './analytics';

const WHATSAPP = document.documentElement.dataset.whatsapp ?? '';

// ---------- Dialogs ----------
const wide = window.matchMedia('(min-width: 900px)');
let returnFocus: HTMLElement | null = null;

// Module and plan panels are "peeks": side panels on wide screens.
const isSidePeek = (d: HTMLDialogElement) => d.classList.contains('peek') && wide.matches;

function openDialog(dialog: HTMLDialogElement, from?: HTMLElement | null) {
  if (from) returnFocus = from;
  // Only one panel at a time.
  document.querySelectorAll<HTMLDialogElement>('dialog.peek[open]').forEach((d) => d !== dialog && d.close());
  if (dialog.open) return;
  if (isSidePeek(dialog)) {
    // Notion-style side peek: non-modal, so the cards stay usable.
    dialog.classList.add('is-side');
    dialog.show();
    dialog.querySelector<HTMLElement>('.dialog__title')?.focus({ preventScroll: true });
  } else {
    dialog.classList.remove('is-side');
    dialog.showModal();
  }
}

document.querySelectorAll<HTMLDialogElement>('dialog').forEach((dialog) => {
  dialog.querySelectorAll('[data-close]').forEach((b) =>
    b.addEventListener('click', () => dialog.close()),
  );
  // Click on the backdrop closes a modal dialog.
  dialog.addEventListener('click', (e) => {
    if (e.target === dialog && !dialog.classList.contains('is-side')) dialog.close();
  });
  dialog.addEventListener('close', () => {
    // Give focus back to whatever opened it, unless another dialog took over.
    if (!document.querySelector('dialog[open]') && returnFocus?.isConnected) returnFocus.focus({ preventScroll: true });
  });
});

// Side peek: Escape and clicks elsewhere close it (modal dialogs do this natively).
document.addEventListener('keydown', (e) => {
  if (e.key !== 'Escape') return;
  document.querySelectorAll<HTMLDialogElement>('dialog.is-side[open]').forEach((d) => d.close());
});
document.addEventListener('click', (e) => {
  const t = e.target as HTMLElement;
  if (t.closest('dialog, [data-open-dialog], [data-demo]')) return;
  document.querySelectorAll<HTMLDialogElement>('dialog.is-side[open]').forEach((d) => d.close());
});

document.addEventListener('click', (e) => {
  const trigger = (e.target as HTMLElement).closest<HTMLElement>('[data-open-dialog]');
  if (!trigger) return;
  const dialog = document.getElementById(trigger.dataset.openDialog!) as HTMLDialogElement | null;
  if (dialog) {
    e.preventDefault();
    openDialog(dialog, trigger);
    track('details_open', { panel: dialog.id });
  }
});

// Previous / next inside a panel: moves between panels of the same group
// (the 12 modules, or the fee plans on the page).
document.addEventListener('click', (e) => {
  const btn = (e.target as HTMLElement).closest<HTMLElement>('[data-peek]');
  if (!btn) return;
  const current = btn.closest('dialog') as HTMLDialogElement;
  const group = [...document.querySelectorAll<HTMLDialogElement>(`dialog.peek[data-group="${current.dataset.group}"]`)];
  const i = group.indexOf(current);
  const next = group[(i + (btn.dataset.peek === 'next' ? 1 : -1) + group.length) % group.length];
  const keepModal = current.open && !current.classList.contains('is-side');
  current.close();
  if (keepModal) { next.classList.remove('is-side'); next.showModal(); } else openDialog(next);
  // Keep the matching card in view behind the panel.
  document.querySelector(`[data-open-dialog="${next.id}"]`)?.closest('.tile, .card')?.scrollIntoView({ block: 'nearest', inline: 'nearest', behavior: 'smooth' });
});

// ---------- Netflix hover preview ----------
// Rest on a card for a moment and it grows into a preview. Once one is open,
// moving to a neighbour switches almost instantly, as on Netflix.
const finePointer = window.matchMedia('(hover: hover) and (pointer: fine)');
const reduced = window.matchMedia('(prefers-reduced-motion: reduce)');
document.querySelectorAll<HTMLElement>('[data-rail]').forEach((root) => {
  const tiles = [...root.querySelectorAll<HTMLElement>('[data-tile]')];
  const track = root.querySelector<HTMLElement>('.rail');
  let timer = 0;
  let active: HTMLElement | null = null;

  const clear = () => {
    tiles.forEach((t) => t.classList.remove('is-peek', 'is-before', 'is-after'));
    active = null;
  };
  const peek = (tile: HTMLElement) => {
    clear();
    active = tile;
    const scale = 1.16;
    const r = tile.getBoundingClientRect();
    const grow = (r.width * (scale - 1)) / 2;
    let origin = 'center';
    if (track) {
      const box = track.getBoundingClientRect();
      const pad = parseFloat(getComputedStyle(track).paddingLeft) || 0;
      if (r.left - grow < box.left + pad - 8) origin = 'left';
      else if (r.right + grow > box.right - pad + 8) origin = 'right';
      const before = origin === 'left' ? 0 : origin === 'right' ? grow * 2 : grow;
      const after = origin === 'right' ? 0 : origin === 'left' ? grow * 2 : grow;
      track.style.setProperty('--shift-before', `${before + 6}px`);
      track.style.setProperty('--shift-after', `${after + 6}px`);
      const i = tiles.indexOf(tile);
      tiles.forEach((t, j) => {
        if (j < i) t.classList.add('is-before');
        if (j > i) t.classList.add('is-after');
      });
    }
    tile.dataset.origin = origin;
    tile.classList.add('is-peek');
  };

  tiles.forEach((tile) => {
    tile.addEventListener('pointerenter', (e) => {
      if (e.pointerType !== 'mouse' || !finePointer.matches) return;
      window.clearTimeout(timer);
      timer = window.setTimeout(() => peek(tile), active ? 90 : reduced.matches ? 150 : 380);
    });
  });
  (track ?? root.querySelector('.tile-grid'))?.addEventListener('pointerleave', () => {
    window.clearTimeout(timer);
    clear();
  });
  track?.addEventListener('scroll', () => { window.clearTimeout(timer); clear(); }, { passive: true });
});

// ---------- Video preview cards (Netflix-style) ----------
// Rest the mouse on a card and it grows into a preview with its clip
// playing. The clip only downloads on first hover. With reduced motion the
// preview opens on its still image and the clip doesn't play. Clips start
// muted (browsers block sound that starts on its own); one tap on the sound
// button turns sound on for every preview on the page.
let soundOn = false;
const playClip = (video: HTMLVideoElement) => {
  video.muted = !soundOn;
  video.play().catch(() => { video.muted = true; video.play().catch(() => {}); });
};
document.querySelectorAll<HTMLElement>('[data-vcard]').forEach((card) => {
  const pop = card.querySelector<HTMLElement>('.vpop');
  const video = card.querySelector<HTMLVideoElement>('video');
  if (!pop || !video) return;
  let timer = 0;
  const open = () => {
    // Grow away from the edge of the row, so the preview stays on screen.
    const row = card.parentElement!.getBoundingClientRect();
    const r = card.getBoundingClientRect();
    card.dataset.origin = r.left - row.left < 8 ? 'left' : row.right - r.right < 8 ? 'right' : 'center';
    if (!video.src) video.src = video.dataset.src!;
    card.classList.add('is-pop');
    if (!reduced.matches) { video.currentTime = 0; playClip(video); }
    track('preview_play', { clip: video.dataset.src!.split('/').pop()! });
  };
  const close = () => {
    window.clearTimeout(timer);
    card.classList.remove('is-pop');
    video.pause();
  };
  card.addEventListener('pointerenter', (e) => {
    if (e.pointerType !== 'mouse' || !finePointer.matches) return;
    timer = window.setTimeout(open, reduced.matches ? 150 : 380);
  });
  card.addEventListener('pointerleave', close);
  card.querySelector<HTMLButtonElement>('[data-sound]')?.addEventListener('click', () => {
    soundOn = !soundOn;
    document.documentElement.classList.toggle('sound-on', soundOn);
    document.querySelectorAll<HTMLButtonElement>('[data-sound]').forEach((b) => {
      b.setAttribute('aria-pressed', String(soundOn));
      b.setAttribute('aria-label', soundOn ? 'Turn sound off' : 'Turn sound on');
    });
    if (soundOn) playClip(video); else video.muted = true;
    track('preview_sound', { on: soundOn ? 'yes' : 'no' });
  });
  // Clicking anywhere on the preview does what clicking the card does.
  pop.addEventListener('click', (e) => {
    if ((e.target as HTMLElement).closest('button')) return;
    card.querySelector<HTMLElement>('.card__stretch')?.click();
  });
});

// ---------- Demo form ----------
const demoDialog = document.getElementById('demo-dialog') as HTMLDialogElement | null;
let demoSource = '';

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
  demoSource = sourceOf(trigger);
  track('book_demo_open', { source: demoSource });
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
    // The pop-up form reports the button that opened it; the Contact page form reports itself.
    const source = form.closest('#demo-dialog') ? demoSource || sourceOf(form) : sourceOf(form);
    openWhatsApp(WHATSAPP, withRef(message, source));
    track('demo_form_sent', { source });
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
  const source = sourceOf(el);
  openWhatsApp(WHATSAPP, withRef(el.dataset.whatsappMessage!, source));
  track('whatsapp_click', { source });
});

// Plain WhatsApp links: add where they were tapped just before they open.
document.addEventListener('click', (e) => {
  const a = (e.target as HTMLElement).closest<HTMLAnchorElement>('a[href^="https://wa.me/"]');
  if (!a) return;
  const source = sourceOf(a);
  const url = new URL(a.href);
  const text = url.searchParams.get('text') ?? "Hi Incendia! I'd like to know more.";
  url.searchParams.set('text', withRef(text.replace(/\n\nRef: .*$/s, ''), source));
  a.href = url.href;
  track('whatsapp_click', { source });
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

// ---------- Class story (Apple-style pinned scroll) ----------
// The step whose top has passed a line on screen is the active one; the
// progress bar follows the scroll position, so scrolling back rewinds it.
document.querySelectorAll<HTMLElement>('[data-story]').forEach((story) => {
  const steps = [...story.querySelectorAll<HTMLElement>('[data-story-step]')];
  const bar = story.querySelector<HTMLElement>('.story__progress');
  story.classList.add('is-live');
  let ticking = false;
  const update = () => {
    ticking = false;
    const vh = window.innerHeight;
    // On phones the illustration covers the top of the screen, so read lower.
    const line = vh * (window.matchMedia('(max-width: 899px)').matches ? 0.72 : 0.55);
    let active = 1;
    steps.forEach((s, i) => { if (s.getBoundingClientRect().top < line) active = i + 1; });
    if (story.dataset.step !== String(active)) story.dataset.step = String(active);
    steps.forEach((s, i) => s.classList.toggle('is-active', i + 1 === active));
    const first = steps[0].getBoundingClientRect().top;
    const last = steps[steps.length - 1].getBoundingClientRect().top;
    const p = Math.min(1, Math.max(0, (line - first) / Math.max(1, last - first)));
    bar?.style.setProperty('--p', p.toFixed(3));
  };
  const onScroll = () => { if (!ticking) { ticking = true; requestAnimationFrame(update); } };
  window.addEventListener('scroll', onScroll, { passive: true });
  window.addEventListener('resize', onScroll);
  update();
});

// ---------- Programme sub-menu: highlight the section being read ----------
document.querySelectorAll<HTMLElement>('[data-subnav]').forEach((nav) => {
  const links = [...nav.querySelectorAll<HTMLAnchorElement>('.subnav__links a')];
  const sections = links.map((a) => document.querySelector<HTMLElement>(a.hash)).filter(Boolean) as HTMLElement[];
  let ticking = false;
  let last = -2;
  const update = () => {
    ticking = false;
    const line = nav.getBoundingClientRect().bottom + window.innerHeight * 0.25;
    let current = -1;
    sections.forEach((sec, i) => { if (sec.getBoundingClientRect().top <= line) current = i; });
    if (current === last) return;
    last = current;
    links.forEach((a, i) => {
      if (i === current) {
        a.setAttribute('aria-current', 'true');
        // On phones the links scroll sideways: keep the lit one in view.
        const bar = a.parentElement!;
        bar.scrollTo({ left: a.offsetLeft - bar.offsetLeft - 8, behavior: 'smooth' });
      } else a.removeAttribute('aria-current');
    });
  };
  window.addEventListener('scroll', () => { if (!ticking) { ticking = true; requestAnimationFrame(update); } }, { passive: true });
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
