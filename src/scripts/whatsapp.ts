// Builds WhatsApp links. Shared by every form on the site.

export function whatsappUrl(number: string, message = ''): string {
  const base = `https://wa.me/${number}`;
  return message ? `${base}?text=${encodeURIComponent(message)}` : base;
}

/**
 * Formats labelled answers as a WhatsApp message. Empty answers are
 * skipped; `*bold*` is WhatsApp's own formatting.
 */
export function buildMessage(heading: string, fields: Record<string, string>): string {
  const lines = [heading, ''];
  for (const [label, value] of Object.entries(fields)) {
    const v = value.trim();
    if (v) lines.push(`*${label}:* ${v}`);
  }
  return lines.join('\n');
}

/** Opens WhatsApp in a new tab, falling back to the same tab if blocked. */
export function openWhatsApp(number: string, message = ''): void {
  const url = whatsappUrl(number, message);
  // Not using the 'noopener' feature: with it window.open always returns
  // null, so a blocked pop-up couldn't be told apart from success.
  const win = window.open(url, '_blank');
  if (win) win.opener = null;
  else window.location.href = url;
}
