# Phase 1 — design system v2: review captures

The images in this folder are captured from running builds of this branch. None are mock-ups.

## How they were made

- **Build:** `flutter build web --release --no-web-resources-cdn`, either the app (`lib/main.dart`) or the developer gallery (`-t lib/main_gallery.dart`).
- **Capture:** headless Chromium (Playwright) with a 430 × 932 viewport at 3× (1290 × 2796).
- **Data:**
  - All places, ratings and reviews are read live from the production Supabase project through the app's own repositories, without signing in.
  - No data was added, changed or mocked.
  - The Ratings bars count real review rows only.
- **`screens/`:** the original captures, stored as lossless WebP (pixel-exact).
  - `base-login` is `main` before this phase; `app-login` is this branch.
  - The `g-*` files are gallery sections. `-si` and `-ta` are the Sinhala and Tamil versions.
- **`presentations/`:** the same captures inside a device frame, with a status-bar inset added. Only the framing differs.

## Known gaps

- **Missing photos:** Wikimedia sometimes refuses images to the headless browser under its robot policy (HTTP 429). In those captures the card shows the designed fallback (`g-controls`). We did not work around this.
- **Login screen:** it only picks up the new tokens and fonts here. Its redesign is in Phase 6.
- **Signed-in screens:** these need the demo account, which has not been provided yet.
