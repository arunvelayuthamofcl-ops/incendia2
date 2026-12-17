// Which button brought each enquiry in.
// - Every WhatsApp message ends with a short "Ref:" line naming the page and
//   the spot it came from, so you can see it in the chat with no setup.
// - If a Google Analytics ID is set in data/site.ts, the same events are
//   sent there too (book_demo_open, demo_form_sent, whatsapp_click).

declare global {
  interface Window { gtag?: (...args: unknown[]) => void }
}

const PAGE = location.pathname.replace(/^\/|\/$/g, '') || 'home';

/** "admissions · fees", "home · bottom bar", "life-skills · plan-life-skills"… */
export function sourceOf(el: Element | null): string {
  const spot =
    el?.closest<HTMLElement>('dialog[id]')?.id ??
    el?.closest<HTMLElement>('[data-src]')?.dataset.src ??
    el?.closest<HTMLElement>('section[id]')?.id;
  return spot ? `${PAGE} · ${spot}` : PAGE;
}

export function withRef(message: string, source: string): string {
  return `${message}\n\nRef: ${source}`;
}

export function track(event: string, params: Record<string, string> = {}): void {
  window.gtag?.('event', event, { page: PAGE, ...params });
}
