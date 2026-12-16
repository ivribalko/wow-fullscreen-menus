# Changelog

## Unreleased

- Kept the auction window steady when switching between Buy and Selling tabs.

- Kept small confirmation dialogs, including Auctionator’s below-vendor warning, at their original size over the active menu.

- Centered menus together with attached submenus and nested drawers, including the macro name and icon editor.

- Fixed attached addon settings panes losing their anchors and disappearing with their parent when opened.

- Fixed the player model holding its final pose after a conversation gesture. Both models share a six-second fallback timeout.

- Added R3 Tooltips for quest rewards. The reward tooltip and equipment comparisons start visible and toggle together across reward selections. Pressing R3 again restores the focused reward without moving selection.

- Added a Triangle Preview hint in the merchant’s bottom panel for previewing highlighted wearable merchandise on the conversation model.

- Restored native placement for quest reward tooltips and equipment comparisons.

- Deferred player-trade cleanup until native gamepad focus teardown finishes and skipped duplicate gamepad bag closure.

- Preserved item tooltips during repeated inventory presentation and skipped unchanged bag placements during refreshes.

- Kept opened letters visible when fullscreen mailbox presentation refreshes.

- Preserved native gamepad focus when player trade opens.

- Allowed native coordinate rounding when comparing saved menu placement, avoiding repeated anchor resets that invalidate inventory cells during gamepad navigation.

- Restored combined-inventory fullscreen placement immediately after native bag positioning, avoiding the periodic-refresh delay during gamepad navigation.

- Preserved native barbershop presentation and its Reset, Accept, and Cancel buttons.

- Rotated both NPC and player conversation models together with horizontal right-stick movement.

- Removed fear/cowering from NPC conversation gestures, including narrated cowering and trembling.

- Removed duplicate native bag closure from bank-dismissal cleanup to avoid disturbing gamepad bindings before the bank reopens.

- Allowed loaded NPC conversation models to fit from valid bounds when their geometry-ready flag remains false, which otherwise kept both actors hidden.

- Captured bounded model-loading diagnostics for conversations whose actors never reach a visible camera fit.

- Supported the map's native fullscreen mode and restored addon fitting when returning to the windowed map.
- Rechecked the effective fullscreen-map Circle binding after native setup and during map refresh so later footer activation cannot leave the cached close binding displaced.
- Routed fullscreen-map Circle/Back directly through the native map-toggle binding to close it, and removed addon calls that rebuilt protected gamepad bindings during map layout.

- Allowed every supported native menu to retain the fullscreen backdrop in combat, with protected geometry changes deferred until combat ends.

- Kept the usual menu enlargement and backdrop in combat without hiding unrelated UI. Protected frame changes and world-name/nameplate restoration wait until combat ends.

- Closed the merchant interaction when native Back closes the last inventory bag.

- Preserved the active menu opening fade so the pause menu remains visible.

- Concealed inactive menus during item reading, restored fullscreen placement on refocus, and excluded stack-split and confirmation dialogs from menu discovery.

- Matched changing NPC prose against 30 expressive animations and randomly selected from up to five close candidates, preserving repeated-greeting suppression for both models. NPC dialogue gestures bypass chance and cooldown; player gestures retain their existing timing.
- Retained contextual emote requests until models finish loading and their cooldown expires.
- Used native screen projection to fit and place both actors within their visible regions, correcting off-screen placement.
- Placed conversation models in one native scene with a shared camera and collision-bound ground plane; fit opening poses without changing zoom during rotation.
- Used native camera orientation and NPC creature-display loading, with polled actor readiness and bounded projection diagnostics.
- Added horizontal right-stick rotation of the conversation NPC model.
- Added occasional contextual emotes to NPC and player models when interaction menus open or change, with a cooldown and automatic return to standing.
- Added native animated NPC and player copies in fixed left/right positions behind conversation and service menus, independent of Voiceover.
- Routed mailbox and inventory through shared service panes, preserving native focus during inbox loading and controller navigation and clearing the backdrop on mail dismissal.
- Supported native spellbook Bind and Edit Action Bar commands over the fullscreen spellbook, preserving menu placement and scale while leaving editor controls native.
- Displayed only Character after selecting it from the gamepad wheel, preserving native trigger navigation to inventory.
- Restored fullscreen presentation for visible menus after native interaction callbacks, including quest lists returning after quest completion.
- Suspended fullscreen menu presentation during native Edit Mode and restored menu placement and surrounding UI when editing starts.
- Restored saved menu placement after native repositioning, keeping quest rewards centered after Continue without refitting.
- Reserved space for the map's gamepad footers at opening, including hidden focus variants, to keep bottom prompts inside the safe area without later refitting.
- Fitted menus and inventory once per menu type, ignoring content and size changes until switching menus or reopening.
- Avoided redundant scale and anchor updates that disturb native game menu button text during periodic layout refreshes.
- Preserved the opening quest conversation's scale and position when switching between the quest list and quest details.
- Updated the displayed addon name to Fullscreen Menus.
- Kept open menu positioning and scale stable when native gamepad prompts hide for the inventory More menu.
- Renamed the addon, package, saved variables, and slash command to FullscreenMenus.
- Added a small top inset to native menu and inventory bag positioning.
- Targeted WoW Forever exclusively; removed Retail compatibility, ConsolePort integration, unused selector controls, bank metadata, reload reopening, and frame quarantine code.
- Left Forever merchant bag closing to the native merchant handler, avoiding duplicate bag and gamepad focus teardown from addon close events.
- Hid the minimap after its fade to suppress client-rendered markers, restoring its visibility when menus close.
- Hid enemy nameplates, including names and health bars, during UI isolation and restored the original display setting afterward.
- Included the minimap itself in UI isolation so player and resource markers fade with the surrounding UI.
- Removed addon menu headers, labels, and pin controls; centered native content across the full safe area.
- Removed the Show Native / Show Modified and Reload header buttons.
- Mirrored matching end caps for symmetric borders and reduced horizontal padding while retaining a minimum width for short labels.
- Included rounded end-cap widths when sizing short labels such as Pin, preventing overlapping borders.
- Preserved the native artwork proportions of rounded tab and button ends at the padded header height.
- Matched right-side actions to the tab artwork and hover states and increased vertical label padding across header controls.
- Hid overhead NPC, player, and minion names with unrelated UI and restored their original settings on close or logout.
- Removed the transparent-frame delay and chrome teardown when switching between NPC quest lists and quest details.
- Kept NPC quest lists and quest details under the Quests label and preserved the backdrop during their transition.
- Excluded the loot pickup popup from fullscreen menu presentation.
- Auto-hid the top-left gamepad legend during fullscreen menus and restored it on close.
- Capped native menu and inventory bag enlargement at 1.5×.
- Included Forever native gamepad legends in menu scaling bounds so bottom-left hints remain inside the safe area.
- Routed Forever L2/R2 directly to native menu bindings and native focus navigation instead of addon menu-opening callbacks that triggered an interact-target block.
- Audited native UI interactions against Forever 1.60.1.69893 and centralized native handler calls with combat guards.
- Made Forever bag, service, and discovered-menu callbacks observe native visibility without repeating native open/close operations.
- Synchronized service/Inventory presentation with native gamepad focus and fitted combined inventory as one panel.
- Deferred protected fade restoration and controller-binding cleanup until combat ends; kept native closing out of Forever fade timers.
- Disabled automatic menu reopening after developer reload on Forever beta to avoid invoking native gamepad focus updates from an addon timer.
- Kept native frame visibility intact during Forever UI isolation to avoid protected gamepad focus callbacks.
- Changed the developer Reload button to call `C_UI.Reload()` directly while retaining menu restoration.
- Preserved Forever beta native gamepad navigation and input buttons during UI isolation so Circle/Back can close inventory.
- Documented Retail controller support through ConsolePort and Forever beta support through native gamepad navigation.
- Disabled ConsolePort integration and L1/R1 overrides on Forever while retaining L2/R2 main-tab switching and hints.

## 0.1.0-beta.1

- Automatic CurseForge packaging from Git tags.
- Shared support for Retail 12.1.0 and Forever beta 1.60.1.
- Native Character side-tab and bank-page navigation on Forever.
- Refreshed Character and Player Spells availability during navigation.
- Fullscreen native menus, pinnable tabs, fitted inventory, and optional ConsolePort navigation.

In-game acceptance testing on both clients is pending.
