# Place photography — audit and replacement proposal

**Status: awaiting approval.** No production data, storage or image has been changed. This proposal is kept separate from PR #50 (design system).

Prepared 2026-12-06 from the live `places` table (21 places) and the Wikimedia Commons API. Every licence, author and size below was read from the file's Commons record, not guessed. Visual side-by-sides: [proposal-1.jpg](proposal-1.jpg), [proposal-2.jpg](proposal-2.jpg), [proposal-3.jpg](proposal-3.jpg).

## Summary

| | Count | Places |
|---|---|---|
| Replace with a licensed photo of the actual place | 11 | Ella Rock Lookout, Horton Plains, Ravana Falls, Sinharaja, Mirissa, Unawatuna, Cinnamon Grand, Heritance Kandalama, Dambulla, Kelaniya, Pettah Market |
| Keep the current photo, re-host it in our Storage | 4 | Arugam Bay, Hiriketiya, Temple of the Tooth, Dutch Hospital |
| Keep the community upload (already in our Storage) | 1 | hotel sudu araliya |
| **No accurate licensed photo exists** — ask the venue | 5 | Beach Wadiya, Ministry of Crab, Nuga Gama, Tri Lake Lodge, Odel |

### Problems found in production
1. **Ella Rock Lookout's image is broken.** Its `image_url` points at `place-photos/…/25c66d97….jpg`, which Storage reports as *Object not found*. The app shows a placeholder today.
2. **Five photos show the wrong thing.** These are Beach Wadiya (a Wellawatte street), Odel (One Galle Face, a different mall), Heritance Kandalama (the reservoir), Tri Lake Lodge (the lagoon) and Ministry of Crab (a close-up of a person).
3. **19 of 21 images are hotlinked from `upload.wikimedia.org`.** Wikimedia sometimes refuses automated clients (HTTP 429), and hotlinking depends on a third party's uptime and policy.
4. **No photo credit is shown anywhere in the app.** Every current Commons image except the CC0 one requires attribution (CC BY / CC BY-SA / FAL). This is a licence-compliance gap today, independent of any replacement.
5. **Sigiriya and the Nine Arch Bridge are not places in the database.** You mentioned both. Adding places is a data change, so I haven't proposed it here; candidate photos are easy to find for both if you want them added.
6. **"Tri Lake Lodge" may be misnamed.** The hotel on Koggala Lake is called *Tri*. Please confirm the name; I haven't changed it.

## Replacement table

| Place | Current image (audit) | Proposed | Source | Licence | Attribution required | Alternative |
|---|---|---|---|---|---|---|
| **Beach Wadiya** | [Wellawatte.jpg](https://commons.wikimedia.org/wiki/File:Wellawatte.jpg) — 4640×2610, CC BY-SA 4.0, AntanO<br>❌ Wrong place — a Wellawatte street, not the restaurant | **None found** — request official photos from Beach Wadiya (Wellawatte) | — | Needs written permission | Per the venue's terms | Interim: remove the misleading photo and show the app's designed fallback |
| **Ministry of Crab** | [Colombo restaurant visit to enjoy crab curry - Oct 2022.jpg](https://commons.wikimedia.org/wiki/File:Colombo_restaurant_visit_to_enjoy_crab_curry_-_Oct_2022.jpg) (not reproduced in the sheets)<br>❌ Close-up of an identifiable person; not the venue | **None found** — request official photos from Ministry of Crab (Old Dutch Hospital) | — | Needs written permission | Per the venue's terms | Interim: remove the misleading photo and show the app's designed fallback |
| **Nuga Gama** | [Sri Lankan Rice and Curry.jpg](https://commons.wikimedia.org/wiki/File:Sri_Lankan_Rice_and_Curry.jpg) — 1280×1600, CC BY-SA 4.0, Lankan Foodie<br>❌ Generic rice-and-curry plate; not the venue | **None found** — request official photos from Nuga Gama / Cinnamon Grand Colombo (Cinnamon Hotels & Resorts) | — | Needs written permission | Per the venue's terms | Interim: remove the misleading photo and show the app's designed fallback |
| **Ella Rock Lookout** | own Storage (user upload)<br>❌ Broken — storage object missing (404) | Top of Ella Rock.jpg — 6000×4000 | [Commons page](https://commons.wikimedia.org/wiki/File:Top_of_Ella_Rock.jpg) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0) | “Photo: Leeno2001, CC BY-SA 4.0, via Wikimedia Commons” + link to licence and source page; adaptations must stay CC BY-SA | [Ella Rock, Srilanka.jpg](https://commons.wikimedia.org/wiki/File:Ella_Rock,_Srilanka.jpg) — 5472×3648, CC BY-SA 4.0, Abishek Palraj |
| **Horton Plains** | [Sri Lanka, World's End at Horton Plains.jpg](https://commons.wikimedia.org/wiki/File:Sri_Lanka,_World%27s_End_at_Horton_Plains.jpg) — 2048×3072, CC BY 4.0, Vyacheslav Argenberg<br>✅ Accurate (World's End), but portrait and 2048 px | Horton Plains mountains.jpg — 6000×4000 | [Commons page](https://commons.wikimedia.org/wiki/File:Horton_Plains_mountains.jpg) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0) | “Photo: Sallyjaya, CC BY-SA 4.0, via Wikimedia Commons” + link to licence and source page; adaptations must stay CC BY-SA | Keep current |
| **Ravana Falls** | [Ravana Falls (Ella).jpg](https://commons.wikimedia.org/wiki/File:Ravana_Falls_(Ella).jpg) — 3072×4608, CC BY-SA 4.0, A-wiki-guest-user<br>✅ Accurate; crowded, mid-resolution | SL Ella asv2020-01 img02 Ravana Falls.jpg — 7952×4970 | [Commons page](https://commons.wikimedia.org/wiki/File:SL_Ella_asv2020-01_img02_Ravana_Falls.jpg) | [FAL](http://artlibre.org/licence/lal/en) | “Photo: A.Savin, FAL, via Wikimedia Commons” + link to licence and source page; FAL: adaptations must stay under FAL | [SL Ella asv2020-01 img01 Ravana Falls.jpg](https://commons.wikimedia.org/wiki/File:SL_Ella_asv2020-01_img01_Ravana_Falls.jpg) — 5304×7952, FAL, A.Savin |
| **Sinharaja Forest Reserve** | [20160128 Sri Lanka 4132 Sinharaja Forest Preserve sRGB (25674474901).jpg](https://commons.wikimedia.org/wiki/File:20160128_Sri_Lanka_4132_Sinharaja_Forest_Preserve_sRGB_(25674474901).jpg) — 3648×2736, CC BY-SA 2.0, Dan Lundberg<br>⚠️ Tea estate edge with an invasive tree; reads as farmland, not rainforest | Tree canopy coverd in morning mist Singharaja- Deniyaya.jpg — 4608×3072 | [Commons page](https://commons.wikimedia.org/wiki/File:Tree_canopy_coverd_in_morning_mist_Singharaja-_Deniyaya.jpg) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0) | “Photo: Dhananjaya Bulathwatte, CC BY-SA 4.0, via Wikimedia Commons” + link to licence and source page; adaptations must stay CC BY-SA | [Rainforests.jpg](https://commons.wikimedia.org/wiki/File:Rainforests.jpg) — 6000×4000, CC BY-SA 4.0, Jaygayani |
| **Arugam Bay** | [Beach of Arugam Bay.jpg](https://commons.wikimedia.org/wiki/File:Beach_of_Arugam_Bay.jpg) — 4000×2250, CC0, Dennis Sylvester Hurd<br>✅ Accurate, CC0 aerial | **Keep current**, re-host | [Commons page](https://commons.wikimedia.org/wiki/File:Beach_of_Arugam_Bay.jpg) | [CC0](http://creativecommons.org/publicdomain/zero/1.0/deed.en) | None required (courtesy: “Photo: Dennis Sylvester Hurd, Wikimedia Commons”) | [Arugam bay beach.jpg](https://commons.wikimedia.org/wiki/File:Arugam_bay_beach.jpg) — 4360×2902, CC BY-SA 4.0, Kondephy |
| **Hiriketiya Beach** | [Baydickwella.jpg](https://commons.wikimedia.org/wiki/File:Baydickwella.jpg) — 4160×3120, CC BY-SA 4.0, Nilan.iro<br>✅ Accurate (Hiriketiya, Dickwella), heavy colour filter | **Keep current**, re-host | [Commons page](https://commons.wikimedia.org/wiki/File:Baydickwella.jpg) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0) | “Photo: Nilan.iro, CC BY-SA 4.0, via Wikimedia Commons” + link to licence and source page; adaptations must stay CC BY-SA | — |
| **Mirissa Beach** | [Mirissa-Plage (3).jpg](https://commons.wikimedia.org/wiki/File:Mirissa-Plage_(3).jpg) — 4320×3240, CC BY-SA 3.0, Ji-Elle<br>✅ Accurate | Aerial view of Mirissa beach, Srilanka.jpg — 5336×3557 | [Commons page](https://commons.wikimedia.org/wiki/File:Aerial_view_of_Mirissa_beach,_Srilanka.jpg) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0) | “Photo: Abishek Palraj, CC BY-SA 4.0, via Wikimedia Commons” + link to licence and source page; adaptations must stay CC BY-SA | [Mirissa beach Sri Lanka (29959458812).jpg](https://commons.wikimedia.org/wiki/File:Mirissa_beach_Sri_Lanka_(29959458812).jpg) — 6000×4000, CC BY 2.0, dronepicr |
| **Unawatuna Beach** | [Unawatuna.jpg](https://commons.wikimedia.org/wiki/File:Unawatuna.jpg) — 2189×1495, CC BY-SA 3.0, Bernard Gagnon<br>✅ Accurate, low resolution (2189 px) | UnawatunaJuly2010.JPG — 3648×2736 | [Commons page](https://commons.wikimedia.org/wiki/File:UnawatunaJuly2010.JPG) | Public domain | None required (courtesy: “Photo: Vibeke Mailund, Wikimedia Commons”) | [Unawatuna Beach from above.jpg](https://commons.wikimedia.org/wiki/File:Unawatuna_Beach_from_above.jpg) — 4016×2673, CC BY-SA 4.0, Kondephy |
| **Cinnamon Grand Colombo** | [Cinnamon Grand, Colombo, Reception.jpg](https://commons.wikimedia.org/wiki/File:Cinnamon_Grand,_Colombo,_Reception.jpg) — 3072×2304, CC BY-SA 4.0, AndyDearden<br>✅ Accurate (reception), flat interior | Cinnamon Grand Hotel interior.jpg — 5184×3456 | [Commons page](https://commons.wikimedia.org/wiki/File:Cinnamon_Grand_Hotel_interior.jpg) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0) | “Photo: Uhooep, CC BY-SA 4.0, via Wikimedia Commons” + link to licence and source page; adaptations must stay CC BY-SA | [Cinnamon Grand Hotel pool.jpg](https://commons.wikimedia.org/wiki/File:Cinnamon_Grand_Hotel_pool.jpg) — 5184×3456, CC BY-SA 4.0, Uhooep |
| **Heritance Kandalama** | [KandalamaReservoir-June2008-2.jpg](https://commons.wikimedia.org/wiki/File:KandalamaReservoir-June2008-2.jpg) — 3488×2616, CC BY-SA 4.0, Rehman Abubakr<br>❌ Shows the reservoir, not the hotel | Pool-over-Kandalama(js).jpg — 5610×3600 | [Commons page](https://commons.wikimedia.org/wiki/File:Pool-over-Kandalama(js).jpg) | [CC BY 3.0](https://creativecommons.org/licenses/by/3.0) | “Photo: Jerzy Strzelecki, CC BY 3.0, via Wikimedia Commons” + link to licence and source page | [Heritance Kandalama Exterior View.JPG](https://commons.wikimedia.org/wiki/File:Heritance_Kandalama_Exterior_View.JPG) — 3456×2592, CC BY-SA 3.0, Adheesha88 |
| **hotel sudu araliya** | own Storage (user upload)<br>✅ Community upload of the hotel | **Keep** (community upload) | App upload | User-submitted under the app's terms | — (see note below) | — |
| **Tri Lake Lodge** | [Lake Koggala.jpg](https://commons.wikimedia.org/wiki/File:Lake_Koggala.jpg) — 4000×3000, CC BY 4.0, Richtr Jan<br>❌ Koggala lagoon, not the hotel | **None found** — request official photos from Tri (Koggala Lake) | — | Needs written permission | Per the venue's terms | Interim: remove the misleading photo and show the app's designed fallback |
| **Dambulla Cave Temple** | [Dambulla-buddhastupa.jpg](https://commons.wikimedia.org/wiki/File:Dambulla-buddhastupa.jpg) — 1500×1347, CC BY 2.5, Lankapic<br>✅ Accurate, low resolution (1500 px) | Dambulla Cave 1.jpg — 3872×2592 | [Commons page](https://commons.wikimedia.org/wiki/File:Dambulla_Cave_1.jpg) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0) | “Photo: Philip Nalangan, CC BY 4.0, via Wikimedia Commons” + link to licence and source page | [Buddha Dambulla 7.jpg](https://commons.wikimedia.org/wiki/File:Buddha_Dambulla_7.jpg) — 3872×2592, CC BY 4.0, Philip Nalangan |
| **Kelaniya Raja Maha Vihara** | [Colombo. Kelaniya Raja Maha Vihara temple (4).jpg](https://commons.wikimedia.org/wiki/File:Colombo._Kelaniya_Raja_Maha_Vihara_temple_(4).jpg) — 3014×3590, CC BY-SA 4.0, Pierre André Leclercq<br>⚠️ Statue detail; doesn't show the temple | Kelaniya Temple (Kelaniya Raja Maha Vihara) (5440491376).jpg — 4288×2848 | [Commons page](https://commons.wikimedia.org/wiki/File:Kelaniya_Temple_(Kelaniya_Raja_Maha_Vihara)_(5440491376).jpg) | [CC BY 2.0](https://creativecommons.org/licenses/by/2.0) | “Photo: Jorge Láscar from Australia, CC BY 2.0, via Wikimedia Commons” + link to licence and source page | [Kelaniya Temple (Kelaniya Raja Maha Vihara) (5440496760).jpg](https://commons.wikimedia.org/wiki/File:Kelaniya_Temple_(Kelaniya_Raja_Maha_Vihara)_(5440496760).jpg) — 4288×2848, CC BY 2.0, Jorge Láscar from Australia |
| **Temple of the Tooth Relic** | [SL Kandy asv2020-01 img33 Sacred Tooth Temple.jpg](https://commons.wikimedia.org/wiki/File:SL_Kandy_asv2020-01_img33_Sacred_Tooth_Temple.jpg) — 7228×3614, FAL, A.Savin<br>✅ Accurate, high quality (A.Savin) | **Keep current**, re-host | [Commons page](https://commons.wikimedia.org/wiki/File:SL_Kandy_asv2020-01_img33_Sacred_Tooth_Temple.jpg) | [FAL](http://artlibre.org/licence/lal/en) | “Photo: A.Savin, FAL, via Wikimedia Commons” + link to licence and source page; FAL: adaptations must stay under FAL | [The Temple of Tooth relic in Kandy, Sri Lanka 3.jpg](https://commons.wikimedia.org/wiki/File:The_Temple_of_Tooth_relic_in_Kandy,_Sri_Lanka_3.jpg) — 6000×4000, CC BY-SA 4.0, Rashod Korala |
| **Dutch Hospital Shopping Precinct** | [Dutch Hospital.jpg](https://commons.wikimedia.org/wiki/File:Dutch_Hospital.jpg) — 2048×1536, CC BY-SA 3.0, Kanatonian<br>✅ Accurate, 2048 px | **Keep current**, re-host | [Commons page](https://commons.wikimedia.org/wiki/File:Dutch_Hospital.jpg) | [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0) | “Photo: Kanatonian, CC BY-SA 3.0, via Wikimedia Commons” + link to licence and source page; adaptations must stay CC BY-SA | — |
| **Odel** | [One Galle Face, Colombo.jpg](https://commons.wikimedia.org/wiki/File:One_Galle_Face,_Colombo.jpg) — 2322×4128, CC BY-SA 4.0, Gobalakrishnan Thuvaragan<br>❌ Wrong place — One Galle Face, a different mall | **None found** — request official photos from ODEL (Alexandra Place flagship) | — | Needs written permission | Per the venue's terms | Interim: remove the misleading photo and show the app's designed fallback |
| **Pettah Market** | [Colombo 02.jpg](https://commons.wikimedia.org/wiki/File:Colombo_02.jpg) — 1997×1331, CC BY-SA 3.0, Bernard Gagnon<br>⚠️ Fort street, not the market | SL Colombo asv2020-01 img29 street market.jpg — 7823×5215 | [Commons page](https://commons.wikimedia.org/wiki/File:SL_Colombo_asv2020-01_img29_street_market.jpg) | [FAL](http://artlibre.org/licence/lal/en) | “Photo: A.Savin, FAL, via Wikimedia Commons” + link to licence and source page; FAL: adaptations must stay under FAL | [Colombo le marché aux légumes (9).jpg](https://commons.wikimedia.org/wiki/File:Colombo_le_march%C3%A9_aux_l%C3%A9gumes_(9).jpg) — 4912×3264, CC BY-SA 4.0, PIERRE ANDRE LECLERCQ |

### How candidates were chosen
- **Sources:**
  - The place's own Wikidata item and Commons category, plus exact-name searches.
  - Commons only: every file there is freely licensed. No unrelated stock, no AI images, no Unsplash/Pexels. Those hosts are not reachable from this session, and their licences need a separate check.
- **Licences accepted:** CC0, Public domain, CC BY, CC BY-SA, FAL. Commons hosts no NC or ND files.
- **Minimum size:** 2400 px on the long side, mainly so we can make a sharp 3× hero for phones.
- **Excluded:**
  - close-ups of identifiable people;
  - watermarked images (e.g. one Temple of the Tooth candidate);
  - archival black-and-white photos that show a building before renovation (Dutch Hospital);
  - photos of a different but nearby place (Jungle Beach for Unawatuna; Pettah *Floating* Market for Pettah Market).
- **Checks on each pick:** I read the file's description and categories to confirm the location, then reviewed every pick visually.
- **Pettah Market pick:** it shows a busy street market. There are people at mid-distance but no close-ups. The no-people alternative is a fish stall in Pettah market.
- **Ella Rock Lookout:** this is a community-added place. Replacing its missing photo overwrites a user's content, so please confirm that separately.
- **hotel sudu araliya:** it's a user's own upload. Before using it in portfolio screenshots, confirm that the app's terms give you rights to show user uploads publicly.

### Official photography request (5 venues)
For Beach Wadiya, Ministry of Crab, Nuga Gama, Tri and ODEL, no accurate freely licensed photo exists. I recommend asking each venue for 2–3 photos and written permission to show them in the app and in marketing. Name the exact uses: the app, the website portfolio, and social media. Record the permission (email or PDF) in a private place. Until permission arrives, the app shows its designed fallback rather than a misleading photo.

## Storage proposal

**Today:** `places.image_url` is a single text URL. User photos go to the public bucket `place-photos`, where each user can write only to their own folder.

**Proposed (after approval):**
1. **New public bucket `place-images`**, for curated place photography.
   - Kept separate from user uploads.
   - Writes allowed for the service role and admins only; public read.
2. **Pre-generated variants**, so the app never downloads a 6000 px original:
   - `places/<place_id>/<slug>-{720,1280,1920,2560}.webp` at WebP quality about 82.
   - Plus a `-master.jpg` capped at 3200 px.
   - Estimated about 25 MB for all places. No Supabase image-transformation plan is needed.
3. **Schema (one migration):** a `place_images` table, so places can have a gallery and not just one hero. Columns:
   - `id`, `place_id`, `role` ('hero' | 'gallery'), `sort`, `storage_path`, `width`, `height`
   - `focal_x`, `focal_y` (0–1, for crops)
   - `author`, `licence`, `licence_url`, `source_url`, `attribution_text`, `permission_ref` (for venue permissions)

   `places.image_url` keeps pointing at the hero's 1280 variant, so the current app keeps working unchanged.
4. **App changes** (separate PR):
   - Hero and cards request the variant that matches their size.
   - `CinematicImage` gets its `alignment` from the focal point, so portrait cards, landscape cards and the full-bleed detail hero crop without cutting off the subject.
   - A photo credit line ("Photo: Author · Licence") on Place Detail, which opens the source page.
   - A "Photo credits" list under Profile → About.
5. **Process:**
   - Download each approved original once, sequentially, from `upload.wikimedia.org`, identifying the client honestly.
   - Generate the variants locally.
   - Upload with an admin or service-role key that you provide through environment variables. It is never committed.
   - Update the rows through a reviewed migration.
   - Old Commons URLs stay recorded in `source_url`.

## What I need from you
- Approve, change or reject each row above. You can pick an alternative instead.
- Ella Rock Lookout: may I replace the missing community photo?
- Interim for the five venues: should I remove the misleading photos now (show the fallback), or wait for official photos?
- Should I prepare the venue permission request emails?
- Should Sigiriya and the Nine Arch Bridge be added as places? That is a separate data change.

After approval, the next steps are the migration, uploads and app changes in their own branch and PR, then Place Detail and Home screenshots with the new photography.
