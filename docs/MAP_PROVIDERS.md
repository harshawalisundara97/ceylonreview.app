# Map and geocoding providers

Comparison for CR-150 in [TASK.md](../TASK.md). Prices and terms were read on the providers' own pages on 2027-01-02, in US dollars without tax. Check them again before paying.

**Status: recommendation, waiting for the owner's decision.**

## Recommendation

Use **Geoapify** for both map tiles and address search, and keep **Stadia Maps** as the fallback for tiles. Build the switch first, so either can be changed without an app update.

- It is free at launch size, and its pricing page allows commercial production use of the free plan.
- It allows search results to be stored, which the app needs: each new place saves its location for good.
- It offers ordinary image tiles, so the map code stays as it is. It also has ready-made dark styles.
- One account, one key and one credit line cover both services.

**Confirm in writing with Geoapify first.** Its pricing page says the free plan may be used commercially in production. Its terms say so "with some limitations" and ask customers to get in touch.

## What the app does today

| | Now | Against the service's rules |
|---|---|---|
| Map tiles | OpenStreetMap's public server, on the Map tab, place pages and Add Place. Names the app, credits OpenStreetMap, and keeps tiles on the device | Allowed today, but with no guarantee; access can be withdrawn without notice. The rules recommend not fixing the address in the app, and it is fixed |
| Address search | OpenStreetMap's public Nominatim server, only when the user presses search in Add Place | Allowed for a moderate number of users. The limit of one request a second covers **all users together**, and nothing enforces it. Apps must be able to switch service without an update, and this one can't |

The app doesn't search while typing, so it doesn't break the autocomplete ban. The request header carries a personal contact address, which CR-150 replaces.

## Map tiles

Estimated monthly cost, at 50 tiles per map session (Geoapify's own average). Real use should be measured.

| Provider | 1,000 sessions | 10,000 sessions | 50,000 sessions | Fits the current map code | Main catch |
|---|---|---|---|---|---|
| **Geoapify** | $0 | $59 | $109 | Yes, with dark styles | Free plan is 3,000 credits a day (12,000 tiles), best effort |
| **Stadia Maps** | $20 | $20 | $65 | Yes; names `flutter_map` as supported | Free plan is not for commercial use |
| MapTiler | $30 | $30 | $330 | Yes | Free plan is not for commercial use |
| LocationIQ | $45 | $45 | $45 | Yes, with a dark style | The free plan's limit of 60 map requests a minute looks too low for an app |
| Mapbox | $0 | $150 | $1,100 | Yes | Cost grows fast |
| Google | $0 | $240 | up to $1,440 | Yes, with Google's logo rules | Cost, and strict limits on storing anything |
| OpenFreeMap | $0 | $0 | $0 | **No:** vector tiles only | Free without limits, but no guarantee. Needs a different map library, which has no desktop support |
| Own tiles (Protomaps) | Storage only | Storage only | Storage only | **No:** vector tiles | As above, and we would run it ourselves |
| OpenStreetMap (now) | $0 | $0 | $0 | Yes | Donated servers; may block the app |

## Address search

Volume is small: about one search per place added. So the right to store the result matters more than the price.

| Provider | Free use | May we store the location? | Through our server? |
|---|---|---|---|
| **Geoapify** | Shares the 3,000 daily credits; 1 per search | Yes, with the data credit | Storing is allowed, so caching results is too |
| LocationIQ | 5,000 a day with a link to them | Response data can be stored; raw responses for 48 hours on the free plan | Yes within those limits; tiles may not be cached on a server |
| Stadia Maps | 20 credits each | Only from the Standard plan, $80 a month | **No:** proxying and server caching are forbidden |
| Mapbox | 100,000 a month, temporary use only | Only as "permanent" requests, $5 per 1,000 with no free amount | Only permanent results |
| Google | 10,000 a month | Restricted | Restricted |
| MapTiler | Not for commercial use | Not checked for single searches | **No** for map content |
| Nominatim (now) | One a second for the whole app | Yes, under the open data licence | Recommended by them |

## Coverage in Sri Lanka

Twelve searches were tried on 2027-01-02, including one in Sinhala and one in Tamil, such as Nine Arch Bridge, Ministry of Crab, Arugam Bay and සීගිරිය:

- **Nominatim** returned a result for all 12.
- **Photon**, another search built on the same data, returned 11; it missed the Tamil one.

Results were compared by name, not on the ground. Geoapify uses OpenStreetMap among its sources, so similar coverage is likely but **not tested**: that needs an account. Google's and Mapbox's coverage was not tested either.

## How the switch would work

1. **Setting:** a small public-read table in Supabase holds the tile address, credit text, highest zoom and whether to darken the tiles. The app keeps the last good copy, and falls back to a built-in default. This is a production database change, so it needs approval.
2. **Tiles:** requests go straight from the phone to the provider. The key is therefore visible in the app's traffic, which is normal for tiles; use a key that can be replaced from the setting, on a plan that can't run up a bill.
3. **Address search:** a Supabase Edge Function holds the search key, requires a signed-in user, limits requests and caches repeats. The provider changes there, without touching the app.
4. **Credits:** the credit shown on each map comes from the setting, so it always matches the provider.

## Not checked

- HERE: its pricing page couldn't be read automatically.
- Geoapify's map appearance, speed from Sri Lanka and search quality: these need a key.
- Real tile use per session in this app.

## Sources

- OpenStreetMap: [tile policy](https://operations.osmfoundation.org/policies/tiles/), [Nominatim policy](https://operations.osmfoundation.org/policies/nominatim/)
- Geoapify: [pricing](https://www.geoapify.com/pricing/), [credits per request](https://www.geoapify.com/pricing-details/), [storing results](https://www.geoapify.com/geocoding-api/), [terms](https://www.geoapify.com/term-and-conditions/), [map styles](https://apidocs.geoapify.com/docs/maps/map-tiles/)
- Stadia Maps: [pricing](https://stadiamaps.com/pricing/), [terms](https://stadiamaps.com/terms-of-service/)
- MapTiler: [pricing](https://www.maptiler.com/cloud/pricing/), [terms](https://www.maptiler.com/terms/cloud/)
- LocationIQ: [pricing](https://locationiq.com/pricing), [terms](https://locationiq.com/tos)
- Mapbox: [pricing](https://www.mapbox.com/pricing), [geocoding](https://docs.mapbox.com/api/search/geocoding/)
- Google: [pricing](https://developers.google.com/maps/billing-and-pricing/pricing), [tile rules](https://developers.google.com/maps/documentation/tile/policies), [places rules](https://developers.google.com/maps/documentation/places/web-service/policies)
- OpenFreeMap: [overview](https://openfreemap.org/), [terms](https://openfreemap.org/tos/). Protomaps: [downloads](https://docs.protomaps.com/basemaps/downloads)
