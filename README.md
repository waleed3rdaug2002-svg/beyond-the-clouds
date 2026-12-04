# Beyond the Clouds

Open **Beyond the Clouds.rbxl** in Roblox Studio, press **F5**, then choose **Play**. The place includes the native terrain, scenery, cameras, physics platforms, menus and game scripts. The amber waylights lead from Fernwood Gate to the summit bell. Each trail also has a side path with a view to record in the field journal.

## Open the place

1. Install Roblox Studio on Windows or macOS if needed, launch it and sign in with your Roblox account. [Roblox Studio setup](https://create.roblox.com/docs/studio/setup)
2. Use **File → Open from File** and choose **Beyond the Clouds.rbxl** in this folder. In Explorer, expand **Workspace → Beyond the Clouds** to inspect the five environments. Select **Test / Play** to spawn an avatar.
3. Choose **Play** on the field-guide cover. Cross Otter Ford and stand beside the next amber waylight. The checkpoint notification and the arrow in the upper-left corner identify your route. **Journal → Settings → Return to last checkpoint** brings you back if you wander.
4. For a saved account journal, use a published test experience as described under **Saving and badges**. An unpublished file supports the complete journey in one session.

## The trails

| Trail | Main crossing | Off the main route |
| --- | --- | --- |
| Emerald Forest | Cross a ford, follow a cedar bridge and balance on a fallen tree. | Firefly Hollow, butterflies, canopy swifts and a riverside campfire. |
| Waterfall Valley | Climb limestone shelves beside a split cataract and traverse a suspension bridge. | Walk through the water curtain into the Listening Cave. |
| Sky Islands | Ride a drifting stone and a suspended gondola between islands. | Cloudwatcher's Perch overlooks the low cloud banks. |
| Crystal Mountains | Cross icy plates, follow the narrow ridge and climb the ochre-marked rock faces. | Enter the Snowline Refuge or find the Blue Lantern crystal chamber. |
| Heaven's Summit | Cross the blossom gardens and follow the last timber bridge to the bell. | The Dawn Observatory, paired seats and a panoramic summit celebration. |

The route has **25 checkpoints, 15 memory crystals, five hidden views and 40 individual seats**. Each trail opens when you reach the previous trail's fifth checkpoint. Walk across the connecting bridge to continue. Trail Selection lets you revisit any unlocked trailhead. Your best progress survives revisits. A full journal records 20 checkpoint advances, all 15 crystals and all five views.

## Controls

| Action | Keyboard and mouse | Touch |
| --- | --- | --- |
| Move and look | WASD and the usual Roblox camera | Thumbstick and drag |
| Sprint | Hold Shift | Toggle **Sprint** |
| Jump and double jump | Space, then tap Space again in the air | Tap the normal jump button again, or use **Climb / ×2** |
| Catch a ledge | Move toward a marked ledge while descending. Jump to mantle. Left Ctrl releases the grip. | Face the ledge and move forward. Tap jump or **Climb / ×2** to mantle. |
| Wall jump | Face an ochre-striped wall and jump while airborne | Use jump or **Climb / ×2** at the wall |
| Collect, sit or record a view | Use the nearby interaction prompt. Jump to stand. | Tap the prompt. Jump to stand. |
| Journal and equipment | J or **Journal** | **Journal** |
| First-person view | V, or change **Camera** in Settings | **Settings → Camera** |
| Photo mode | P or **Photo** to enter. P to return. | Tap **Photo** to enter. Tap with two fingers to return. |

Gamepad uses the standard stick controls, A for jump, left-stick click for sprint, Y for the journal and B to leave a page, photo mode or the finale. The Roblox emotes menu is available during normal play. Player-list columns show each hiker's current trail and exploration percentage. [Roblox emotes](https://create.roblox.com/docs/characters/emotes)

The river-wisp cosmetic unlocks at three crystals. The survey compass unlocks at two recorded views. Equip either in Settings. Music and nature have separate volume controls. Light, Balanced and Cinematic settings change shadows, effects and particle density. Camera, graphics and volume preferences apply to the current visit. Equipment choices are saved with your journal.

## Edit with Rojo

The included place is ready to play on its own. For source development, install Rokit and run the following commands from this folder. The manifest pins Rojo 7.7.1 and Lune 0.11.2. The official Rojo release also supplies a standalone CLI. [Rojo installation](https://rojo.space/docs/v7/getting-started/installation/) · [Rokit](https://github.com/rojo-rbx/rokit)

```powershell
rokit install
rojo plugin install
rojo build default.project.json -o "$env:TEMP\Clouds-development.rbxl"
rojo serve default.project.json
```

Open **Clouds-development.rbxl** in Studio. In **Plugins → Rojo**, connect to the server, normally at **localhost** port **34872**. Review the sync preview and connect. Press Play to generate the landscape from the current source. Stop and start the playtest after changing terrain, server startup or character scripts. The development build starts with an empty Workspace landscape so changed generators take effect on the next run. The packaged release already contains editable scenery. [Roblox's Rojo workflow](https://create.roblox.com/docs/projects/rojo)

### Project layout

| Studio location | Source | Responsibility |
| --- | --- | --- |
| Workspace | Release snapshot or generated at startup | Native Terrain, clouds, trail models, seats, prompts, physical platforms and spawn |
| ReplicatedFirst | `src/first` | Loading screen and handoff to the field guide |
| ReplicatedStorage | `src/shared` and `default.project.json` | Trail definitions, coordinates, tuning, audio, badge IDs and the two network events |
| ServerStorage | `src/world` | Terrain sculpting, trails, vegetation, architecture and crossing builders |
| ServerScriptService | `src/server` | Character placement, checkpoint order, unlocks, server-owned movers, rewards, equipment and persistence |
| StarterPlayerScripts | `src/client` | Controls, HUD, cameras, streamed wildlife, weather and per-player sound mix |
| StarterGui, SoundService, Lighting | `default.project.json` | Persistent journal ScreenGui, sound groups, realistic lighting, atmosphere and post-processing |

Edit `src/shared/Atlas.luau` for station coordinates, route order, weather, rewards and audio. The trail frames form a continuous arc, so the sample coordinate offsets move with each trail. `World.open` checks checkpoint terrain collision and reconnects the packaged prompts, platforms and sounds at startup. A source-only build generates them with the same seed. Keep existing trail, checkpoint and crystal indices stable when updating a published experience because saved journals use those indices.

## Build and verify

Run these commands from the project folder. The second command writes a new editable release. The third reopens it, checks the interaction bindings, compares the native terrain to the source and reruns the suite.

```powershell
$rawPlace = Join-Path $env:TEMP "Clouds-source.rbxl"
rojo build default.project.json -o $rawPlace
lune run tests/verify.luau $rawPlace "Beyond the Clouds - rebuilt.rbxl"
lune run tests/verify.luau "Beyond the Clouds - rebuilt.rbxl"
```

The first development milestone built and checked Emerald Forest on its own. Its five checkpoint floors, three crystals, hidden view, eight seats, sequence checks and save merges passed before the four upper trails were added.

The delivered place reopened with **137,607 occupied terrain voxels** matching the generator. Its Rojo server completed a local sync handshake and served the project tree. The terrain encoder also reproduced the native terrain bytes in Rojo's reference fixture. [Rojo terrain fixture](https://github.com/rojo-rbx/rojo/tree/master/test-projects/terrain)

The complete headless suite checks the following.

- Luau compilation and Roblox instance construction across all five biomes.
- Walkable surfaces beneath every checkpoint, 21 static crossings and trail links under a single-jump model, and both boarding positions of all three moving platforms.
- Sprint, double-jump limits, wall jumps and the ledge-grab-to-mantle transition using simulated input and ray hits.
- Independent player journals, ordered unlocks, duplicate collections, achievements, reward thresholds and completion at 100%.
- Unavailable stores, failed reads, write retries, overlapping saves, stale data merges, final saves and rejoining using a simulated data store.
- Menu actions and layout bounds on desktop, portrait phone, landscape phone and tablet. It also checks locked travel buttons, Settings, Credits, photo and finale visibility.
- Native terrain serialization, collision-index round trip, collectible references and bench prompt bindings in the exported place. The packaging helper writes four-stud Roblox terrain in SmoothGrid and PhysicsGrid format. [Terrain serialization reference](https://github.com/TamedTornado/RobloxToolchain/blob/master/docs/terrain-format.md)

### Studio playtest

Studio must be signed in for the engine tests. Run this PowerShell example against the included local file. The runner adds temporary test scripts in its own session, starts a solo test and then requests two clients. It checks the actual character spawn, initial field-guide screen, terrain raycasts and locked-trail rejection. Results appear in the output log. [Studio command-line interface](https://create.roblox.com/docs/studio/cli)

```powershell
$studio = Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions\*\RobloxStudioBeta.exe" |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
$place = (Resolve-Path "Beyond the Clouds.rbxl").Path
$test = (Resolve-Path "tests/studio.luau").Path
$result = Join-Path $env:TEMP "beyond-the-clouds-studio.log"
& $studio.FullName --task RunScript --localPlaceFile $place --runScriptFile $test --outputFile $result --quitAfterExecution
```

For hands-on acceptance, leave Studio's Output panel open and check these experiences.

| Studio check | What to look for |
| --- | --- |
| Solo traversal | Walk Otter Ford, double jump, use the fallen log, then reset the avatar. The last checkpoint should face the next crossing. At the mountain, test the ledge grab, mantle, release and wall jump with your avatar. |
| Shared physics | Choose **Server & Clients**, select two clients and press **F7**. Board a gondola together, sit on adjacent seats and collect the same crystal independently. Reset one player and check both journals. |
| Device input | In Device Emulator, try phone landscape and tablet. Use the native jump control, the extra climb button, the scrolling journal, first-person mode and the two-finger photo exit. Check frame rate on an actual phone. |
| Environment | Listen for the river, waterfall, birds and piano. Weather advances every 92 seconds. A full day lasts 24 minutes. Check fog and snow in the pass, falling petals in the garden and shadows across graphics settings. |
| Finale | Reach the summit bell in order. Check the bell, camera sweep, petals, skip button, return of movement and the journal's completion award. |

The delivered build passed the headless checks. The Studio launch reached the Roblox account sign-in screen. In-engine physics, rendered appearance, audio playback, physical-device performance and live multiplayer still need a signed-in run. [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes)

## Saving and badges

The server stores a profile per Roblox user ID in **BeyondTheClouds_Journal_v1**. It saves dirty journals every 60 seconds, on departure and at shutdown. Updates preserve the furthest checkpoint in each trail and the union of discovered items. The most recent cursor and equipment settings determine where the hiker resumes. A failed profile read gives the player a session journal and protects the previous cloud record.

1. Publish a private test copy. For Studio persistence testing, open **File → Experience Settings → Security**, enable **Enable Studio Access to API Services**, and save. Roblox uses the same backing store for Studio and live play within that experience. [Roblox data stores](https://create.roblox.com/docs/cloud-services/data-stores)
2. Join with a real account, collect a crystal, reach a checkpoint, leave and rejoin. Check the spawn, crystal count, unlocked trails and equipment. Simulated local clients with nonpositive user IDs use session journals.
3. The four journal achievements work immediately. To award official inventory badges, create enabled badges for the same experience in Creator Dashboard and copy their asset IDs into **Atlas.badgeIds**. The fields are `firstLight`, `wanderer`, `collector` and `summit`. Rebuild or sync, then test in the published copy. Eligible returning players also receive configured badges. [Roblox badges](https://create.roblox.com/docs/production/publishing/badges)

## Publish

Open the verified release in Studio. Choose **File → Publish** and select the intended creator and experience. Use **Beyond the Clouds** as the title. Save, invite testers and complete the signed-in checks above. To release more widely, use the publishing flow and choose the audience in **Creator Dashboard → Publish settings → Manage Audience**. Roblox displays the applicable account and content requirements for that audience. [Publish a Roblox experience](https://create.roblox.com/docs/production/publishing/publish-games-and-places)

## Audio credits

All terrain, vegetation, structures, crystals, gear and wildlife are procedural Roblox geometry. The following audio streams from the Roblox Creator Store. Asset IDs are centralized in `Atlas.audio`.

- Piano score by APM Music. [Secret Waterfall](https://create.roblox.com/store/asset/1843514537/Secret-Waterfall)
- Forest birds and wind by Pro Sound Effects. [Morning Forest Birds 6](https://create.roblox.com/store/asset/9116970949/Morning-Forest-Birds-6-SFX) · [Leaves Rustle Wind Blowing Through Trees 1](https://create.roblox.com/store/asset/9116258071)
- River and waterfall recordings by Pro Sound Effects. [Waterfall Cu Stream Above 2](https://create.roblox.com/store/asset/9120550731/Waterfall-Cu-Stream-Above-2-SFX) · [Waterfall Steady Stream 1](https://create.roblox.com/store/asset/9120552550/Waterfall-Steady-Stream-1-SFX)
- Summit celebration bell by Pro Sound Effects. [Bell Rings 4](https://create.roblox.com/store/asset/9113420776)
