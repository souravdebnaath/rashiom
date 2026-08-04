# Taste (Continuously Learned by [CommandCode][cmd])

[cmd]: https://commandcode.ai/

# Flutter
- Use Flutter for the RashiOm app platform. Confidence: 0.85
- Use CupertinoPicker widgets with swipe scrolling for date/time of birth selection in onboarding, not tap-based system dialogs. Date/time pickers should use onScrollEnd change reporting for smooth swiping. Confidence: 0.80

# Design
- Use dark cosmic navy background (#050816, #08112F, #12002F) with gold (#FFC857), saffron (#FF8A00), and royal blue/purple accents. Glassmorphism dark cards with thin gold/semi-transparent borders. Confidence: 0.70
- Avoid flat uniform grid layouts and repeated identically-styled cards; prefer organic spacing, atmospheric layers (glows, gradients, constellation lines, mandala watermarks), and editorial/image-led composition over icon-led widgets. Design should feel premium and hand-crafted, not AI-generated. Confidence: 0.70
- Use Rashi medallion artwork (SVG zodiac illustrations on purple cosmic backgrounds with gold circular frames) instead of emoji or plain symbol glyphs for zodiac representation. Confidence: 0.70

# Workflow
- Deploy to the connected wireless Android device (typically at 192.168.0.105:41665) using flutter run -d with --no-resident flag for on-device testing. Confidence: 0.75
- For debug builds, use flutter build apk --debug then adb install -r and adb shell monkey -p com.rashiom.dailyrashifal 1 to launch, rather than flutter run which can leave hanging log sessions. Confidence: 0.70

# Data
- Use only real API-sourced astrological data (from freeastrologyapi.com or freeastroapi.com). Never use mock, generated, or fallback horoscope/panchang/rashi data. All predictions, festival dates, panchang details, and rashi calculations must come from verified API sources. Confidence: 0.75

# Assets
- Use user-provided image assets from the festivalimage/ folder (not AI-generated replacements). Host festival images on Cloudflare R2 with public r2.dev access enabled, using the slug-based URL pattern for festival artwork in the app. Confidence: 0.70
- Render festival images as rounded rectangles (not circles) with thin 1px gold borders and subtle card-like padding, scaling images slightly (1.10x) for a zoomed-in look. Confidence: 0.70

# UX
- Location search in onboarding must show results as a floating dropdown popup directly below the search field when the field has focus. The popup must be in the real layout (not a Positioned overflow) so taps register correctly. Confidence: 0.80
- Keyboard must auto-dismiss when navigating away from an input screen to a non-input screen in onboarding. Unfocus before page transitions. Confidence: 0.75
- Date/time picker labels (Day/Month/Year/Hour/Min/AM-PM) in onboarding should stay in English, not be localized to the selected language. Confidence: 0.70

# Onboarding
- Never show internal debug text (Swiss Ephemeris, Lahiri ayanamsa details, API configuration errors) in the onboarding Rashi result UI. Use user-friendly messages only. Confidence: 0.75
