---
name: ceylon-review-design
description: Use this skill to generate well-branded interfaces and assets for Ceylon Review — Sri Lanka's all-in-one place review app. Contains essential design guidelines, colors, type, fonts, assets, Material Design 3 mobile components, and a full UI kit for the app's 7 core screens. Supports dynamic category color theming, light/dark mode, and Flutter-ready HTML prototypes.
user-invocable: true
---

**This covers the first, light and dark web design (version 1), which the app no longer follows.** For work on the Flutter app, use the "Design" section of `README.md` and the code in `app/lib/core/theme/` instead: the app is dark only, and its tabs are Home, Map, Post, Saved and You.

Read the "Web design reference (version 1)" section of `README.md`, and explore the other available files.

If creating visual artifacts (slides, mocks, throwaway prototypes, etc.), copy assets out and create static HTML files for the user to view. If working on production code (Flutter/Dart), take exact color values, type scales, and spacing from `app/lib/core/theme/`.

In version 1, Ceylon Review is a mobile-only app (375px wide), Material Design 3, with a dynamic category theming system: the entire UI re-skins when the user picks a category (Food, Nature, Beach, Hotels, Temples, Shopping). Every screen must have light and dark mode versions. Bottom navigation has 5 items (Home, Map, Post Review, Feed, Profile).

If the user invokes this skill without other guidance, ask them what they want to build or design, ask some questions (which screen? which category? light or dark?), and act as an expert mobile designer who outputs Flutter-ready HTML prototypes or Dart production code, depending on the need.
