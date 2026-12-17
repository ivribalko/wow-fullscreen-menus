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

- [FullscreenMenus.toc](FullscreenMenus.toc) sets the load order. [Bindings.xml](Bindings.xml) declares the inventory shortcut. [Controller modules](src/controller/) handle bank and trade actions.
- [Integration.lua](src/core/Integration.lua) handles input and events. [Menus.lua](src/menus/Menus.lua) discovers native menus.
- [UI.lua](src/menus/UI.lua) fits menus, [NativeBags.lua](src/menus/NativeBags.lua) arranges bags, and [ConversationModels.lua](src/conversation/ConversationModels.lua) displays characters.

## Maintenance and license

This is an owner-maintained project. External pull requests are not accepted.

The project is licensed under the [MIT License](LICENSE). World of Warcraft and third-party addon names belong to their respective owners. References to game-provided artwork and APIs do not grant rights to those external assets.

## Repository Rules

- Target the installed Forever beta and follow the [native UI guidance](Reference.md#native-ui-integration).
- Keep menu discovery separate from rendering. Reuse shared spacing and describe each module’s purpose.
- Keep [diagnostics](Reference.md#diagnostics) limited to source and alpha builds.
- Complete the [release checks](Reference.md#release-checks) before tagging a release.
