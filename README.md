# Incendia website

The website for [Incendia](https://incendia.in): academic coaching (CBSE, ICSE, IB, State boards) and life skills for Grades 9–12 in Indiranagar, Bengaluru. Built with Flutter for the web.

## Run it locally

```sh
flutter pub get
flutter run -d chrome
```

Build for deployment with `flutter build web`; the output is in `build/web`.
`web/_redirects` sends every path to `index.html`, so clean URLs like `/admissions` work.

## Where things live

| Path | What's in it |
|---|---|
| `lib/main.dart` | Routes (`/about`, `/admissions`, …) and page titles |
| `lib/theme/app_theme.dart` | Colours, type scale and breakpoints |
| `lib/components/ui.dart` | Shared building blocks: sections, buttons, cards, rails, FAQ toggles |
| `lib/components/site_scaffold.dart` | Navbar, mobile menu, footer and WhatsApp button |
| `lib/components/enquiry_form.dart` | Admission enquiry form and the "Book a free demo" sheet |
| `lib/content/site_content.dart` | Life-skills modules, boards and FAQs used on several pages |
| `lib/utils/whatsapp.dart` | Phone number, map link and WhatsApp helpers |
| `lib/pages/` | One file per page |

## Enquiries

The admission and careers forms don't store anything. When submitted, they open
WhatsApp to the number in `SiteInfo.whatsappNumber` (`lib/utils/whatsapp.dart`)
with every answer filled in; the visitor just presses send.

## Tests

```sh
flutter test
```
