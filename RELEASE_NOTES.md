# BetterBlizzFrames 2.2.4d
## All versions
### Tweak
- Updated the Discord invite link.
### Bugfix
- Interrupt CD Color: Fix castbars flashing their default color when a cast ends while your interrupt is on cooldown.
- Fix the shine on legacy combo points getting stuck instead of fading out.
## Retail & Forever
### Bugfix
- Interrupt CD Color: Fix uninterruptible casts changing to the interrupt color when they end.
- Big Debuffs: Fix issues with Target of Target.
## Retail
### Tweak
- Legacy Combo Points: Blizzard removed these in 12.1.7 so BBF now has its own version of them instead and all the settings ported over.
### Bugfix
- Fix Interrupt CD Color and Interrupt Icon not working after 12.1.7.
## Forever
### Bugfix
- Show Second Name (for PlayerFrame): Now also shows your second name on Target and FocusFrame when targeting/focusing yourself.

# BetterBlizzFrames 2.2.4c
## Forever
### New
- PlayerFrame: "Show Second Name". Force show second name on PlayerFrame despite other Blizzard or BBF settings. (By default the Hide Second Names under All Frames now also does it for PlayerFrame again, unless this is enabled ofc)
### Tweak
- Retail Textures & Early Beta Textures: Minor pixel tweaks to the Player, Target and Party health and mana bars.
- Dark Mode: Tweak XP bars and Objective Frame to fit better with the rest of the UI.
- Update Snupy profile (www.twitch.tv/snupy). Thank you for sharing!
## Retail & Forever
### Tweak
- PartyFrames: "Hide Bg" in Hide Options is now "Hide Background Texture" and replaces "Hide Party/RaidFrame Background" from Misc. These two things basically did the same thing.
- Hide Background Texture and the custom Party/RaidFrame background color are two settings that clash so they now have a warning and chat print to avoid confusion and you can shift click either box to force that setting to win and turn the other off.
- Tweak Pixel Border on PartyFrames setting a bit.
### Bugfix
- Fix the right-click solid background on Party Frame Alpha not working with a custom Party/RaidFrame background color.
- Fix Dispel Glow being the wrong size with Hide Combat Glow enabled.
- Fix PlayerFrame being buggy with Big Healthbars settings while in vehicle.
- Fix a lua error from the Interrupt Icon and interrupt castbar color.

# BetterBlizzFrames 2.2.4b
## All versions
### New
- New "Show Tradeskill Casts" setting in Misc. Shows crafting and gathering casts on Target and Focus castbars. On by default.
## Retail & Forever
### New
- New "Hide Rep Bar" setting next to Hide Honor Bar. Still shows when opening the Character Panel.
- Hide PlayerFrame 2nd Bar: Right-click for class specific options.
### Tweak
- Leatrix Plus's "Class colored frames" setting can cause some conflicts and glitches with BBF and BBF has equivalent settings so this now shows a popup mentioning to swap over to BBF's settings instead to avoid glitches.
### Bugfix
- Fix an error in player dispel.
## Retail
### Tweak
- Update Hansol profile (www.twitch.tv/hansol). Thank you for sharing!
## Forever
### Tweak
- PlayerFrame texture with an extra bar (like the Druid manabar in Cat/Bear) has got some tweaks now that I finally have a lvl 10 druid to test with.
- A few more minor pixel tweaks here and there.
### Bugfix
- Fix purge glow not showing on some auras even if you had a purge.

# BetterBlizzFrames 2.2.4
## All versions
### New
- Combat Indicator: New "Round icon" setting. Round icon with a ring border like Racial Indicator.
- Castbars: New "Test Castbars" button to test all castbars while you're adjusting.
### Tweak
- Chat Filter System Messages: Added a warning that it can cause chat spam together with other addons. Unsure of cause but if you are having that issue consider trying it off. Based off of reports but I cannot replicate myself.
- Class Color Level Text no longer colors the level on NPCs, that gets the normal level coloring instead.
- Clickthrough Player/Target/FocusFrame can now be shift-clicked in combat too. (Thanks DecepUK for the PR #93)
## Retail & Forever
### New
- New Nepminjoong profile (www.youtube.com/@nepminjoong). Thank you for sharing!
- New PlayerFrame "Dispel Glow" setting. Show dispel glow around PlayerFrame when affected by things you can dispel.
- Big Debuffs: New font setting for the timer text in the rightclick popup. Also now uses the UnitFrame Value Font by default if that is enabled.
- Classic Frames: New "Show Combat Swords on Target" setting in Misc. Shows the Classic Frames PlayerFrame combat swords over the Target and FocusFrame level too.
### Tweak
- PartyFrame castbars now use the UnitFrame font and the All Fonts setting.
- Hide Prestige & PvP Icon now also hides the PvP icon on PartyFrames.
### Bugfix
- Fix RP names (TRP3) setting causing either no name to show or a npc name on players.
- Fix interrupt icon showing the GCD and wand as a cooldown for Silence.
- Fix Target mana text sometimes moving out of place.
## Retail
### Bugfix
- Fix the AlternatePowerBar sometimes showing when it shouldnt.
## Forever
### New
- Combat Indicator: New "Humanoids only" setting to only show sap on units that can be sapped, with "Show out of combat" to show a campfire on the rest.
- Big Debuffs: Silence (Priest) added to interrupts (the interrupt effect).
- Minimap Tweaks: New "Hide Calendar" setting for Classic Minimap. (and classic minimap now has calendar shown by default)
### Tweak
- Classic Minimap now has the classic calendar button.
- Fix skull level icon on boss frames being positioned in retail position.
- Minor pixel tweaks to the default mana bars, name backgrounds, health masks and name/text positions.
- Classic Frames: Pet attack glow tweaked position of a bit.
### Bugfix
- Fix BBF not taking Blizzards "Show Secondary Name" setting into consideration for PlayerFrame. This will allow you to have one name on yourself but not others.
## Classics
### New
- Combat Indicator: New "Humanoids only" setting to only show sap on units that can be sapped, with "Show out of combat" to show a campfire on the rest.
### Tweak
- Racial Indicator ring can now be class colored.
- Dark Mode now also darkens the top minimap border.
### Bugfix
- MoP: Small tweak for Target/Focus portrait position.
- MoP: Small tweak for player mana bar position with Bigger Healthbars.