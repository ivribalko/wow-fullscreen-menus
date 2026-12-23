# Fullscreen Menus

Fullscreen Menus makes World of Warcraft Forever easier to read from the couch. It enlarges and centers menus against a dark backdrop, then restores the rest of the interface when you close them.

## Highlights

- See all your bags at once.
- Check inventory without closing a shop, bank, mailbox, or trade.
- Watch characters react during conversations.
- Try on gear before buying it or choosing a quest reward.

## Features

### Read menus from across the room

- Open Character, Player Spells, the map, and bags with your usual shortcuts.
- Keep related panels side by side without the window shifting as you switch tabs.
- Open chat links and compare items without turning tooltips into fullscreen menus.
- Edit action bars from the spellbook without losing your place.

### Manage bags and trades

- Fit separate bags or one combined bag on screen. Use `/fullscreenmenus` to toggle bags or `/fullscreenmenus native` to open inventory directly.
- Switch between your bags and the bank, shop, or mailbox without ending the interaction.
- See your trading partner on the left and your character on the right. Check bags without clearing your offer.
- See your faction’s mailbox on the left and your character on the right while reading or sending mail.
- Read letters and items, split stacks, and confirm transactions in the game’s own dialogs.

### Follow conversations and preview gear

- See your character and the NPC while questing or training. Characters gesture as the dialogue changes.
- Shops use the space beside the merchant window for the NPC and your character’s gear preview. Switch to bags to check inventory.
- The flight master and your character stay in place behind the flight map.
- Keep quest pages in the same position throughout a conversation.
- Preview wearable rewards and shop items on your character. Hide the reward tooltip and equipment comparisons together for a clearer view.

## Controller controls

| Action | Controls |
| --- | --- |
| Cycle through supported menus outside interactions | **L2** or **R2** |
| Focus the shop, trade, bank, or mailbox | **L2** |
| Focus combined bags during an interaction | **R2** |
| Tidy bags | **R3** with combined bags focused |
| Deposit the selected stack | **Square** with combined bags focused and the bank open |
| Withdraw the selected stack | **Square** with the bank panel focused |
| Tidy the active bank | **R3** with the bank panel focused |
| Activate the visible Trade button | **Square** with the trade panel focused |
| Rotate both characters | Move the **camera stick** left or right (normally the right stick) |
| Try on a wearable quest reward or shop item | **Triangle**. Press again on the same item to reset |
| Hide or show a quest reward’s tooltip and comparisons | **R3** on the reward |
| Close the maximized world map | **Circle** |

During interactions, a glow around the L2 or R2 prompt marks the active panel. Use the game’s **Back** or **Escape** action to dismiss panels. A secondary panel may close first.

Switch focus between combined bags and the bank to choose which side to tidy or transfer from. Bag and bank shortcuts are available outside combat.

## Recommended companion

Try [Forever Tweaks](https://www.curseforge.com/wow/addons/forever-tweaks) for customizable Quick Wheels, gear favorites, and automatic vendor sales. Both addons work independently.

## Getting started

Place the `FullscreenMenus` folder in `Interface/AddOns` and enable **Fullscreen Menus** in the AddOns list. Restart the game if the addon is missing.

**EnhanceQoL users** — Fullscreen Menus disables the EnhanceQoL Bags module. Reload the UI if prompted. To switch back, disable Fullscreen Menus and re-enable EnhanceQoL Bags.

See the [reference](Reference.md) for controller tips and layout limitations.

## Architecture

- [FullscreenMenus.toc](FullscreenMenus.toc) sets the load order. [Bindings.xml](Bindings.xml) declares the inventory shortcut. [Controller modules](src/controller/) handle bag, bank, and trade actions.
- [Integration.lua](src/core/Integration.lua) handles input and events. [Menus.lua](src/menus/Menus.lua) discovers native menus.
- [UI.lua](src/menus/UI.lua) fits menus, [NativeBags.lua](src/menus/NativeBags.lua) arranges bags, and [ConversationModels.lua](src/conversation/ConversationModels.lua) displays characters.

## Maintenance and license

This is an owner-maintained project. External pull requests are not accepted.

The project is licensed under the [MIT License](LICENSE). World of Warcraft and third-party addon names belong to their respective owners. References to game-provided artwork and APIs do not grant rights to those external assets.

## Repository Rules

- Always place the player model on the right.
- In paired views, assign player menus such as inventory to **R2** and the interaction to **L2**.
- Keep [diagnostics](Reference.md#diagnostics) limited to source and alpha builds.
