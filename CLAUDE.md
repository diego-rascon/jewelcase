# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Jewelcase is a Flutter music player client for **Navidrome** servers, speaking the Subsonic/OpenSubsonic REST API. One codebase targets Windows, macOS, Linux, Android and iOS. It should stay simple and lightweight: Flutter only, no C++ or Rust of our own, and a library only when it deletes more code than it adds.

## Commands

```sh
flutter pub get
flutter run -d windows                 # or macos, linux, android, ios
flutter analyze                        # flutter_lints + stricter rules in analysis_options.yaml
flutter test                           # all tests, including the architecture rules
flutter test test/session_test.dart --plain-name "falls back to HTTP"   # single test
dart format lib test tool              # 120 columns (formatter.page_width in analysis_options.yaml)
dart fix --apply                       # sorts imports, drops redundant arguments
flutter test tool/generate_icons.dart  # regenerate every platform's app icon
```

The disc logo is drawn in code by `DiscPainter` (`lib/shared/widgets/brand/disc_logo.dart`), used both in the app (`DiscLogo`) and by `tool/generate_icons.dart`. To change the icon, edit the painter and rerun the generator; don't edit the icon PNGs or `.ico` by hand. The generator redraws each existing icon file at its current size. It also writes the Android adaptive-icon layers used by `mipmap-anydpi-v26/ic_launcher.xml`.

`analysis_options.yaml` turns on `unawaited_futures` and `discarded_futures`: a fire-and-forget future must handle its own errors and be wrapped in `unawaited(...)`. It also requires package imports (`package:jewelcase/...`, never relative), sorted (`dart fix --apply` sorts them).

Platform requirements:
- Windows: plugin builds need Developer Mode turned on, for symlink support.
- Linux: needs `libmpv-dev` and `libsecret`.

The app ID is `app.jewelcase.player` on every platform; the Dart package is `jewelcase`.

## Code rules

These hold everywhere. `test/architecture_test.dart` checks the mechanical ones, so `flutter test` fails when one is broken.

- **One concept per file**, named after it. Private helpers live beside their only user. No file over 300 lines; split before it gets there.
- **No repetition, but no premature abstraction**: the third copy of something gets extracted, not the second. Before writing a widget, helper or constant, look for one in `shared/` (catalogue below).
- **Libraries over hand-rolled code** when they delete more than they add: `collection` (stable `mergeSort`, `firstWhereOrNull`), `async` (`AsyncCache`), `infinite_scroll_pagination` (paged lists), `path_drawing` (SVG paths). Flutter's own APIs first (`CallbackShortcuts`, `listEquals`, `Flex.spacing`, `BackdropGroup`).
- **No literal style values**: every color, spacing, radius, duration, shadow, alpha and icon size comes from a design token (below). A size only one component uses is a named `static const` on that component, never an inline number.
- **One way to branch by device** (below): no `defaultTargetPlatform`, `Platform.is…` or width comparisons outside `lib/shared/platform/`.
- UI files import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.
- Icons are Lucide, never Material's `Icons` (see "Icons").
- Every user-triggered API or player call goes through `guarded()` (or `playFrom()`, which uses it).
- Keep decisions in pure functions (`shared/utils/`) and test them there; widgets and controllers that need a platform aren't unit-tested.
- When a rule here changes, or a new convention is set, update this file in the same change.

## Structure

```
lib/
  main.dart            bootstrap: create the controllers, wire them, runApp
  app/                 composition root; may import anything
    app.dart           JewelcaseApp and the login/shell gate
    routes.dart        the route table: AppRoute → page, Destination → root screen
    shell/             AppShell, sections, sidebar, phone bottom bar, queue sidebar, shortcuts
  shared/              used by two or more features; never imports features/ or app/
    api/               SubsonicClient, ServerCredentials, SubsonicException
    models/            one immutable model per file, json helpers, enums
    state/             the app-wide ChangeNotifiers (session, player, favorites, playlists)
    services/          non-UI helpers: library repository, preferences, scrobbler, art colors, media session
    navigation/        Destination, AppRoute, NavController
    platform/          Breakpoints, WindowLayout, Device
    theme/             app_theme and every design token
    utils/             pure functions: format, compare, sorting, library order, paging, playback rules
    actions/           context-taking flows: guarded, play, queue, playlist, entity menus
    menus/             MenuAction, popup menu, action sheet, MoreButton, ContextMenuRegion
    dialogs/           promptText, confirm
    widgets/           building blocks, by kind: layout, feedback, media, songs, controls, detail, icons, brand
  features/<name>/     one folder per feature, with only the subfolders it needs:
                       screens/ widgets/ services/ (state/ utils/ when a feature needs them)
    auth, home, search, albums, artists, songs, genres, playlists, library, settings,
    player (widgets/, now_playing/, queue/)
```

Where new code goes:
1. Used by one feature → in that feature's folder.
2. Used by a second feature → move it to `shared/` (the right kind folder).
3. Opening another feature's page → add or use an `AppRoute` (`shared/navigation/app_route.dart`), map it in `app/routes.dart`, and call `context.open(route)`. Features never import another feature's `screens/`; they may import another feature's `widgets/` (the shell uses the player's). The architecture test enforces both import rules.
4. A new section → a `Destination` value plus its root screen in `rootFor` (`app/routes.dart`).

## Design tokens (`lib/shared/theme/`)

| Token | Use |
|---|---|
| `Palette` | Every raw color. Only the theme, shadows and scrims use it directly. |
| `ColorScheme` + `ColorTokens` | What widgets use: `context.colors.primary`, `.onSurfaceVariant`, `.hoverFill`, `.hoverFillOpaque`, `.selectedFill`, `.toggledFill`, `.secondaryContent`, `.tertiaryContent`, `.separator`. |
| `Opacities` | Alpha levels, applied through `ColorTokens`. |
| `Space` | 4px scale: `xxs` 2, `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 20, `xxl` 24, `xxxl` 32, `huge` 40; `section` between page sections; `rowInset` for list rows. |
| `Radii` | `xs` 4, `sm` 8 (row covers, menu rows), `md` 12 (cards, rows, fields, page covers), `lg` 16 (floating player, Now Playing art, settings groups), `xl` 20 (sheets, panels), `full` (chips, pills). |
| `Motion` | `fast` 150ms (hover, fades, icon swaps, popups), `medium` 250ms (panels, switchers), `slow` 400ms (page-sized moves, tints), `crossfade` 600ms (Now Playing art); curves `enter`, `exit`. |
| `Shadows` | `sm` cards, `md` the floating player, `lg` big covers, `glow(color)`. |
| `IconSizes` | See "Icons". |
| `Sizes` | Fixed sizes shared by several components: `rowArt`, `avatar`, `button`, `compactButton`, `largeButton`, `sidebarWidth`, `queueWidth`, `headingRow`, `fieldMaxWidth`, `readableWidth`. |
| Text | `context.text.<style>` for the theme's text styles, `context.mutedText.<style>` for the same in the muted color. Weights and sizes come from the theme (`buildTheme`); widgets don't set `fontSize`. |

Component styles (buttons, chips, fields, app bars, sheets, menus) are set once in `buildTheme()`; widgets don't restyle them. Read the theme through `context.theme`, `context.colors` and `context.text` (`theme_context.dart`), not `Theme.of`.

The theme is dark-only and neutral: white and untinted grays in the spirit of Apple's dark mode, with white as the accent. Content sits on `surface`; chrome (the sidebar, the phone tab bar) uses the one-step-lighter `surfaceContainerLow`. Don't add hues; red is reserved for errors. Only Now Playing and the album and playlist page headers take colors from the art (`ArtTinted`, `ArtPalette` in `theme/art_palette.dart`). `ArtTinted` hands its builder an `ArtPalette`: an `accent` scheme (null for art without real color, which keeps white accents) and a `glow` (the accent, or the average color of colorless art's lit parts). `DetailPage(tintCoverId: ...)` puts the glow in a gradient down the header and makes the accent the `primary` of the Play, Shuffle and action buttons and the subtitle. Now Playing wraps itself in `nowPlayingTheme()`: the art's scheme with white `onSurface`, so its widgets use the same tokens as everywhere else. Cover colors are quantized in a background isolate (`ArtColors`).

## Device and layout (`lib/shared/platform/`)

- `context.layout` (`WindowLayout`): `wide` (from `Breakpoints.wide`, 840: sidebar and player bar; below it, bottom tabs and mini player), `fitsQueueSidebar` (from `Breakpoints.queueSidebar`, 1140), `gutter` (page padding), `width`, and `pick(phone:, wide:)` for values that differ. Code without a layout context (controllers, event handlers) uses `WindowLayout.ofWindow()`; `NavController` does.
- `Device`: `isDesktop`, `hasHover` (show hover-only affordances; touch devices show them always), `hasHardwareVolume` (no volume slider).
- Layout follows the window, capabilities follow the device: a wide Android tablet gets the wide layout and the touch behavior.

## Architecture

**Wiring (`lib/main.dart`):** four long-lived `ChangeNotifier`s from `shared/state/` are created before `runApp` and provided through `provider`: `SessionController`, `PlayerController`, `FavoritesController`, `PlaylistsController`. `Preferences` (loaded before `runApp`), `LibraryRepository` and `NavController` (built with `pageFor` from `app/routes.dart`) are provided too. A listener on the session calls `attach(client)` on the player, favorites and playlists controllers whenever sign-in state changes. That's how the current `SubsonicClient` reaches them; they never read the session directly. `_Gate` (`app/app.dart`) shows the login screen or `AppShell`, keyed by `ServerCredentials.accountKey`, so switching accounts rebuilds all UI state.

**Session (`shared/state/session_controller.dart`):**
- Owns the client (`client`, or `clientOrNull` for code that runs signed out), the selected library (`libraryId`, persisted through `Preferences`) and the credentials (in `flutter_secure_storage`).
- `signIn` tries HTTPS first. It falls back to HTTP only when `isLocalNetworkHost()` (`shared/utils/local_network.dart`) is true, or when the user typed `http://` themselves. Don't widen this: a silent downgrade on a public host would send the token in cleartext.

**Settings:** every shared_preferences key lives in `Preferences` (`shared/services/preferences.dart`); nothing else touches shared_preferences. It wraps one `SharedPreferencesWithCache`, loaded once in `main()` (`Preferences.load()`), so reads are synchronous getters; add a new key to its `allowList`. Widgets get it with `context.read<Preferences>()`.

**API layer (`shared/api/`):**
- `SubsonicClient` is a stateless, thin wrapper over `http`. Every request carries token auth params (`u`, `t`, `s`, `v`, `c`, `f=json`). Lists go through `_list` (the `response[outer][inner]` shape) and objects through `_object`.
- Browse methods take an optional `musicFolderId` (the library). Callers pass `session.libraryId`; `null` means all libraries.
- `_get` unwraps `subsonic-response` and turns every failure into a `SubsonicException`. A non-null `code` means the server was reached but rejected the request.
- Never put a request URL or `$e` of an `http.ClientException` into a message: URLs carry the auth token.
- Models (`shared/models/`) are plain immutable classes with `fromJson`, using the helpers in `json.dart`. Use `jsonList()`: Subsonic returns a single object instead of a one-element list when there is only one result.
- `coverUrl`/`coverCacheKey` snap sizes to `SubsonicClient.coverSizes` (150/400/800). This keeps the number of resized copies per cover small. It depends on the salt being fixed per session, so URLs stay stable.
- Widgets never call the client: they read through `LibraryRepository` (`shared/services/library_repository.dart`, `context.read<LibraryRepository>()`). It passes the selected library to every browse request, so callers don't. It also fetches the songs behind each playable thing (`albumSongs`, `playlistSongs`, `favoriteSongs`, `randomSongs`, `songsOfAlbums`). It caches the lists several screens share with `AsyncCache`: every album (Genres, the phone Library overview), the artists and the playlists. The caches reset when the account or library changes, the playlists' also when `PlaylistsController` changes one, and `refresh()` (pull-to-refresh) drops them all. Only `CoverArt` (to build image URLs) and the wiring in `main.dart` use the client directly; changes go through the controllers.
- `streamUrl` encodes the auth params once per client: starting a whole-library queue builds a URL per song.

**Playback (`shared/state/player_controller.dart`):**
- `PlayerController` wraps a just_audio `AudioPlayer`. Each `AudioSource` is tagged with a `_QueueItem` (its `Song` plus its position in the unshuffled order), and the queue is always derived from the player's sequence state. Don't add a parallel queue list.
- Shuffle is the controller's own mode (`_shuffle`): it reorders the sources after the current one, and turning it off restores their unshuffled order (`unshuffledOrder()`). The queue is therefore always in play order. Never enable just_audio's shuffle mode: on Windows/Linux, just_audio_media_kit passes it to mpv, which reorders its own playlist and desyncs from just_audio. Queue edits never move songs before the current one, because just_audio publishes the new sequence before the platform reports the new index.
- Insert into the queue by appending and then moving (see `playNext`): just_audio_media_kit's insert-at-index leaves the songs at the end of mpv's playlist.
- `songs` and `upNext` are cached and rebuilt only when the sequence changes. just_audio re-emits sequence state on every playback event, so the controller notifies listeners only for visible changes.
- In widgets, use `context.select` for the specific fields shown rather than `watch` on the whole controller. This goes for every controller, including `NavController`.
- Scrobbling (`Scrobbler`): a new play is a new current source, or a repeat-one loop (detected through `positionDiscontinuityStream`). Each play sends "now playing", then a submission at `scrobbleThreshold()`: half the track or 4 minutes.
- `JewelcaseAudioHandler` (`shared/services/media_session.dart`, audio_service) mirrors player state to the OS media session. It's a no-op where unsupported. Windows support comes from `audio_service_win` (SMTC: media keys and the media flyout). `windows/CMakeLists.txt` builds that plugin as C++20, because recent MSVC rejects the C++17 coroutine headers that C++/WinRT uses.
- On Windows and Linux, just_audio uses the `media_kit` (libmpv) backend via `JustAudioMediaKit.ensureInitialized()`.

**Favorites and playlists:**
- `FavoritesController` holds the single set of starred IDs across all libraries, so every star icon stays in sync. Toggles are optimistic and roll back on error.
- Playlist changes go through `PlaylistsController`, which bumps `revision` after each successful change. Views that list playlists use that revision as an `AsyncView` dependency.
- The server removes playlist songs by position. `PlaylistDetailScreen` therefore blocks further removals until the list has reloaded.
- Real playlists and the automatic "Favorite songs" playlist share one page, `SongListPage` (`features/playlists/widgets/`): its header, then the songs under sortable column headings. Play and the menu use the sorted order; each row keeps its original position for removal.

**Navigation (`shared/navigation/`, `app/shell/`):**
- Layout is adaptive (`context.layout.wide`): a sidebar, with `PlayerBar` floating over the bottom of the content area (`PlayerBarHost`); or, on phones, bottom `NavigationBar` tabs plus `MiniPlayer` (`PhoneBottomBar`, sharing one `BackdropGroup`).
- The `PlayerBar`'s queue button toggles a queue sidebar on the right (`NavController.queueOpen`, `QueueView` in a `SidePanel`) when `context.layout.fitsQueueSidebar`. Narrower, it opens Now Playing with its queue panel instead.
- Now Playing (`features/player/now_playing/`) is a root-navigator route (`NowPlayingRoute`) that a drag can move directly (`SlideDrag`). On desktop it slides up from the bottom, with the cover as a `Hero` from the `PlayerBar`. On phones it grows out of the mini player (`NowPlayingOpener`, `RiseFromMiniPlayer`): the page rises from the mini player's position carrying a copy of it, and the real one hides until the page has closed again. Phones have no hero, because a hero flight can't follow a drag and leaves the page empty behind it. Now Playing closes itself (from a player listener, not during build) when the queue empties.
- Each `Destination` has its own nested `Navigator` (`Sections`), kept alive offstage once visited, so it keeps its history and scroll position.
- Open pages with `context.open(AppRoute)` (or `NavController.openIn(destination, route)` to switch sections first). Don't call `Navigator.push`: `NavController.open()` first closes root-level overlays such as Now Playing, then pushes into the current section. An `AppRoute.name` identifies the page on top of a section (`topRouteName`), so the sidebar can highlight the open playlist.
- On phones, Albums/Artists/Songs/Genres/Playlists (`Destination.libraryTabs`) fold into one `library` tab. `NavController.current` maps between the two layouts. `LibraryScreen` is an overview: a `Shelf` per section, most recently played first (`loadLibraryOverview`), whose heading opens the full screen (`SectionRoute`). Artists and genres have no play date, so they're ordered by their albums' (`artistsByRecentPlay`, `genresByRecentPlay`). Songs come from the last played albums, by the songs' own `played`. Playlists sort by `changed`, since the server doesn't record playlist plays.
- The wide sidebar has no Playlists item: it lists every playlist under a "Playlists" heading, each opening with `openIn(Destination.playlists, …)`.
- Genres (`GenresScreen`) are counted from every album (`LibraryRepository.allAlbums` + `genresOf()`), not taken from `getGenres`: Navidrome saves those counts at scan time, with missing albums and every library included, so they don't match the genre page (`GenreScreen`, `getAlbumList2?type=byGenre`). The genres in an album page's details line open the same page.
- There is no Favorites destination. Starred songs are the automatic "Favorite songs" playlist (`FavoriteSongsRoute`), listed first in the sidebar and on the Playlists screen. Albums and Artists have a Favorites filter instead. Starred albums can't be sorted by the server, so the Albums filter loads them all and sorts with `sortAlbums()`.
- Keyboard shortcuts (`PlaybackShortcuts`, `CallbackShortcuts`) sit above the root navigator: Space for play/pause, Ctrl/⌘+←/→ for previous/next, and the media keys. Text fields stop them from propagating.

## Building blocks (`lib/shared/`)

Reach for these before writing new UI:

- **Pages:** `PageScaffold` (title, `actions`, `header`, `slivers`, pull-to-refresh): a big title as a section's root, an app bar title when pushed, so screens never check how they were opened. `AsyncPage` is a `PageScaffold` whose content loads once. `DetailPage` (album, artist and playlist pages) with `DetailHeader`.
- **Loading:** `AsyncView` (reloads when `deps` change; `frame: AsyncView.page` for detail pages, `AsyncView.sliver` inside a scroll view). `LoadingState`, `ErrorState`, `EmptyState` (`.sliver` fills the rest of a scroll view). Paged lists: `offsetPaging()` (a `PagingController` over an offset API) with `PagedCardGrid` or `PagedRows`; wrap a paged screen in `LibraryScoped` so switching library starts it over.
- **Layout:** `Gutter` / `Gutter.box` (page gutters; `rows: true` for song rows), `CardGridSliver` and `cardGrid()`, `Shelf` (horizontal, snapping, with a `SectionHeader`), `SectionHeader`, `BottomInset` / `bottomInset()`, `SidePanel`, `Frosted`, `showListSheet`.
- **Content:** `CoverArt`, `PlaylistCover`, `FavoriteSongsCover`, `MediaCard` and its `AlbumCard`, `ArtistCard`, `GenreCard`, `PlaylistCard`, `FavoriteSongsCard`; `SongTile`, `SongRow`, `SongListHeader`, `SongCover`.
- **Controls:** `Hoverable` (every hover effect), `LinkText` (every text link), `FavoriteButton`, `DownloadButton`, `ThinSlider`, `ModeIcon`, `FavoritesFilterChip`, `FilledIcon`.
- **Actions:** `guarded()` and `toast()`; `playFrom()` / `playList()` for every play button and row tap; `queueActions()` (Play, Shuffle, Play next, Add to queue, Add to playlist…) at the start of every song, album and playlist menu; `songActions`, `albumActions`, `artistActions`, `favoriteAction`, `openAction`; `createPlaylist`, `showAddToPlaylist`; `promptText`, `confirm`.
- **Menus:** `MenuAction` with `showActionMenu`, `MoreButton` or `ContextMenuRegion`: a popup in the wide layout (`showPopupMenu`, a quick scale-and-fade), a bottom sheet on phones. Selects use `pickChoice`, which marks the current choice with a check. Don't use `showMenu`, `PopupMenuButton` or `MenuAnchor`.

## UI conventions

- Content scrolls under the floating player, so its `Frosted` blur has something to show. On desktop, `PlayerBarHost` adds the `PlayerBar`'s footprint to the content's `MediaQuery` bottom padding. On phones, the bottom bar sits in the Scaffold's `bottomNavigationBar` with `extendBody: true`, which does the same. So a screen's `SafeArea` must pass `bottom: false`, and every scroll view must end with `BottomInset()` (slivers) or add `bottomInset(context)` to its padding (box lists). `PageScaffold` and `DetailPage` do both.
- Build long lists lazily (`ListView.builder`, `SliverList.builder`, `SliverGrid.builder`). Card grids use `cardGrid()`, which already handles narrow widths.
- `SongTile` takes the list it's in and its index; a tap plays the list from there. Rows draw a hairline below themselves, and a hovered row's opaque fill reaches over the one above, so separators around it disappear without shared state. Every `SongTile` has a favorite star: always visible without hover (`Device.hasHover`), on hover or when starred otherwise. Song lists outside albums put a `SongListHeader` above their tiles; its column sorts go through `sortSongs()`, which keeps each song's original position. The server can't sort songs, so a sorted Songs screen loads the whole library first.
- Sliders (progress, seek, volume) are `ThinSlider` (`ThinSlider.large` in Now Playing): a thin bar with no handle that thickens on hover and while dragged. Don't use Material's `Slider`.
- Anything driven by the position stream sits behind a `RepaintBoundary`, as the seek bar and progress bar do, so it doesn't repaint the blurred Now Playing backdrop.
- The Download buttons and Now Playing's Lyrics button are placeholders for the layout: they do nothing until those features are built.

## Icons

- Icons are Lucide (`LucideIcons` from `package:lucide_icons_flutter/lucide_icons.dart`), never Material's `Icons`. Lucide has only outlines, so filled icons (play, pause, a favorited star) are `FilledIcon(FilledIcons.x)` (`shared/widgets/icons/`), which paints the icon's Lucide SVG path (parsed by `path_drawing`); pass `filled:` for a toggle. To fill another icon, add an entry to `FilledIcons` (and `FilledIcons.all`) with its outline glyph and its path data from lucide.dev. The icons Material widgets add themselves, like the AppBar back button, are set in `buildTheme()`'s `actionIconTheme`.
- Sizes come from `IconSizes`: `xsmall` (14) for sort arrows; `small` (18) beside a line of text and on small inline buttons (sidebar items, desktop menu rows, chips, song-row buttons, card hover buttons), centered in a `medium` slot where labels must line up; `medium` (20) for rows of buttons and song-row indicators; `large` (24, Material's default) for standalone buttons, touch lists and every other Now Playing icon; `xlarge` (32) only for Now Playing's previous, play/pause and next; `hero` (56) for empty states.
- Rows of icon buttons (the player bars, the album and playlist page actions) share one size: `smallIconButtons`, 20px icons in 40px buttons side by side, applied with an `IconButtonTheme` around the row. Buttons in such a row don't set their own `iconSize`. Small round buttons (card hover buttons, the sidebar's "New playlist") use `compactIconButtons`.

## Tests

- `test/architecture_test.dart`: the code rules above that a script can check (import layering, file size, banned APIs, style literals outside the theme).
- `test/subsonic_client_test.dart`: the API client. Tests inject `http/testing.dart`'s `MockClient` through `SubsonicClient(creds, httpClient: ...)` and assert on the request URL and query params.
- `test/session_test.dart`: sign-in rules and persistence. Uses `SessionController(await Preferences.load(), httpClient: ...)` (a fresh load per simulated app start), `FlutterSecureStorage.setMockInitialValues` and an `InMemorySharedPreferencesAsync` as `SharedPreferencesAsyncPlatform.instance`.
- `test/state_test.dart`: favorites, playlists, sorting, the scrobble threshold and the unshuffle order.
- `test/utils_test.dart`: comparators, stable sorting, `offsetPaging` and formatting.
- `test/filled_icon_test.dart`: every `FilledIcons` entry parses within the 24px grid, and `FilledIcon` draws filled or outlined.
- `test/art_colors_test.dart`: picking the accent color from a cover's quantized colors (`pickAccent`), and the scheme built from it.
- `test/popup_menu_test.dart`: popup menu placement (below or flipped above the anchor), selection and dismissal.
- `test/library_order_test.dart`: the recently-played orderings behind the phone library overview (`newestFirst` and friends).
- `test/thin_slider_test.dart`: `ThinSlider` builds valid semantics (a stepping slider must state the values it steps to, or every frame throws an assertion once accessibility is on).
- `test/shelf_test.dart`: `Shelf` snapping (`SnapToItemPhysics`, `snapOffset`): flings and drags settle on an item (or the end).

`PlayerController` itself needs a just_audio platform, so keep its decisions in pure functions (like `scrobbleThreshold` in `shared/utils/playback_rules.dart`) and test those.
