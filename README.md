# Incendia website

The website for [Incendia](https://incendia.in): demonstration-led tuition for Grades 9–12 (CBSE, ICSE, IB, State) in Indiranagar, Bengaluru, plus life skills and career guidance.

It is a static site built with [Astro](https://astro.build). Every page is plain HTML, so it loads fast and search engines can read it.

## Editing content

Almost everything the site says lives in **`src/data/site.ts`**: phone number, fees, programmes, life-skills modules, FAQs, team and so on. Change it there, and every page updates.

| What | Where |
| --- | --- |
| Text, fees, modules, FAQs, team | `src/data/site.ts` |
| Pages | `src/pages/*.astro` |
| Shared pieces (header, forms, cards) | `src/components/` |
| Colours, spacing, typography | `src/styles/global.css` |
| Favicon, social image, robots.txt | `public/` |
| Redirects from old URLs, build settings | `netlify.toml` |

## How enquiries work

There is no backend. The demo-class form, the teacher application form and the "Enquire" buttons open WhatsApp with the answers already typed in, addressed to the number in `site.whatsapp`. The parent only has to press send.

## Running it

Requires Node 22.

```bash
npm install
npm run dev       # local dev server at http://localhost:4321
npm run build     # production build into dist/
npm run preview   # serve the build
```

## Tests

End-to-end tests (Playwright) cover the forms, the WhatsApp messages, the clickable cards, the programme chooser and the mobile menu.

```bash
npx playwright install chromium   # first time only
npm run build && npm test
```

## Deploying

Netlify builds the site using `netlify.toml` (`npm run build`, publishing `dist`). Old Flutter-era URLs such as `/program` and `/fees` redirect permanently to their new pages.
