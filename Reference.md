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

## Native UI integration

Consult the [Forever UI source](https://github.com/Gethe/wow-ui-source/tree/forever) when tracing menu behavior. Follow the game’s focus changes as panels open and close. Use native handlers for inventory actions and preserve transaction confirmations.

Use the game’s item textures, player model, and simple shapes. Avoid generated artwork. Keep menu discovery and categorization independent of how a panel is drawn.

## Diagnostics

Reproduce the issue in a source or alpha build, then use `/reload` to save the character’s diagnostic captures. Check for blocked actions and Lua errors. For inventory problems, compare focus before and after switching views. For missing characters, check whether the models loaded before investigating their placement.

Keep captures bounded and free of personal data. Useful diagnostics can stay in the source. Enclose the entire diagnostic path, including setup and cleanup, in [CurseForge alpha markers](https://support.curseforge.com/support/solutions/articles/9000197910-repository-keyword-substitutions). A raw source archive retains diagnostics.

## Release checks

- Check menu placement at different UI scales, including attached panels, quest pages, and the fullscreen map. Enter and leave combat with a menu open, then check that the surrounding UI returns on close.
- Try mouse, keyboard, and controller navigation. Check equipment previews, character tabs, spellbook editing, and dismissal with Escape and Back.
- Open bags alone and alongside the bank, shop, mailbox, and trade. Switch views and check bank tabs, repair, buyback, money, trade acceptance, and confirmation dialogs.
- Review saved diagnostics. Verify that packaged beta and release builds have no active diagnostics.

Update the [changelog](CHANGELOG.md) before tagging. Use [tag-only packaging](https://support.curseforge.com/support/solutions/articles/9000197281) with `MAJOR.MINOR.PATCH` for releases, `MAJOR.MINOR.PATCH-beta.NUMBER` for betas, and tags containing `alpha` for diagnostic builds. Check the manifest against the installed Forever client and verify the published game version.
