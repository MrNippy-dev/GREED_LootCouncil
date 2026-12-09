# GREED Loot Council v0.2.0 Alpha
Developed by MrNippy & Beaf for WoW Forever EU.

Copy the inner GREED_LootCouncil directory to Interface/AddOns and reload.
- /greed opens the window.
- /greed test starts a simulated session; select a candidate, vote locally and record a simulated award.
- /greed council CharacterName toggles a locally configured council member. Each council client must configure its own character.
- /greed quiet disables automatic popups.
- Raid leader or assistant: paste an item link and click Announce.
- Members: type +, ++, OS or - in raid chat. With the addon, /greed respond ++ also attempts to share equipped gear. /greed gear shares equipment for the latest announcement.
- /greed history prints locally recorded awards.

## Limitations
Untested in Forever. Live chat and item APIs may be restricted in instances. Gear sharing uses public raid chat and is self-reported, not independently verified. Votes are local only. Record award logs a decision, not actual item transfer. No BiS database yet. Test sessions do not record real awards. One item session at a time.

## Test checklist
1. Load addon and run /greed test.
2. Select candidate, vote, minimize, restore, record simulated award.
3. In a raid, configure council clients, announce one item and test responses and gear sharing.
4. Verify quiet mode and combat behavior.
5. Record a real decision and verify history after reload.
