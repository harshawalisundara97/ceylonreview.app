# New destinations: Sigiriya Rock Fortress and Nine Arch Bridge

This is a **separate data change** from the photo replacements. It has its own migration, `supabase/migrations/20261206000300_add_sigiriya_nine_arch_bridge.sql`, which `tools/place_images/pipeline.py sql` generates from `tools/place_images/selection.json`. Its rollback is `supabase/rollback/20261206000300_add_sigiriya_nine_arch_bridge.down.sql`.

**Status:** prepared and tested locally. **Not applied to production.**

## The records

| Field | Sigiriya Rock Fortress | Nine Arch Bridge |
|---|---|---|
| `id` | `sigiriya` | `nine-arch-bridge` |
| `name` | Sigiriya Rock Fortress | Nine Arch Bridge |
| `category` | `nature` (see "Decisions for you") | `nature` (see "Decisions for you") |
| `district` | Matale | Badulla |
| `latitude, longitude` | 7.9569444, 80.7597222 | 6.8766667, 81.0611111 |
| `description` | Ancient rock fortress rising about 180 m above the forest near Dambulla — a UNESCO World Heritage Site known for its water gardens, the Lion Gate's carved paws and frescoes on the rock face. | Railway viaduct at Demodara near Ella, built in 1921 — nine arches, about 91 m long and 24 m high, curving across a valley of forest and tea. |
| `rating`, `review_count` | 0, 0 (no seeded ratings) | 0, 0 (no seeded ratings) |
| `trending` | false | false |
| `added_by` | null (curated, like the other seeded places) | null |

## Where each fact comes from

Both places were checked against Wikidata. These items are the source for the coordinates and the figures.

| Fact | Source |
|---|---|
| Sigiriya: coordinates | [Wikidata Q272153](https://www.wikidata.org/wiki/Q272153), P625 |
| Sigiriya: Matale District | Q272153, P131 → Q787421 "Matale District" |
| Sigiriya: UNESCO World Heritage Site | Q272153, P1435 → Q9259 "World Heritage Site" |
| Sigiriya: about 180 m high | Q272153, P2048 (height) = 180 m. Its summit elevation is 349 m (P2044). |
| Sigiriya: near Dambulla | Q272153 description: "ancient rock fortress near Dambulla, Sri Lanka" |
| Sigiriya: water gardens, Lion Gate paws, frescoes | These are the features most often documented on Commons (Category:Sigiriya, e.g. "Sigiriya lion gate", "Sigiriya WaterGardens", "Wolkenmädchen" frescoes) and listed by UNESCO (whc.unesco.org/en/list/202) |
| Nine Arch: coordinates | [Wikidata Q20722599](https://www.wikidata.org/wiki/Q20722599), P625 |
| Nine Arch: built in 1921 | Q20722599, P571 (inception) = 1921 |
| Nine Arch: about 91 m long | Q20722599, P2043 (length) = 91.44 m |
| Nine Arch: 24 m high | Q20722599, P2048 (height) = 24 m |
| Nine Arch: railway bridge at Demodara | Q20722599, P31 → "railway bridge". The label is "Nine Arches Bridge, Demodara". |
| Nine Arch: Badulla District | Wikidata gives only Uva Province (P131 → Q876293). Demodara and Ella are in Badulla District. |

The app's existing places use the name "Nine Arch Bridge", and that is the common local name. Wikidata's label is "Nine Arches Bridge".

## Photographs

Both use the same pipeline as the other replacements: the original is stored byte for byte, with WebP variants at 720, 1280, 1920 and 2560 px and a `place_images` row holding the licence and credit.

| Place | Commons file | Author | Licence | Focal point | Why this one |
|---|---|---|---|---|---|
| Sigiriya | [Sigiriya Rock Fortress View from Pidurangala Rock.jpg](https://commons.wikimedia.org/wiki/File:Sigiriya_Rock_Fortress_View_from_Pidurangala_Rock.jpg) | Gayomiw | CC BY-SA 4.0 | (0.25, 0.55) | It shows the whole rock above the forest from the classic viewpoint, at 6000 × 4000 px. There are no people in the frame. |
| Nine Arch Bridge | [Nine Arch Bridge, Demodara Ella.jpg](https://commons.wikimedia.org/wiki/File:Nine_Arch_Bridge,_Demodara_Ella.jpg) | Dr.S.Rajivraja | CC BY-SA 4.0 | (0.55, 0.40) | It shows the full curve of the bridge in its valley, at 5184 × 3456 px. Nobody is identifiable. |

Each photo gets an alt text:
- **Sigiriya:** "Sigiriya rock fortress rising above the forest, seen from Pidurangala".
- **Nine Arch Bridge:** "Nine Arch Bridge curving across a forested valley at Demodara near Ella".

If either photo fails the pipeline's licence or SHA-1 checks, these alternates were shortlisted:
- **Sigiriya:** `Sigiriya Sri Lanka 003.jpg`.
- **Nine Arch Bridge:** "Demodara Nine Arch Bridge (35564604…)", CC BY 2.0.

## Safety of the change

- **No overwrites.** Inserts use `on conflict (id) do nothing`, so an existing `sigiriya` or `nine-arch-bridge` row is never overwritten.
- **Rollback.** It deletes both places and their image rows. It refuses if anyone has already reviewed or saved either place, so user content is never removed.
- **Local tests.** `supabase/tests/run_local.sh` covers the inserts, a re-run, coordinates, rating 0, the image rows, the rollback refusing while a favourite exists, and a clean rollback.

## Decisions for you

1. **Category.** The app has no heritage or landmark category. Both places are `nature` for now. They could instead use:
   - `temples`, which fits Sigiriya poorly;
   - a new `heritage` category: an enum migration, plus an app change with a chip, colours and en/si/ta strings, best done as its own PR.

   I've left them as `nature` until you decide.
2. **Trending.** Both start with `trending = false`. Say if either should appear in the Trending row.
