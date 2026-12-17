# Fullscreen Menus

Fullscreen Menus makes World of Warcraft Forever easier to play from the couch. It enlarges and centers menus against a dark backdrop, then restores the surrounding interface when you close them. Use your usual controller, keyboard, or mouse shortcuts.

## Highlights

- Read menus and see all your bags from across the room.
- Switch between inventory and a bank, shop, mailbox, or trade without ending the interaction.
- Try on quest rewards and shop items before you choose or buy them.

## Features

### Menus and inventory

- Open Character, Player Spells, the map, or bags with the usual shortcuts. Both separate and combined bags fit the screen.
- Attached panels open alongside the main menu. Switching tabs keeps the window steady.
- Edit action bars from the spellbook while keeping your place.
- Read letters and items, split stacks, and confirm transactions in the game’s own dialogs.

### Controller shortcuts

- Use **L2/R2** to switch between supported views. **L1/R1** keep their usual functions.
- At the bank, press **Square** to withdraw the selected stack or **R3** to tidy the active bank.
- In a player trade, **Square** presses the visible Trade button. Switching views preserves your offer.
- Press **Circle/Back** or **Escape** to close the menu and end the interaction.

### Conversations and equipment previews

- See your character and the NPC during conversations, quests, training, and shopping. Characters gesture as dialogue changes.
- Move the right stick left or right to rotate both models.
- Highlight wearable gear and press **Triangle** to preview it. Press it again on the same item to reset the preview.
- Press **R3** on a quest reward to hide or show its tooltip and equipment comparisons together.

## Getting started

Place the `FullscreenMenus` folder in `Interface/AddOns` and enable **Fullscreen Menus** in the AddOns list. Restart the game if the addon is missing. Use `/fullscreenmenus` to toggle your bags.

**EnhanceQoL users** — Fullscreen Menus disables the EnhanceQoL Bags module. Reload the UI if prompted. To switch back, disable Fullscreen Menus and re-enable EnhanceQoL Bags.

See the [reference](Reference.md) for controller tips and layout limitations, or the [changelog](CHANGELOG.md) for release notes.

## Architecture

- [FullscreenMenus.toc](FullscreenMenus.toc) sets the load order. [Bindings.xml](Bindings.xml) declares the inventory shortcut.
- [Integration.lua](Integration.lua) handles input and events. [Menus.lua](Menus.lua) discovers native menus.
- [UI.lua](UI.lua) fits menus, [NativeBags.lua](NativeBags.lua) arranges bags, and [ConversationModels.lua](ConversationModels.lua) displays characters.

## Maintenance and license

This is an owner-maintained project. External pull requests are not accepted.

The project is licensed under the [MIT License](LICENSE). World of Warcraft and third-party addon names belong to their respective owners. References to game-provided artwork and APIs do not grant rights to those external assets.

## Repository Rules

- Follow the global Codex rules in addition to these repository-specific instructions.
- Do not add tests to this repository.
- Enclose all debug logs and diagnostic code, including calls, hooks, timers, state, and cleanup, in `--@alpha@` / `--@end-alpha@` markers. Verify marker usage against [CurseForge's packaging requirements](https://support.curseforge.com/support/solutions/articles/9000197910-repository-keyword-substitutions) so diagnostics run only in source and alpha builds and are commented out in packaged beta and release builds.
- Retain useful alpha-only diagnostics after troubleshooting when needed.
- Always reuse shared spacing constants for layout gaps instead of duplicating literal spacing values.
- Target the installed Forever beta interface version; use native handlers for inventory actions and retain native transaction confirmations.
- Search WoW UI source when needed: https://github.com/Gethe/wow-ui-source
- Keep category and discovery logic independent of rendering, and document each module's purpose.
- Use native item textures, the native player-model preview, and simple shapes; do not add generated artwork.
- Keep runtime data, personal information, and local temporary files out of Git.
- Keep README.md as a relative symlink to AGENTS.md; maintain a concise Architecture section there locating core and main files, without a separate architecture document.
- Obtain explicit manual confirmation before every commit and every push.
- Do not launch WoW, build applications, or take screenshots without an explicit request or approval.
