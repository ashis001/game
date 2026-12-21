# Play Console: what to enter

These answers are for a first release with **no ads and no real-money purchases**. The current game still has test ads and test purchases, so they are only true after those are removed. If you add real ads or purchases, the rows marked * change.

## Store listing
| Field | Use |
|---|---|
| App name (max 30) | `text/app_name.txt` |
| Short description (max 80) | `text/short_description.txt` |
| Full description (max 4000) | `text/full_description.txt` |
| App icon | `graphics/icon_512x512.png` |
| Feature graphic | `graphics/feature_graphic_1024x500.png` |
| Phone screenshots | `screenshots/phone/` (8) |
| 7-inch tablet screenshots | `screenshots/tablet_7inch/` (8) |
| 10-inch tablet screenshots | `screenshots/tablet_10inch/` (8) |
| App or game / category | Game / Role Playing |
| Contact email | yours (shown publicly) |

## App content
| Question | Answer |
|---|---|
| Privacy policy | Web link to `privacy_policy.html`, after you fill in the [brackets] and put it online |
| Ads * | No |
| App access | All features available without special access |
| Target age | 13-15, 16-17, 18+ |
| Data safety: collects or shares user data? * | No |
| Advertising ID * | No |
| Government, financial, health, news app | No |

## Content rating questionnaire (category: Game)
Google's questions decide the final rating. The facts:
- Violence: yes, cartoon fantasy fighting with swords and magic against skeletons. No gore. The screen edge turns red at low health.
- The story implies that the parents die. It is not shown.
- Sex, nudity, bad language, drugs, gambling: none.
- Chat, user content, location sharing: none.
- Digital purchases with real money *: no.

## Checked in the current APK (version 1.0.0, code 1)
- App ID `org.realmofshadows.game`. **It can never be changed after the first upload.**
- Target API 36, 64-bit ARM, 16 KB page size supported.
- Only permission: vibration.

## Still needed before upload
1. Remove the test ads and test purchases, or connect real ones.
2. Put the new icon in the game (files are in `graphics/launcher/`).
3. Create your upload key and keep a backup of the file and password.
4. Install Godot's full Android build files, then export a signed **.aab**. Play does not accept the test APK for a new game.
5. Test that build on a real Android phone.
6. If you use a personal developer account created after 13 November 2023: run a closed test with at least 12 testers for 14 days in a row, then apply for production.
7. Confirm that your ElevenLabs and Google AI Studio terms allow the voices, music and sounds in a commercial game.
