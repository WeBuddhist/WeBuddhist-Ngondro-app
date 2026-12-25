# Four thoughts

The first, uncounted part of the ngöndro: precious human life, impermanence, karma, the faults of samsara.

- **On** with `BRAND_FEATURE_FOUR_THOUGHTS`; the image is `BRAND_FOUR_THOUGHTS_IMAGE` (`brand/README.md`).
- **Card** (`FourThoughtsCard`): always leads Home. The image stays still while the Tibetan headings move on every 10 seconds, or by a swipe; it starts on a new thought each day (`fourThoughtOfDay`). It holds still while a finger is on it, while another screen covers it, and for people who use a screen reader or have animations off. A tap opens the screen on the thought shown.
- **Screen** (`FourThoughtsScreen`, `/home/four-thoughts?thought=0`–`3`): the Tibetan heading and verse over the image, by swipe only; a tap on them shows or hides the English below, and it stays that way from one thought to the next; icons close it and switch to the whole image, where the Tibetan verse of the thought they were on keeps moving along below it (not with animations off). A pinch or a double tap zooms up to 3 times inside the image's own frame (`FourThoughtsZoom`), so the verse and the buttons stay in view. Open to guests. Nothing is counted or saved.
- **Both** go round without an end, with dots for the place (`FourThoughtsDots`).
- **Music** (`BRAND_FOUR_THOUGHTS_AUDIO`; `fourThoughtsSoundProvider`, `FourThoughtsMusicPlayer`): off on Home until its speaker button is tapped, on when the screen opens unless it was turned off there before. It fades in and out, and stops when neither is in view or the app is in the background. The choice lasts until the app is closed. Ngondro's file is computer-made and stands in until there is a recording.
- **Text** (`domain/four_thoughts.dart`): placeholder. A practitioner has to approve or replace it before release. The Tibetan follows the prototype. It isn't translated, so it shows in Tibetan, with English on a tap, in every interface language.
