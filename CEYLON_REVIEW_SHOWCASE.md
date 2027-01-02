# Ceylon Review — App Showcase

> **Sri Lanka's all-in-one place review app.** Discover, rate and review restaurants, hotels, beaches, nature spots, temples and shopping across the island, in English, Sinhala or Tamil.

| | |
|---|---|
| **Type** | Cross-platform mobile app (with web and desktop builds) |
| **Platforms** | Android · iOS · Web · macOS · Windows · Linux |
| **Built with** | Flutter · Dart · Supabase (PostgreSQL) · Riverpod |
| **Audience** | Sri Lankan locals and international tourists |
| **Client / Year** | _[fill in]_ |
| **Our role** | _[fill in — e.g. product design, UI/UX, mobile development, backend]_ |
| **Links** | _[App Store / Play Store / web demo links, if public]_ |

---

## Overview

Ceylon Review is a mobile-first discovery and review platform built for Sri Lanka. Travel and review apps tend to cover the island thinly, or split it across separate apps for food, hotels and attractions. Ceylon Review puts everything in one place: you can find a seafood restaurant in Colombo, a beach on the south coast, a temple in Kandy or a rainforest trail, read what other people thought, and add your own review.

The app has a cinematic dark design. Each category has its own colour, and the interface shifts to that colour as you browse. It is trilingual, and it is backed by a real cloud database with secure sign-in and live, database-computed ratings.

---

## Key Features

- **Six themed categories:** Food, Nature, Beach, Hotels, Temples and Shopping. Each has its own colour palette, and the UI cross-fades into it as you move between categories.
- **Real Sri Lankan places:** includes Mirissa Beach, Temple of the Tooth, Sinharaja Forest, Heritance Kandalama and Odel. Photos are real and freely licensed, sourced from Wikimedia Commons.
- **Ratings and reviews:** a three-step "Write a Review" flow with an interactive star picker. A place's rating is recalculated by the database whenever a review is added.
- **Search and smart filters:** filter by price level and "open now", and sort by rating, price or distance. Cards show the live distance from your current location, e.g. "2.3 km".
- **Interactive map:** two modes, a stylised "island" overview of Sri Lanka and a detailed street map. Pins are coloured by category, and a card carousel lets you browse places on the map.
- **Place details:** full-screen photo viewer, opening hours and price info, a mini map, and one-tap directions.
- **Saved places:** bookmark places from any card or detail page.
- **Add a Place:** signed-in users can add missing places with a camera or gallery photo and a map-pinned location. Community-added places go public right away and carry a "Community" badge.
- **Leaderboard:** each review earns 10 points. An animated podium shows the top 3, and a ranked list shows daily rank changes.
- **Three languages:** English, Sinhala (සිංහල) and Tamil (தமிழ்). Users switch in-app and the choice is remembered.
- **Content moderation:** users can report reviews as spam, inappropriate or fake. Admins can remove content and resolve reports from a dedicated moderation screen. (Built, but not live yet: CR-04 in [TASK.md](TASK.md).)
- **Accounts:** email and password sign-up, sign-in, and password reset. Sessions persist across app restarts.

---

## Design Highlights

- **"Nocturne Cinema" design system:** deep indigo-charcoal surfaces, a soft violet accent and per-category "light" that re-skins the whole app with a smooth 360 ms cross-fade.
- **Editorial typography:** Fraunces for headings and Inter for UI text, with Noto Sinhala and Tamil fonts so all three scripts render cleanly.
- **Island map view:** a custom illustrated map of Sri Lanka built from public-domain geographic outlines, with a dark-styled street map for close-up navigation.
- **Accessibility built in:** support for large text sizes and screen readers, a reduced-motion option, and layouts tested on narrow phones through to large ones.
- **Honest data presentation:** places that have no reviews yet show "New" instead of a misleading 0.0 rating.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Material 3) |
| Language | Dart |
| State management | Riverpod |
| Backend | Supabase: authentication, PostgreSQL, Row Level Security, database triggers |
| Maps | flutter_map + OpenStreetMap |
| Location | geolocator (distance sorting, "near me") |
| Media | image_picker, cached_network_image |
| Localisation | Flutter gen-l10n (English, Sinhala, Tamil) |
| CI | GitHub Actions: static analysis and the automated test suite on every code change |

---

## Architecture

The app is structured in clean architecture layers:

```
domain        →  models and repository interfaces
data          →  Supabase implementations (+ offline sample data for tests)
application   →  Riverpod providers (auth, places, reviews, filters, location, theme)
presentation  →  screens, navigation shell, shared widgets
```

- **Security:** Row Level Security in the database means anyone can read places and reviews, but only signed-in users can post, and only as themselves.
- **Live ratings:** database triggers recalculate each place's average rating and review count whenever reviews change, so the numbers are always consistent.
- **Testability:** the UI depends only on interfaces, so the whole app can run against in-memory data for testing.

---

## Quality

- 180+ automated widget and unit tests covering every screen and core flow.
- Every code change pushed to `main` runs static analysis and the full test suite in GitHub Actions.
- Layout is checked across all three languages, at several phone widths and with enlarged system text.

---

## Suggested Website Copy

**Short (card or tile):**
> Ceylon Review: a trilingual place-review app for Sri Lanka, with a cinematic design, interactive island map and live community ratings. Built with Flutter and Supabase.

**Medium (project page intro):**
> Ceylon Review brings all of Sri Lanka's restaurants, beaches, hotels, temples, nature spots and shops into one app. Users can discover places on an interactive island map, filter by price, distance or "open now", and share reviews in English, Sinhala or Tamil. Its "Nocturne Cinema" design changes colour with each category, and a secure Supabase backend keeps ratings live and accurate.

**Tags:** Mobile App · Flutter · Supabase · UI/UX Design · Maps · Localisation · Travel & Tourism

---

## Screenshots

_Screenshots of the current design are available on request. Ask Harsha for an up-to-date set rather than reusing older images, which show a previous version of the UI._
