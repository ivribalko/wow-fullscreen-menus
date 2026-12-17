# Fullscreen Menus reference

See the [README](README.md) for installation and everyday controls.

## Controller tips

- **Missing view** — Triggers skip menus without a matching game binding. Open them with the mouse. When Character opens alone, press R2 to reach inventory.
- **Changing focus** — Bank and trade shortcuts apply while the service panel has focus. Switch back from inventory if the prompts disappear. Mail can stay focused on bags until the inbox loads.
- **Editing action bars** — The game takes over navigation during editing. Close the editor to resume trigger shortcuts.
- **Closing a shop** — Closing the last bag also closes the merchant. Switch views to keep shopping. Use `/fullscreenmenus native` to open inventory directly.

## Layout and previews

- If you change UI scale with a menu open, close and reopen it to fit the new size. Quest pages keep their opening position until the conversation ends.
- The game controls the fullscreen map’s size. Edit Mode and the barbershop suspend the addon’s layout.
- Combat can delay resizing protected windows and restoring hidden interface elements. Try previews and reward tooltip controls again after combat.
- Reset normally restores the equipped item in one slot. If the game cannot identify the slot, Reset restores the whole outfit. Reward tooltips return when you start another quest conversation.
- Rotating large models can clip their edges. Gestures follow dialogue text independently of voice playback. Repeated greetings can stay idle, and non-English text generally uses neutral gestures.

## Development

See [CHANGELOG.md](CHANGELOG.md) for release notes.

Forever keeps its settings in its WTF directory. Keep SavedVariables, error captures, temporary files, and generated archives outside tracked source.

Use the native `/reload` command to reload the UI. Reopen menus through their normal shortcuts after reloading.

Alpha builds retain up to 128 bank lifecycle and inventory-routing snapshots in the character's `bankDiagnostics` SavedVariables entry. These record event names, interaction types, and UI state without player or item data. Source and alpha builds also retain up to 32 Fullscreen Menus protected-action blocks in `blockedActions`, including the action name, combat state, menu mode, and Lua stack. Source and alpha builds also retain up to 16 numeric model projection snapshots in `modelProjectionDiagnostics`, including the shared camera, actor bounds and positions, and native projected ground coordinates without unit identities or item data. Source and alpha builds also retain up to 16 model-loading snapshots in `modelLoadingDiagnostics`, recording loader acceptance, actor readiness, measurement, and fit status without unit identities. A UI reload persists these captures. Diagnostic code are enclosed in `--@alpha@` / `--@end-alpha@` packager markers and excluded from packaged beta and release builds. Zipping raw source retains development behavior.

### Validation

After an explicitly requested launch or reload:

- Open and close bags independently and during bank, merchant, and player-trade interactions. Check service/Inventory switching, bank selectors, repair, buyback, money, trade acceptance, and transaction confirmations.
- Check bag fitting at different UI sizes and restoration on close and combat.
- Check Character equipment, preview, statistics, Reputation, Currency, Player Spells, Map, and discovered menus.
- Check mouse and controller navigation, Escape, and Back.
- Verify unrelated UI restores correctly and item-action dialogs remain usable. Inspect persisted error captures and debug logs for Lua errors and blocked actions.

## Releases

CurseForge's repository integration packages pushed tags. [`.pkgmeta`](.pkgmeta) defines the archive layout and changelog; the manifest uses `@project-version@` for tag-based versioning.

- Connect the repository to the CurseForge project and select tag-only packaging. Configure the webhook using the [automatic packaging instructions](https://support.curseforge.com/support/solutions/articles/9000197281). Store its token in the integration settings, never in repository files.
- Update `CHANGELOG.md` before tagging. Use `MAJOR.MINOR.PATCH-beta.NUMBER` for Beta, `MAJOR.MINOR.PATCH` for Release, and tags containing `alpha` for Alpha. Avoid `rc`, which is not a CurseForge prerelease classification.
- Complete in-game acceptance checks on Forever before a Release tag. Keep the manifest interface number aligned with Forever and verify the published file's game-version labels.
- Commit the intended source revision and push its tag only with manual confirmation. CurseForge packages that revision, substitutes the version, processes alpha markers, and submits the archive for publication and moderation.

The archive contains one `FullscreenMenus` folder supporting Forever. Repository documentation, tooling, source artwork, temporary files, and generated archives are excluded. Release notes come from `CHANGELOG.md`, rather than commit messages.
