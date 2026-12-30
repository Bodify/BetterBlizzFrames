# BetterBlizzFrames 2.2.6b
## All versions
### New
- Misc: "CD Finish Effect" setting for ActionBars. Plays an effect when a cooldown finishes, with effects from OmniCC and some new ones. Right-click to tweak its settings.
### Bugfix
- Fix custom fonts sometimes not loading after restarting the game.
## Retail & Forever
### New
- Misc: "CDM Finish Effect" setting. Same as CD Finish Effect but for the Cooldown Manager.
- Font & Texture: "Keep Texture Color" setting in the castbar texture popup. Keeps the texture's original color.
### Bugfix
- After changes from 2.2.6 custom castbar textures didnt get desaturated anymore. If you had a colored texture set then colors changed. Custom textures are now back to being desaturated by default but a new "Keep Texture Color" setting is available if wanted. Most textures are grayscale but it isnt a requirement.
- "Druid: Only show mana": Fix mana text sometimes ending up in the wrong position after leaving a form (hopefully)
- "Druid: Only show mana": Fix mana text not being 100% aligned with the health text.
## Forever
### Tweak
- Update Xaryu profile (www.twitch.tv/xaryu). Thank you for sharing!

# BetterBlizzFrames 2.2.6
## All versions
### New
- Settings search has been improved a bit and can now also jump to where the setting is by clicking the go to arrow in search results.
- Misc: "Shorten Keybinds" setting. Removes the dash from modifier keybinds, s-1 becomes S1.
- Misc: "Fast Loot" setting. Loots faster than default when autolooting.
- Highlight Casts On Me: Right-click for new "Glow Icon" and "Use Custom Highlight Color" settings.
- Font & Texture: "Use SLUG Fonts" setting for the different font change functions.
- Font & Texture: "Font Shadow" setting in each font popup.
- Font & Texture: "Change All Textures" dropdown. Sets the same texture on every texture option on the page.
- Auras: Right-click "Under one min" filter to change it from 60 seconds to whatever you want.
- Tooltip Tweaks: "Guild Color" setting with color picker, on by default.
- Aura Whitelist: Shift + Right-click the Enlarge or Important Glow checkbox to only enlarge or glow your own aura.
- New "Class Indicator" setting. Shows a class icon on Target/Focus, similar to Racial Indicator.
- Castbars: "Hide Who Interrupted" setting. Shows "Interrupted" without the name.
- Interrupt Icon: "Custom Timer Text" setting. Right-click to change milliseconds, colors, size and font.
### Bugfix
- Pet Castbar: Fix the Reset button leaving the castbar in the middle of the screen if it was detached.
- Interrupt Icon: Fix the icon disappearing for Warlocks after summoning a new pet during a cast.
## Retail & Forever
### New
- Font & Texture: "Change CDM Fonts" setting. Right-click to change the CD Text and Bar Text fonts.
- Misc: New "Cooldown Manager" section with "CDM CD Text Color", "Hide CDM CD Swipe" and "Dark CDM Swipe Color" settings. CDM CD Text Color also colors the External Defensives timers.
- New Dazed profile (www.twitch.tv/dazedfps). Thank you for sharing!
- Player Auras: "Raise Strata" setting. Puts your buffs and debuffs above the Player/Target/FocusFrame. (Also fixed issue with these being too high by default cuz they were following other setting)
- Player Auras: Right-click "Duration Text Tweaks" to change the position and size of the Duration Text and Stack Text.
- Auras: "HD Purge Glow" setting. Replaces the default purge texture with a new better one.
- Auras: "Smaller Glow" setting. Switch the default glow texture to one with less glow and bloom.
- Auras: "Purge Glow Over Dark Border" setting. Hides the dark mode border on purgeable auras when using HD Purge Glow or Smaller Glow.
- Move UnitFrame Elements: "Totems" (TotemFrame) and "PvP Timer" settings for the PlayerFrame.
- Move UnitFrame Elements: "Statusbar Text" entries for Player, Target/Focus, Party and ToT with offset, size and inset sliders.
- No Portrait: Pixel Border now has an aggro glow like everything else (Can be hidden with "Hide Combat Glow")
- Big Debuffs: "Always Enabled" setting. Keeps Big Debuffs on even if MiniAuras is enabled.
- Target/Focus Auras: "Mount" filter. Only shows mounts, only works on friendly units.
### Tweak
- Hide Mana Feedback now also hides the mana cost prediction background.
- Increase Aura Strata no longer affects Player and PRD auras. Use the new "Raise Strata" under Player Auras for those now.
- Player Auras: "Duration Text On Icon" is now called "Duration Text Tweaks" instead with new settings for it.
- Auras: Some pixel position tweaks to purge texture.
- ActionBar CD Text Color now also works on the Pet and Stance bars and on Bartender4/Dominos buttons.
- Dark Mode: Now also darkens some missing parts of Bartender4's action bar art and its XP/Rep bars.
- Dark Mode: Removed the "Nameplate Resource" setting. The Personal Resource Display's class resource now follows Dark Mode.
- PRD: Legacy Look has some pixel issues thats been tweaked and fixed.
- Tweak Statusbar Text positions (and also add movers to Move UnitFrame Elements setting)
- Pixel tweaks for for many Retail Art settings and Symmetrical Frame etc.
- Misc performance improvements
### Bugfix
- Fix some issues with Interrupt CD Color
- Health text on default party frames now updates more often so it doesnt sometimes lag behind.
- Tooltip Tweaks: Fix enemy player tooltips not being changed and healthbar sometimes keeping an old color.
- Legacy Combo Points: Fix charged combo points past the 2nd not turning blue.
- Loss of Control Tweaks: Fix interrupts sometimes showing on both the main and second icon.
## Retail
### New
- Misc: "Classic Minimap" setting (was only on Forever before)
### Bugfix
- Dark Mode: Fix the action bar end caps not being darkened.
## Forever
### New
- "Test Resource" button next to Move Resource so you can easily test position/size.
- Party Frame: "Hide Second Name" setting in Hide Options. Same as the main one but only for party frames.
### Tweak
- No Portrait: Fix combo points being wacko (was never fixed for Forever). Rogue and Druid combo points now sit in a row above the target's name. You can still move them with "Move Resource" and size them with  "Class Resource Scale" in Misc or hide them.
### Bugfix
- Classic Minimap: Fix a big bronze ring showing around the minimap in instances with Rotate Minimap on.
- Classic Minimap: Fix the title background not moving with the zone text when using "Header Underneath" in Edit Mode.
## Classic
### Bugfix
- Dark Mode: Fix the XP/Rep bar border and the Stance, Pet and Possess bar backgrounds not being darkened.
- Racial Indicator: Fix the border. Default positions fixed as well and if you had already changed yours you may have to tweak the values again.


# BetterBlizzFrames 2.2.5
## All versions
### New
- Change UnitFrame Font: New "Keep difficulty colors" for the level color setting and added shortcuts to the level text nudge settings incase the level text does not fit perfectly in the circle after the font change.
### Bugfix
- Castbar target names no longer get class colored when the target is an NPC.
- Hide Max Level Text: Fix the level text not coming back when turning it off again after toggling it on (needed reload before).
- Party Castbars: Fix issue with them not showing with VuhDo party frames sometimes.
## Retail & Forever
### New
- Misc: New "Fade Bags Bar" setting. Fade Micro Menu no longer also fades the Bags Bar. If you had it on you also get fade bags bar turned on.
- Interrupt CD Color: The "Interrupt CD soon" color works again, now with a green tick showing where your interrupt is ready.
### Tweak
- Party Frames: "Hide Background Texture" now also works with a custom Party/RaidFrame background color.
- Queue Timer: "Leave Queue" on PvP queue pops now needs a second click to confirm.
- Dispel Glow: Clicking a debuff type twice in the dropdown now shows a cross and removes it from "Dispellable by Me".
### Bugfix
- Fix the right-click solid background on Party Frame Alpha removing the transparency of a custom Party/RaidFrame background color.
- Fix the ToT frame sometimes being half above and half below the TargetFrame.
## Retail
### Bugfix
- Misc: Legacy Combo Points: Fix the last three combo points being faded a bit.
- Fix lua errors with Overshields and health bar features on the 12.2 PTR.
## Forever
### New
- Misc: Extra Bronze Tints: "Player Buffs". Uses the ActionBar border on your buffs top right.
### Tweak
- Minor pixel tweaks to the Player and Target health bar, name and text with hidden mana bars.
- Fix PlayerFrame name being in wrong position when hide mana was enabled.
- Update my own Bodify profile with a few tweaks (still very much an early tossed together profile)
## Classic
### New
- Interrupt CD Color: Green tick on the castbar showing where exactly your interrupt will be ready.
### Bugfix
- Fix a lua error when opening the class options for Hide Resource/Power due to checking classes that dont exist there.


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


# BetterBlizzFrames 2.2.3c
## All versions
### New
- New setting in Misc: Hide Heal Prediction. Hides the green heal prediction bar on frames.
## Retail & Forever
### Tweak
- Minor skull level icon position tweak.
- Minor player aura icon mask tweaks.
- Loss of Control Tweaks: Remove Red Tint is now on by default for it.
### Bugfix
- Fix legacy combo points color with Classic Frames + HD Textures by Mo and some other bronze settings not acting as intended.
- Fix a potential nil error with castbar settings
## Retail
### Tweak
- Classic Frames: Level text and level ring positioned better (like on Forever too)
## Forever
### New
- Remove Bronze Tint from ActionBars is now Remove Bronze Tint, with a dropdown for ActionBars and Castbars.
- Popup to fix OneForAll's Class Color settings conflicting with BBF.
### Tweak
- Update Jazggz profile (www.twitch.tv/jazggz). Thank you for sharing!
- Update Ceit profile (www.twitch.tv/ceitxd). Thank you for sharing!
- Legacy Combo Points now look and sit like in Classic Era as intended. Their X/Y offsets have been reset.
- Minor default Target/Focus healthbar position tweak.

# BetterBlizzFrames 2.2.3
## All versions
### Bugfix
- Fix right-click options on settings from search results not always working.
## Retail & Forever
### New
- Aura Whitelist/Blacklist: You can now enter the exact spell name to add all auras with that name. Case-sensitive.
## Forever
### Tweak
- Update Mmarkers profile (www.twitch.tv/mmarkers). Thank you for sharing!
- Minor default level txt position tweak with classicframes+hdtextures by mo on.
- Minor healthbar mask tweak on target frame with big healthbar.
### Bugfix
- Fix interrupt and purge detection not working with higher spell ranks.

# BetterBlizzFrames 2.2.2e
## Retail & Forever
### Bugfix
- Fix secret error with reputation color in bgs/instances

# BetterBlizzFrames 2.2.2d
## Retail & Forever
### New
- Racial Indicator now has dropdown for npc types to show/hide as well.
### Tweak
- Fix and improve other "classic style" addons detection like ClasscUI Forever. If that addons unitframe settings is disabled BBF's now correctly work. These changes are fully based on reports and whats possible and not. If you have feedback lmk.

# BetterBlizzFrames 2.2.2c
## Forever
### Tweak
- Couple of minor pixel tweaks and changes

# BetterBlizzFrames 2.2.2
## All versions
### New
- Misc: Tooltip Tweaks: "Faction Icon" setting. Replaces the faction text with an icon after the name.
- Misc: Tooltip Tweaks: "Class In Level Line" setting. Shows "Level 28 Human Paladin" instead of "Level 28 Human (Player)" and removes the separate class line.
- Misc: Tooltip Tweaks: "Show Target" setting. Adds who the unit is targeting at the bottom of the tooltip.
- Misc: Tooltip Tweaks: "Hide Player Tag" setting. Hides "(Player)" on player tooltips.
### Tweak
- Misc: Tooltip Tweaks: Most of its settings are now on by default.
### Bugfix
- Fix names sometimes using the fallback font instead of your custom font.
## Retail & Forever
### New
- UnitFrame Element Tweaks under General topleft in /bbf. Move and scale most icons and lvl text on the unitframes like party leader icon, role icon, elite icon, etc.
- Party/Raid Hide Options: "Hide RaidFrame Titles" to hide the "Group 1", "Group 2" etc text above raid groups.
- Big Debuffs: New "Frames" dropdown to pick which frames it shows on (Player, Target, Focus, Default Party, Pet).
### Tweak
- The Target/Focus threat number now sits above the name when the name is above the healthbar.
- OCD Tweaks no longer resizes minimap button borders cuz it seems fixed by Blizzard now (?).
- Change Party Font: "Lvl" checkbox to also color the party level text.
### Bugfix
- Fix the "Absorb Indicator" setting not working at all. This was temporarily disabled when Midnight hit and then forgotten about (oops). Fixed now but uses a general shield absorb icon instead of getting the biggest one active due to restrictions.
- Fix a secret error on the combo point, Maelstrom and Tip of the Spear bars.
- Fix Change Party Font not changing the name font on default party frames.
- Fix Change Name Bg Texture alpha resetting back to 1 when changing target with some settings.
## Retail
### New
- New Langneur profile (www.twitch.tv/langneuur). Thank you for sharing!
## Forever
### New
- Misc: Classic PvP Icon. Older faction PvP icons on Player, Target and Focus. Turned on for Classic Frames users.
### Tweak
- Tweak all core profiles, especially the Forever one and my personal one.

# BetterBlizzFrames 2.2.1b
## All versions
### New
- Alt Mana Bar Texture setting in Font & Texture.
### Bugfix
- Fix names losing its shadow on font from 2.2.1 patch.
- Fix custom power colors not working on bbf's alt mana bar for druids.
## Forever
### Tweak
- Update Perplexity profile (www.twitch.tv/perplexity). Thank you for sharing!
### Bugfix
- Fix classic minimap setting unintentionally having bronze colored minimap button rings.

# BetterBlizzFrames 2.2.1
## All versions
### New
- Misc: More Features: Tooltip Tweaks. Class, NPC, level and faction colors in unit tooltips, class colored healthbar, and options to hide the faction, class name or healthbar.
- Misc: Show Quest XP on XP Bar. Shows XP from completed quests as an orange segment on the XP bar. Right-click for texture & color settings.
- Misc: Change Heal Prediction Color. Recolor incoming heals on UnitFrames and/or RaidFrames.
- Racial Indicator: New "NPCs" setting that shows a creature type icon on NPCs (on by default).
### Tweak
- Names now fall back to the default font for letters your custom font doesn't support (Cyrillic, Korean, Chinese names etc).
### Bugfix
- Fix "Improved AddonList" not sorting properly sometimes.
## Retail & Forever
### New
- Big Debuffs: Right-click settings can now add your own buff and debuff spell IDs, or blacklist spells.
- Big Debuffs: Now also works on the default party frames.
- The "Format Numbers" setting now a right-click popup with "Extra Decimal" and new "Don't format below 10k" setting.
- Font & Textures: Change Name Bg Texture: New Alpha Override setting to change the name background alpha.
- Minimap Tweaks: Classic Mail Icon. Shows the mail icon as a classic minimap button. Draggable around the minimap and resizeable.
- Misc: ActionBars: Add Slot Art. Gives every action bar the main bar's background slot art.
- Misc: "Classic Frames: Use Original Textures". Classic Frames now uses textures bundled with BBF since the in-game ones have a warped level ring. Enable this if you use your own custom textures in your WoW folder.
### Tweak
- "Texture Behind Name" setting has been removed and merged into Change Name Bg Texture in Font & Textures (your setting is moved over).
- Classic Frames level text is now better positioned after most annoying parts have been sorted (like the warped texture mentioned)
- Minimap button borders from other addons now get resized with "OCD Tweaks" so the border actually fits the icon.
### Bugfix
- Fix level text not following the name font size with No Portrait in some cases.
- Fix some resource bars causing a lua error
- Fix an aura filtering issue in dungeons causing more auras that intended to show with only whitelist on.
## Forever
### New
- Remove Name Border: Now has right-click options to pick which frames it should be active on.
- Change Name Bg Texture: The "Classic/Forever" toggles underneath Target/FocusFrame for Name Background Texture has been moved into Font & Textures section instead as "Change Name Bg Texture".
- Classic Minimap: Tracking and Day/Night buttons can now be dragged around the minimap.
- Misc: Calmer Combat Glow. Makes the combat glow on unit frames less bright.
- Big Debuffs: New "Add extra buffs" setting (on by default). Shows a preset list of extra buffs on friendly units like Sprint, Aspect of the Cheetah, Inner Focus etc.
- Party Frame Hide Options: New "Hide Party Auras" and "Hide Party Buff Tooltip" settings.
### Tweak
- Classic Castbars are now bronze tinted to match the default bronze UnitFrames.
- Racial Indicator border now follows dark mode/bronze tint colors.
- Minimap compass underlay now gets the minimap dark mode.
- Tweak Party frame status glow to fit properly with Big Healthbars.
- Racial Indicator: Use the SD textures for race indicator when using race texture (they have infinitely more aura).
- Racial Indicator: Race texture is now the default instead of the racial spell icon (can be changed in advanced settings).
- Another batch of small pixel tweaks around Classic Frames, Big Healthbars, Reduced ToT etc.
- Earth Shock now counts as an interrupt for the castbar interrupt icon.
- The sidebar with streamer profiles are now split into "Forever" and "Retail" sections since not all of them have been updated specifically for Forever but are just Retail profiles (that still work fine but may want some tweaks).
### Bugfix
- Fix some lua errors from secret colors on frame textures and party level ring.
- Fix Classic Frames sometimes being desaturated on NPC target and elites when using Class Color Frame Texture.
- Fix the default party frame status and combat glows being slightly misplaced, and the combat glow showing underneath the frame border.


# BetterBlizzFrames 2.2.0i
## Retail & Forever
### New
- Font & Texture: "Change UnitFrame Castbar Texture" now has an optional Background setting to change the castbar background texture and color.
### Bugfix
- Fix castbar "Hide Icon" not hiding the icon with Classic Castbars on.
## Forever
### Tweak
- Update Xaryu profile (www.twitch.tv/xaryu)
- Update Snupy profile (www.twitch.tv/snupy)
- Update JFarm profile (www.twitch.tv/jfarm_)
- Fix "Change XP Bar Texture" causing the texture to stick out from the borders on the edges.
- Another batch of small pixel tweaks around a bunch of settings.
### Bugfix
- Fix reputation color/name background color positioning (Blizzard made changes since Beta that wasnt accounted for yet)
- Fix some frame glow issues with varius settings.
- Fix an issue with Classic Frames causing healthbar to stick out from frame after shapeshifting as druid for example
- Fix "Hide Resource/Power" setting not hiding combo points anymore.

# BetterBlizzFrames 2.2.0h
## Forever
### New
- Darker Bronze Tint for UnitFrames. Makes the default UnitFrames have a darker bronze color that fits in better with the rest of the default UI.
- Show Blizz Threat Indicator. Shows Blizzards threat indicator over Target/FocusFrame. (This is no longer enabled by default but instead controlled by this new setting)
### Tweak
- Tweak darkmode & framecolor color handling to avoid some not needed recoloring
- Threat indicator is no longer on by default by BBF. New setting instead.
- Threat indicator is now colored bronze to fit default unitframes

# BetterBlizzFrames 2.2.0g
## Retail & Forever
### New
- Misc, Actionbars: Change Art Size. Change the size of the gryphon action bar art.
- General: Hide Attack Icon. Hide the combat swords icon on PlayerFrame.
### Bugfix
- Potential fix for PlayerFrame mana text sometimes jumping onto the health text.
## Forever
### Tweak
- Many minor tweaks and bugfixes.
- Manabars now keep their default WoW Forever texture by default with No Portrait (not Pixel Border) and Classic Frames and Retail Textures. If you want this changed again theres a setting in Font & Textures to change manabar textures.
- Retail Textures setting now uses the healthbar retail crop version by default.
- Player name background setting now works with Retail Textures.

# BetterBlizzFrames 2.2.0f
## All versions
### New
- New "Snowfall Keypress" setting in misc that shows an animation on key press. Based on jButtonFlash by woldner which is based on SnowfallKeyPress.
## Retail
### Tweak
- Remove BagIcon from darkmode due to it being unique on Retail without a real border, all just one texture.
## Forever
### Tweak
- Tweak some classic frames number positions
- Fix "Hide XP Bar" showing each divider still.
- Add missing glow texture for big healthbar for pet frame
- Minor tweaks to lots of different settings to fix gaps and positions. If you notice stuff please let me know!

# BetterBlizzFrames 2.2.0e
## All versions
### New
- Add right-click option on "Use Spec Icon" portrait setting to only be active in PvP.
- Misc: Always hide statusbar texts (even when mouseover as that shows by default normally)
## Retail & Forever
### Tweak
- More general name, status text and level position tweaks. (If you have adjusted these with Move Names you might have to re-tweak them).
- Improve compatibility with other classic frames addons a bit, still not intended usecase this but if it works then sure.
- Update minus frames, text positions and look with big healthbars on.
### Bugfix
- Fix an issue with Big Healthbar settings causing player healthbar to shrink a little bit after respecs.
- Fix a combination of Classic Frames + PlayerFrame elite texture using the wrong texture.
- Fix some issues with name background texture and Classic Frames setting.
- Fix an issue with quick hide castbar setting causing a quick evoker channel into cast to sometimes hide the new cast castbar unintentionally.
## Forever
- New "Easy Darnassian" setting. Lets you speak Darnassian with /d hello (itll use whatever chat have selected, say yell etc). (for quick cross faction chat to other elves)

# BetterBlizzFrames 2.2.0d
## Retail & Forever
### New
- Castbars: Hide castbar finish effects. Remove the glows and stuff after a cast is completed on Player Castbar.
### Tweak
- Tweak lvl position a bit for classic frames n stuff.
- Retail: revert new role icons to how they looked before patch 2.2.0
- Allow custom code to move statusbar texts again.
### Bugfix
- Fix a secret error in new role icons etting
- Fix Hide XP/Honor bar not working properly
- Fix No Portrait Pixel Border healthbar being weird in vehicle.
- Purgeable enemy buff filter: Fix Shaman's Greater Purge not counting as a purge.

# BetterBlizzFrames 2.2.0c
## Retail & Forever
### Bugfix
- Fix No Portrait + Mini-FocusFrame causing pixel borders and text to still be showing.
- Fix a secret error (ty Wildu for report)
- Fix role icons being too small with the new role icons setting.

# BetterBlizzFrames 2.2.0
## Highlights
- Bigger update with many changes, especially for Forever. Here are some highlights:
- **Big Healthbars for every frame:** Player, Target, Focus, ToT, Party and Pet. Right-click for "Extra Large" and "Name Inside". (Retail & Forever)
- **Retail and Prepatch Textures:** Swap the Forever unit frames to the retail art or the bronze frames from the Forever prepatch. (Forever)
- **Party Level:** Show level on the default party frames. (Retail & Forever, optional on retail)
- **Name sizes:** Move Names now has a scale slider for every name, plus new Pet and Party rows. (All versions)
- **No Portrait: Pixel Border resizing:** Right-click No Portrait Pixel Border to set health and mana sizes per frame and the border size. (Retail & Forever)
- **Loss of Control Tweaks:** BetterBlizzCC has been revamped and updated for all versions of the game and now these settings are also included in BBF's new Loss of Control Tweaks settings. Second CC icon, interrupted school, icon only, text position, timer text and more. Right-click for settings. (All versions)
![bbfForeverUf](https://github.com/user-attachments/assets/7f6d6077-83bd-44a6-b9b8-72e26dda7720)
![bbfForeverRetailUf](https://github.com/user-attachments/assets/4c72d59c-03a3-4594-960b-ce9da7df2375)
![BetterBlizzCC3](https://github.com/user-attachments/assets/7a41484a-4414-4498-9069-ca28ec933c26)

## All versions
### Important
- Lots of tweaks made to a lot of things, if you notice something strange please let me know and share your combination of settings as there are a lot to go over.
### New
- Move Names: "Scale" slider for every name.
- Move Names: "Pet" and "Party" rows. Moving the first party name moves them all.
- Misc: "Lower ToT Strata" setting. Puts the ToT frames behind most other frames.
- Misc: "Flip Portraits" setting. Target, Focus & ToT portraits get flipped and face left instead.
- Misc: "No Number Commas" setting. Shows 1300 instead of 1,300 on health and mana numbers. (Forever, Era & TBC)
### Bugfix
- Fix an issue causing right click popup windows to cover dropdown items that was on the popup.

## Retail & Forever
### New
- Big Player Healthbar reworked into Big Healthbars: Works on Target, Focus, ToT, Party and Pet too, also with No Portrait and Classic Frames. Can be picked which frames the setting is enabled on. Also has an extra large option for some frames and hide mana options too.
- Classic ToT: Gives the ToT frame a look closer to the old Classic one.
- Castbars: "Stop Castbar Shake" setting. Removes the shake from player castbar when your cast gets interrupted.
- Font & Texture: "Change Damage Meter Bar Texture" setting with a "Hide Bar Border" option.
- Font & Texture: Right-click "Change Castbar Texture" to pick an Uninterruptible texture.
- No Portrait Pixel Border: Right-click for health and mana sizes per frame and border size and also moving the default auras without aura settings on.
- Buffs & Debuffs: Right-click "Show Aura Timer Text" for timer and stack text settings: size, an optional own font and outline for each, plus "Only Mine" and "Timer Text Color" which moved there.
- Misc: "Swap StatusBar Texts" setting. Moves the health percentage to the right and current health to the left.
- Misc: "Hide Minimap Expansion Button" setting. Hides the minimap button for the current expansions gimmick.
### Tweak
- Hide Player, Target, Focus and Party Mana now work on the default frames and the healthbar grows into the mana spot.
- Hide ToT and Pet Mana have new frame textures.
- Classic Frames: Hide ToT Mana and Hide PetFrame Mana now work, also with HD Textures.
- "Blizzard CF" texture removed. Anyone using it now has it switched to use "Blizzard" instead. This was mainly used as a workaround for how the Classic Frames setting used to work before this patch.
- "One font for all text ingame" now also changes the aura timer and stack numbers.
- No Portrait: Stealth Indicator fits the borders better.
- Classic Frames: Elites now hide level and the level ring properly.
- Classic Frames & No Portrait: Minus mobs now show as a normal size frame.
- Hide Minimap Buttons now also hides the minimap expansion button.
- Purge texture: Enrage effects no longer get the purge texture unless you have a soothe ability, even with "Always show purge texture" on.
### Bugfix
- Fix role icon on classic frames being stretched across the frame.
- Classic Frames: Fix the Player Elite Frame ignoring Big Healthbar and Hide Lvl.
- Fix "Current HP Only & Center on Bars" not centering the value.
- Move Names: Fix "Multi-line" not working. (Thanks Wildu for detailed report and fix)
- Purgeable enemy buff filter: Fix issue with it showing purgeable buffs if you didnt have an enemy purge but had a friendly dispel, like Holy Pala for example.

## Forever
### New
- General: "Retail Textures" setting. Swaps the unit frames to the retail art. Its "Texture Options" dropdown has "Prepatch Textures" for the bronze prepatch frames and "Symmetrical PlayerFrame" to mirror the TargetFrame.
- Party Frames: Level ring and level on the portrait, like Player and Target.
- "Remove Name Border" setting. Removes the textures behind the names on the new blizzard unitframe textures.
- Target/Focus: "Name Bg Options" dropdown with "Retail Background Texture" and "Classic Background Texture".
- No Portrait: "WoW Forever Borders" option. THis is on by default on Forever so uncheck if you want back the other type.
- Misc: "Tweak Happiness" setting. Hide, resize or move the pet happiness icon, or make it a more simple icon.
- Misc: "Hide MicroMenu Border" setting. Hides the big border around the micro mneu.
- Misc: "Classic Style Combat Glow" setting. Swaps the combat glow on Player, Target and Focus for a thin outline like in Classic. Also works with No Portrait.
### Tweak
- "Classic Frames: Bronze Tint" is now "Extra Bronze Tints" and also works with Retail Textures and No Portrait.
- Party Frames: Improve Blizzards low resolution party frame texture and role icons.
- No Portrait: Changed some default sizes here due to all the new settings. You will have to tweak your settings.
- Class Color FrameTexture now also colors the level ring.
- Dark Mode: Now also darkens the minimap zone text, tracking and calendar buttons. Minimap and Objectives are on by default.
- "Mirror TargetFrame" and "Hide Shadow" moved into the Retail Textures "Texture Options" dropdown, as the new frames don't need them.
- Big Healthbars: Player, Target and Focus mana bar masks fit the frame better.
### Bugfix
- Class Color FrameTexture + Classic Frames: Target/Focus no longer stays gray on NPCs.

## Retail
### New
- Misc: "Show Party Level" setting. Level ring and level on the default party frame portraits. (an equivalent is always on for Forever)
- Misc: "Force Fit Player/Target/Focus Names" setting. Shrinks long names so they fit instead of getting cut off. When possible.
- Adjust PRD: "Show on PRD with no target nameplate" option under "Show resource on target nameplate".
- New Varima profile (www.twitch.tv/varima_). Thank you for sharing!
### Tweak
- New Role Icons: Works again, uses the newer icons and now also replaces the party frame role icons.
- Dark Mode: Now also darkens castbar text borders, the breath bar, the micro menu and bag slots.
- Dark Mode: Player Elite Frame now follows "Dark Mode Elite Texture".
### Bugfix
- Fix "Hide Mana Feedback" sometimes showing the animation again.
- Fix ToT arena names showing "Arena 1" instead of the spec name, and sometimes the wrong arena number.

# BetterBlizzFrames 2.1.9
## Note
- 2.1.9 had extended Beta period, bumped to 2.2.0 for release due to size.

# BetterBlizzFrames 2.1.8
## Retail & Forever
### Tweak
- Classic Castbars setting now also applies to pet castbar by default as that was missing.
## Forever
### Tweak
- Tons of tweaks/fixes after the recent WoW Forever update with its new and... different unitframes. Theyre god awful and terrible looking and seems extremely rushed and I wish they just held it back and cooked more and not did these horrendous half assed releases. It is a beta but man I wouldnt show that that to anyone and here this company is releasing them to the public lmao.

# BetterBlizzFrames 2.1.7
## All versions
### New
- Misc: "ActionBar Range Color" setting. Colors action button icons while out of range. Right-click to change color, desaturate the icon or use a color overlay instead.
- Misc: "ActionBar CD Text Color" setting. Colors the action bar cooldown numbers. Right-click for Low, Medium and High colors, their thresholds and milliseconds.
- Font & Texture: "Change ActionBar Cooldown Font" setting. Right-click for font, outline and size.
- Castbars: Right-click a castbar's "Timer" setting to set the timer's position, align, x/y and size. Replaces "Centered Timer".
- Castbars: "Show on Player Castbar" option for Cast Target Text, with its own outside text settings.
- Misc: "Hide Tooltip" setting in Hide Stuff. Hides the mouseover tooltip In Arena and/or In Combat.
### Tweak
- Advanced: Racial Indicator now supports every race instead of just PvP notable ones. The race checkboxes are now one "Races Shown" dropdown split into Alliance and Horde. All races have been turned on, except on Retail if Racial Indicator was already enabled.
- Russian: The settings window uses a narrower font and shorter labels so text is hopefully more readable and not all over the place.
- Font & Texture: Settings are now sorted into sections. Fonts, textures and colors for each setting moved into its right-click menu to make things a little bit less overwhelming and messy. A little bit.
- Minor cleanup in the Advanced Settings section and a indicator top left whether the feature is on or off and click to toggle it.
- Font & Texture: "Ignore Scrolling Combat Text" option in the right-click menu of "One font for all text ingame". And also a separate fix below.
### Bugfix
- Font & Texture: Fix "One font for all text ingame" putting wide gaps between the numbers of Scrolling Combat Text.
## Forever
### Tweak
- Racial Indicator: High Order Skyborne and Windshaper Skyborne added.
- Importing a profile that has "Hide Bags Bar" on now asks if you want to keep it on after the reload.
- Update JFarm profile (www.twitch.tv/jfarm_)
### Bugfix
- Druid: Fix "Always Show Combo Points" clashing with Blizzard's new combo points.
## Retail & Forever
### New
- Custom Colors: "Tint Class Color (works everywhere)" setting. Enemy players in arenas and battlegrounds can't use custom class colors, so this tints their default class colors instead. "Always use tint instead" tints every class this way always.
- Buffs & Debuffs: "Show Buffs on PRD" setting. Shows your buffs above the Personal Resource Display with its own filters. Size, position and align are in the new "PRD Aura Settings" section. If BetterBlizzPlates has it on as well you get asked which addon should handle it.
### Tweak
- Racial Indicator: Uses the HD level ring as border with Classic Frames + HD Textures by Mo.
- Buffs & Debuffs auras: Timer Text Color: New High color (white) above 30 sec. Right-click to change it and its threshold.
- Big Debuffs: New High timer color (white) above 30 sec. Right-click to change it and its threshold.
- Modern Role Icons now also show for party and raid members whose role is hidden.
- "Only show last name of NPCs" works again wherever the name isn't hidden.
- Misc: "Hide XP & Honor Bar" is now split into "Hide XP Bar" and "Hide Honor Bar".
### Bugfix
- Turning off "Hide Bags Bar" now shows the bags bar again without a reload.
## Retail
### Tweak
- Changes for 12.1.5, some removals due to arena api restrictions. "Short spec names" for example.

# BetterBlizzFrames 2.1.6
## All versions
### New
- General: "Move Names" setting. Move the Player/Target/Focus/ToT names freely. Right-click to open settings and to allow dragging the names and pixel move with arrow keys or set x/y offsets, align and multi-line per name.
- "Mirrored Names" setting in the Move Names popup. Target and Focus names move next to the portrait and align right, and the Player name aligns left.
- Misc: "Extra Status Bar Texts" setting. Shows health and mana text on the Target of Target (Retail & Forever) and on the default Party Frames (Classic). It can also override party / tot text to show percent only.
### Tweak
- Player/Target/Focus/ToT names now always follow the default name position unless a BBF setting moves them, so other things moving them should now work better (or you can just move them yourself with the new Move Names).
- "Center Names" moved into the Move Names popup.
## Forever
### New
- New "Hide Weapon Enchant" setting in Buffs & Debuffs section that removes weapon enchants/poisons from teh Buff row.
### Tweak
- Combo points now default to Blizzard's new combo points around the target portrait. Lots of changes and you will likely have to tweak your settings again due to all these changes.
- "Rogue & Druid: Retail Combo Points" is now "Move Combo Points under PlayerFrame" instead and has been turned off due to the change, you can re-enable.
- "Legacy Combo Points" is now off by default and has been turned off unless Classic Frames is on.
- Removed the popup offering BBF's combo points since Blizzard added these pretty much.
- The Personal Resource Display now uses Blizzard's new combo point bar. Adjust PRD moves, scales and hides it, and "Show resource on target nameplate" shows a separate bar on the target nameplate.
- "Smaller Level Frame" in Misc is now on by default. Feel free to turn it back off if you're not a fan.
### Bugfix
- Fix Lua errors and legacy combo points after Blizzard's latest Forever update.
## Retail & Forever
### New
- Misc: "Hide Combo Points/Resource When Empty" setting. Hides the combos until you have at least one point.
- Misc: "Only Show Filled Combo Points/Resource" setting. Hides empty points and their background and only display current ones.
- Big Debuffs: Right-click for settings. Milliseconds (on by default), Hide Timer Text, Low and Medium timer colors, Low Color threshold, timer text size, Test and Default buttons.
### Tweak
- Buffs & Debuffs auras: Timer Text Color: Right-click for Low and Medium colors and the Low Color threshold.
### Bugfix
- Fix combo points on TargetFrame getting covered by the elite dragon with Classic Frames (HD Elite).
- Fix Target/Focus auras not sorting exactly like Blizzard's with "Blizzard Default" on.
## Retail
### Tweak
- Misc: "Hide Objective Tracker during Arena" is now "Hide Objective Tracker during:" with a dropdown to pick Arena, Mythic and Raid.

# BetterBlizzFrames 2.1.5
## Forever
### New
- New Perplexity profile (www.twitch.tv/perplexity). Thank you for sharing!
### Tweak
- Update Mmarkers profile for Forever.
- Fix position of PvP icon on Player/TargetFrame when using No Portrait.
- Classic Frames bronze tint setting now also tints No Portrait borders (will prob revisit this in the future a bit)
### Bugfix
- Fix rogue poisons and shaman imbues etc missing from the player buffs with BBF's aura settings enabled on WoW Forever.
## Retail & Forever
### New
- Misc: "Classic Frames: HD Texture by Mo" setting. Replace the older classic frame textures with higher def ones made by Mo. Thank you for the contribution!
- New Corkiri/Mo profile (www.twitch.tv/corkiri). Thank you for sharing!
- New Hansol profile (www.twitch.tv/hansol). Thank you for sharing!
- Dark Mode: "Elite Texture" now has a right-click window with Desaturate and a new "Elite Texture Brightness Tweak" slider.
- Misc: "Druid: Only show mana" setting. This will only show mana on playerframe even in other forms like cat/bear/moonkin. (Intended usage if you have a separate addon/PRD for energy/rage/etc display)
### Tweak
- Dark Mode: Elite textures are now a bit darker by default (brightness offset lowered from 0.25 to 0.1).
- Dark Mode: Add breathbars and swing timers to dark mode
### Bugfix
- Fix the clickthrough settings for Player/Target/Focus. Thank you @DecepUK for the fix.
- Fix Smooth Bars setting sometimes causing the overshields texture to not be visible on PRD.
## Classic
### New
- New "Hide Dragons" setting for Target/Focus that hides the elite dragons on target/focus. (ported from retail)
- PlayerFrame: "Hide Lvl" setting, replacing the non-working "Hide Role Icon". Hides the level on PlayerFrame only.
### Bugfix
- Fix the high level skull still showing on Target & Focus with "Hide Max Level Text" set to Always.
## All Versions
### New
- Font & Textures: "Change XP/Reputation Bar Texture" setting. (at the very bottom)
- General: PlayerFrame Hide Lvl setting. Specifically for just hiding PlayerFrame level and not Target/Focus in the same go.
### Tweak
- Tapped gray color when health/name colors is enabled now always gets prio and updated immediately on both health and names.

# BetterBlizzFrames 2.1.4
## Forever
### New
- Misc: "Bronze Tint Options" dropdown next to "Classic Frames: Bronze Tint". Choose which elements get the bronze tint: Player/Target/Focus/PartyFrame, Castbars and Minimap (all on by default).
### Tweak
- BetterBlizzFrames now enables Blizzards threat meter on TargetFrame by default. I feel this is relevant for Forever and "Hide Threat Meter" is still a setting in BBF and now also with a new "Keep it shown while Tank specced" setting.
- Classic Frames: Bronze Tint now takes priority over Dark Mode on the elements it's enabled for.
- Classic Frames: Bronze Tint now also tints the borders of alternate power bars the Target/Focus threat display and the Classic Breath/Status Bars.
- Classic Frames: Bronze Tint now also works on Classic Castbars without needing Classic Frames enabled.
- Dark Mode now also darkens the PvP circle background.
- Center Names: Adjust name width and position on Player/Target/Focus to fit WoW Forever better.
- Tweak "Mirror TargetFrame" setting so it doesnt hide the level circle on WoW Forever and positions levels properly.
- Update the Forever profile.
### Bugfix
- Fix combo points not updating their color until reload when toggling Bronze Tint.
- Fix Stealth Indicator error after the latest WoW Forever patch.
- Fix Smaller Level Circle position with Symmetric PlayerFrame.
## Retail & Forever
### New
- Minimap Tweaks: "Hide Minimap Title" setting.
- Hide Threat Meter: Right-click to keep it shown while Tank specced (on by default).
- Legacy Combo Points: "Only Show Active Combo Points" setting. Only shows a combo point and its background while you actually have it, instead of always showing every background.
### Tweak
- Legacy Combo Points: Blue Combos, Show Always, More Classes and Class Color moved into the right-click window together with the position sliders.
- Improve Quest Indicator (was missing detection on some quests).
### Bugfix
- Fix Legacy Combo Points "Show Always" not working for Rogue/Druid unless "Instant Combo Points" was also enabled.

# BetterBlizzFrames 2.1.3b
## Forever
### Tweak
- Update Xaryu profile with his Forever profile.
## Retail & Forever
### Tweak
- Classic Player Castbar now also enables Classic Status/Breath Bars

# BetterBlizzFrames 2.1.3
## Forever
### New
- Misc: "Smaller Level Circle" in Forever Tweaks. Reduces the level circle size on Player/Target/Focus a little bit.
- Classic profile (Forever profile renamed to Classic).
- New Forever profile (previous Forever profile renamed to Classic). This has bronze frames, hew HD elite dragons, and a bit more modern look but still using the Classic Frames.
### Tweak
- Adjust the size and position of the PlayerFrame Elite Texture (for default frames, not Classic) to fit the new Forever textures.
- Classic Frames: Improve level display on elite frames when using the HD dragon elite setting.
## All Versions
### New
- Dark Mode: Separated "Player/Target/Focus/PartyFrame" into a new setting (on by default).
### Tweak
- Improve Dark Mode handling for easier toggle preview without a lot of reloads needed.
- "Player Elite" setting now also shows elite texture on Target/FocusFrame if you target yourself.
- Update Ceit profile (www.twitch.tv/ceitxd)
## Retail & Forever
### New
- Minimap Tweaks now has setting to adjust title size as well, and also works with Classic Minimap setting.
- Add back Masque support for Auras.
- Add option to show player castbar text background while having pixel borders on
### Tweak
- Added Blizzards blue crafting cast color instead of it just being gray/white when enabling something that needs castbar colors.
### Bugfix
- Fix castbars flashing white at completed cast with some settings (texture swap only for example)

# BetterBlizzFrames 2.1.2b
## Forever
### Bugfix
- Fix "Hide 2nd name" not removing PlayerFrame's 2nd name
- Fix "Hide Combat Glow" not working if right-click autoattack was enabled on a mob but not actually in combat.
- Fix a secret error related to player name workaround for weird blizz API

# BetterBlizzFrames 2.1.2
## Forever
### New
- Misc: "Rogue & Druid: Retail Combo Points". Use the retail style combo points for druid and rogue. (These settings work with all the Move Resources etc)
- Adjust PRD: "Hide PRD Combo Points". Hides the combo points on the Personal Resource Display while keeping the ones under the PlayerFrame.
- Adjust PRD: "Show on PRD with no target nameplate". With "Show resource on target nameplate" on, the resource is now only shown on the target nameplate and hidden when you have no target, unless you enable this.
### Tweak
- Remove warnings about Blizzard bug making addons not remember saved settings, this is finally fixed by Blizzard.
- Fix the "Instant Combo Points" setting now that the Blizzard bug has been fixed.
- Fix Stealth Indicator using the wrong texture on WoW Forever when using Classic Frames.
- Tweak Classic Frames's level text and high level skull texture to fit better.
- Dark Mode: Add the minimap day/night border to it.
### Bugfix
- Fix "Hide Combat Glow" not working properly on Forever.
- Fix an issue of the level background texture disappearing and not coming back due to a Blizzard bug.
- Fix PlayerFrame not showing Player name with some settings after the new Forever patch.
- Fix TargetFrame not updating name sometimes after the new Forever patch.
- Fix "Hide ActionBar Cast Animation" not hiding it for channels.
## All Versions
### New
- Misc: "Smooth Bars". Apply a smooth animation to the health and mana bars on Player, Target and Focus (plus the Personal Resource Display on Midnight & Forever) when they lose or gain health/mana. Thank you to Mo for contributing a working blueprint here!
- Misc: "Current HP Only & Center on Bars". Shows only the current health/mana on bars and centers them on the bar.
## Midnight & Forever
### New
- Misc: "Force Fit Player/Target/Focus Names". Scales down longer names to fit without truncation, within reason.
- Misc: "Tweak Extra Bar Textures". Changes the mana feedback and heal prediction textures to use the same texture as the bar, instead of the default older one that looks out of place.
### Bugfix
- Fix an issue with Legacy Combo Points not showing combo point background.
- Fix an issue with healthbar textures when using big player healthbar and Classic Frames setting with the texture being cut in half.

# BetterBlizzFrames 2.1.1
## All Versions
### New
- Classic Frames: HD Elite Dragons (in Misc). Replaces the dragons with the newer HD ones when using Classic Frames.
- Quest Indicator: Shows a quest icon on Target and FocusFrame for quest mobs. Located top right in /bbf with more settings for it in advanced settings.
- Add "Hide Pet ActionBar" setting in Misc.
### Tweak
- BBF now unclamps the minimap by default so you can move it closer to the edges of your screen if you want to instead of the silly edit mode restriction Blizzard does.
## Forever
### Tweak
- Add castbar background to dark mode
- Classic Frames setting now has "Bronze Frames", "Gray Actionbars" and "HD Elite Dragons" settings in the popup window too (these are in the Misc section too)
- The show mana while in other forms for Druids setting is now for all druid specs on Forever (as opposed to resto only on retail where that makes more sense). This is no longer enabled by default with this change but you might still have it on because of it being a previous default so turn it off in Misc if you dont want it.
### Bugfix
- Temporary disable "Instant Combo Points" setting due to Blizzard bugs and this causing an error because of it.
## Midnight & Forever
### New
- Minimap tweaks setting in Misc. Can move/size the minimap a bit and hide stuff.
### Tweak
- Add PRD borders to dark mode
### Bugfix
- Fix Target/Focus castbar being too far to the left when the Target/Focus had 0 auras and aura settings were disabled. Due to this you may notice your castbar shift position now if you adjusted it for a target without buffs.
## Midnight
### Tweak
- Tweak combo points/resource movement handling, should get rid of some annoyances while tweaking settings.
- Fix a lot of combo points issues. Especially related to no portrait and getting in vehicles while in combat. Lots of moving parts here so if any issues arise from these changes please lmk.

# BetterBlizzFrames 2.1.0b
## Forever
### Tweak
- Bronze Tint for Classic Frames setting now also does Castbars and Minimap and has had its color tweaked slightly.
- Fix legacy combo points being misaligned a bit and fix the settings for them in Misc section.
- Some position tweaks for classic minimap setting.
- "Hide Realm Names" removed in favour of "Hide 2nd Name" setting instead. This was causing names to only show first name. The setting is now reset and off by default.
### Bugfix
- Fix bag icons being desaturated by the "Remove Bronze Tint from ActionBars" setting.
- Fix the main bag icon being hidden.
- Fix "Hide Mana Feedback" sometimes showing the feedback animation again.
- Fix the PvP faction icon on the PlayerFrame sometimes being hidden.
## All versions
### Tweak
- Classic Frames: The elite dragon on Target/Focus now keeps its normal gold/silver color when using Dark Mode. If you are using a texture pack or smth you may have to replace the "eliteOverlayClassic.tga" file in the BBF media folder.
### Bugfix
- Fix an issue that would cause a lua error in combination with TRP3


# BetterBlizzFrames 2.1.0
## Forever
## PSA
- There is a Blizzard Bug on WoW Forever Beta with addons atm making them fail to save/load settings. Nothing I can do. Deleting your saved variable files while logged out seems to fix it, at least for a while. Blizz pls.
### New
- Add a new simple "Forever" core profile meant as a quickstart for the classic feel ui.
- Tweak "Starter" and "Bodify" profile, mostly to uncheck hide bags bar for WoW: Forever as this can seem odd at first.
- Add new "Remove Bronze Tint from ActionBars" setting in Misc.
- Add new "Add Bronze Tint to Classic Frames" setting in Misc.
- Add new "Classic Minimap" setting in Misc.
### Tweaks
- Lots of minor tweaks to different stuff, adding missing stuff to dark mode, changing some colors, etc.
### Bugfix
- A couple of minor bugfixes.
## Midnight
### Tweak
- Add missing default party frames petframe to darkmode.

# BetterBlizzFrames 2.0.9b
## Forever
- Very early work in progress version of BBF for WoW: Forever!
- 2.0.9b: Fix a lua error on Druid due to missing frame in Forever.

# BetterBlizzFrames 2.0.9
## Forever
- Very early work in progress version of BBF for WoW: Forever!

# BetterBlizzFrames 2.0.8c
## Midnight
### Tweak
- Rename the recently added Expressway font to Expressway (BBF) to avoid potential conflicts with other fonts.
- Fix some issues with Big Player Healthbar setting and textures used with various settings and especially the alt frame texture for spriests etc. Glow, FrameTexture tweaks etc.

# BetterBlizzFrames 2.0.8b
## All versions
- New settings in Misc section for BBF's GUI to Force English Language and change Font and Font Size for the GUI.
- Existing translations for other languages have been updated and new translations for all other languages have been added.
- Known issue with translations: Some languages will need some tweaks and especially tweaks to lenght of strings and overlapping. If theres a lot of issues probably use the new "Force English" setting in Misc for now.
## Midnight
### Bugfix
- Fix attempt for class colors sometimes being stale on Target/Focus/ToT frames after changes from last patch 2.0.8

# BetterBlizzFrames 2.0.8
## Highlights (Retail)
- Hunter & Shaman combo points for Tip the spear and Mealstrom buff.
- Hide Pet/ToT Mana now supporting default frames and stretches the healthbar bigger.
- Druid blue overcharges combos back.
![bbfShamanCombos](https://github.com/user-attachments/assets/f4b0d017-6394-4211-bd70-a668ab5bd8a0)
![bbfHideToTManas](https://github.com/user-attachments/assets/abbbcdee-9ab4-4a52-aba4-c3c095f41f10)
## Midnight
### New
- Misc: "Shaman: Mealstrom Weapon Combo Points". Enhancement now gets a Rogue-style combo point bar for Maelstrom Weapon stacks on PlayerFrame and PRD/Target Nameplate.
- Misc: "Hunter: Tip of the Spear Combo Points". Survival now gets a Rogue-style combo point bar for Tip of the Spear stacks on PlayerFrame and PRD/Target Nameplate.
- New Hide PetFrame Mana setting that also makes the healthbar bigger (Misc).
- New Hide ToT Frame Mana setting that also makes the healthbar bigger (Misc).
### Tweak
- Druid Blue Combopoints are back (Feral's Overflowing Power from Berserk/Incarn showing blue combo points). This has always been on by default but since theyve been out of commission for a hot minute it might surprise you with them being back on.
- Custom Health Color and Class Color Overrides are back, kind of. They work on friendly units and enemies in arena specifically, otherwise it defaults to normal class colors.
- Tweak all cooldown frames to make sure they properly display the cooldown text on very short durations as well.
- Tweak mask on PetFrame when using No Portrait to avoid health/mana bleeding outside of border.
- Misc section has now been organized a little bit in the GUI.
### Bugfix
- Fix a Blizzard bug with Rogue combo points not being centered on the Personal Resource Display when talented into 6 or 7 combo points. BetterBlizzPlates already had this but now BetterBlizzFrames does too.
- Fix a Blizzard bug causing breath bar (and other similar bars) to stay hidden after opening Edit Mode. Blizzard hides this bar when opening Edit Mode and they never re-show it... GG.
- Fix an issue with manabar text hidden + no portrait settings causing it to show again after reload/loading screens.
- Fix an issue with OCD Tweaks combined with no portrait causing some weirdness with the frames.
- ToT Offset (Castbar settings) while the new 12.1 aura settings are enabled works again. Thanks to Hatsu @ Discord for suggestion and proof of concept.
## All versions
### New
- Quick Hide Castbars: New right click option to always hide the castbar instantly, also when the cast was successfully interrupted (normally the castbar is kept up in that case to show the interrupt).
### Bugfix
- Fix "Move Resource" settings unchecking itself due to a mistake in the class specific settings for it.
## Classic Era
### New
- New Color Shamans Blue setting (Misc). Colors Shamans their blue color. On Era and only Era they are the same pink as paladin, this setting avoids that. Enabled by default, uncheck it to keep the pink Blizzard color.

# BetterBlizzFrames 2.0.7b
## Midnight
### Bugfix
- Fix some new (and old) issues with the No Portrait skip settings; multiple other places only checked for no portrait setting and not if they were skipped or not causing lua errors.
### Tweak
- Restructure addon folders and get rid of unused files from the transition period between tww to midnight and from all the different classic updates slowly getting the retail treatment.

# BetterBlizzFrames 2.0.7
## Midnight
### New
- "No Portrait" settings now have right click options to disable for certain frames and/or only enable for party frames.
### Tweak
- Move the "Zzz" rest animation a bit for no portrait.
### Bugfix
- Fix issue with overlapping auras in PvE due to private auras.
- Fix a lua error that could happen in combat if micromenu tried to resize in combat
## Classic Era
### Tweak
- Fix shamans not being class colored blue like intended (after the "Midnight patches" came to Era as well)
## All versions
- Add a check for new SweepyBoop setting messing with BetterBlizzFrames' class coloring settings and turn it off. Too many bug reports for this.

# BetterBlizzFrames 2.0.6e
## Midnight
### Tweak
- Minor tweak to auras to try avoid spammy buggy auras due to Blizzard API while waiting for fix.

# BetterBlizzFrames 2.0.6d
## Midnight
### Tweak
- Update Snupy profile (www.twitch.tv/snupy). Thank you for sharing!
- Update Saul profile (www.twitch.tv/saul). Thank you for sharing!
- Fix Queue Status Eye's frame strata when moved.
### Bugfix
- Fix "Hide StanceBar" setting leaving a clickable area where it was hidden.
## All versions
### Tweak
- Add a hidden close button for the profiles sidebar in the top right corner of it that shows on mouseover.

# BetterBlizzFrames 2.0.6c
## Midnight
### New
- The Big Healthbar setting for PlayerFrame for the No Portrait setting (from Wildu) has now been extended to work with default frames, mirror targetframe, classic frames and also the "no portrait: pixel border" settings. It's also been moved from Misc to under PlayerFrame as "Big Healthbar" in general section of /bbf.
### Tweak
- Make BBF's new auras follow Blizzards PvE filter for which debuffs to show in PvE. By default Blizzard only shows your own debuffs while in PvE and now BBF does the same. It can be changed by enabling the no filter CVar from Blizzard and BBF will follow that too: noBuffDebuffFilterOnTarget

# BetterBlizzFrames 2.0.6b
## Midnight
### Tweak
- Update Jazggz profile (www.twitch.tv/jazggz). Thank you for sharing!
- Update Dissonance profile (www.twitch.tv/dissonancewow). Thank you for sharing!
### Bugfix
- Fix an issue causing the purgeable border on auras on the new aura settings to get stuck hidden

# BetterBlizzFrames 2.0.6
## Midnight
### New
- Every filter setting for Target/FocusFrame now has a "Friendly/Enemy" toggle box. So you can for example show only your buffs on Friendly Targets but all buffs on Enemy Targets.
- New "Dispellable" filter for debuffs on Target/Focus. 
- New Ceit profile (www.twitch.tv/ceitxd). Thank you for sharing!
### Tweak
- Finally fix "Mirror TargetFrame" setting for Midnight. Makes the Player Portrait round; a mirrored version of TargetFrame.
- Add a tiny crop on spec icons for spec icon portraits setting (to hide borders sticking out)
- Tiny tweak to ocd setting and level position.
### Bugfix
- Fix "Purgeable" filter to not rely on whether you can dispel or not but just the nature of the buff if its dispellable or not.
- Fix castbars flashing white on some castbar color settings at the end of cast.
- Fix a spacing issue between Target/FocusFrame and auras with aura settings enabled and some specific filters.
- Fix an issue with glows on auras not showing on friendly units.

# BetterBlizzFrames 2.0.5
## Midnight
### New
- New Kaaaz profile (www.twitch.tv/KaaazTTV). Thank you for sharing!
- New "Hide purge texture" setting
- New "Show purge texture on friendly too" setting.
### Tweak
- Update Venruki profile (www.twitch.tv/venruki).
- Fix the purge texture showing on friendly buffs unintentionally. Its now an optional setting instead.
- Fix "Only mine" filters for Buffs and Debuffs for Target/FocusFrame applying where it doesnt make sense; "Only mine" on Enemy Buffs for example. "Only mine" is now only active for friendly buffs and enemy debuffs.
- Filtered Buffs Icon now also gets disabled if "Show Buffs" is not enabled.
- Filtered Buffs Icon now properly also gets Pixel Border if thats enabled (not only when dark mode is also enabled)
### Bugfix
- Fix "Hide Boss Frames" causing errors.
- Fix an issue with blacklist + "Show Mine" tag filtering the buff anyway.
- Fix "Big Debuffs" setting showing too many debuffs on friendly units due to a mistake in the filter.

# BetterBlizzFrames 2.0.4
## Midnight
### New
- "Enlarged Aura" is back as an option in the whitelist for Target & Focus. Can be combined with Important Glow for a separate (or same) color to the Important one. Scale it with "Enlarged Aura Scale" and sort the enlarged block first or last with "Sort Enlarged First". Player auras keep their Edit Mode size but still glow and sort with the block. Your old whitelist ticks and Enlarged Aura Scale carry over.
- The "Important Glow" setting is back for whitelisted auras. Reminder that this only works for debuffs on enemies and buffs on friendlies.
- New "Important" and "Defensives" filters under Show BUFFS and "Crowd Control" under Show DEBUFFS on Target, Focus and Player auras. Use them if you want a frame to show nothing but those auras. "Important Auras First" is still there and only moves them up front and scales them up. Unlike the whitelist/blacklist these work on every unit.
- "Max Buffs" and "Max Debuffs" are back under Target & Focus Aura Settings but they are scuffed for now. Tldr is it cannot get properly fixed until new Blizzard API in 12.1.5.
### Tweak
- ENABLED: When Dark Mode is enabled the "DarkMode: Nameplate Resource" is now on by default as well. Due to this change it mightve turned on for you but can still be turned off under Dark Mode top left in /bbf.
- Fix whitelisted auras not sorting before others as intended (even without whitelist filter enabled).
- Aura glow settings are no longer locked behind "Important Auras First", the matching filter on that frame enables them too.
- "Under one min", "Only mine" and "Purgeable" now only narrow the normal auras and no longer hide important/defensive/crowd control auras.
- Add EllesmereUI partyframe support for party castbars.
### Bugfix
- Fix a potential lua error from hiding/showing minimap buttons in combat with that setting.
- Fix dark mode color for nameplate/PRD resource setting.
- Fix potential issue with TargetFrame combo points setting that could sometimes not update properly on certain events.
- Fix "Dead/Unconcious" text layer on ToT Frame for Classic Frames setting after recent changes.

# BetterBlizzFrames 2.0.3
## Midnight
### New
- New setting "Sort purgeable buffs first" to move purgeable buffs ahead of other Target/Focus buffs (after important auras, defensives and whitelisted auras). Covers enrage effects too.
### Tweak
- REMOVED: Loss of Control Scale is removed cuz edit mode now has settings for it. Set it with edit mode instead.
- ENABLED: Raise Target/Focus Castbar Strata is now enabled by default in the addon. All this does is make sure the target/focus castbar is on top of other elements and not hidden under. It may have turned on for you and you can turn if back off in castbar section if for whatever reason this does not fit your UI setup but most people should have this on.
- Update the pvp blacklist ever so slightly with a few added IDs.
### Bugfix
- Fix a secret error in class color stuff.
- Fix issues with purge textures on auras for both magic and enrage effects.
- Fix a layer issue mistake in earlier update to Classic Frames setting.
- Fix a potential party castbar issue with them not attaching to the correct frame, especially with other addons enabled.

# BetterBlizzFrames 2.0.2e
## Midnight
### Bugfix
- Fix arena surrender aftter API rename
- Fix aura settings sometimes causing aura types in wrong order. Buffs first on enemy for example.
- Race Indicator dead cuz race info is secret, fix lua errors. Idk if worth keeping now but I'll decide on that later.
- Fix "Hide manatext on all bars" bugging in combination with classic frames setting.

# BetterBlizzFrames 2.0.2d
## Midnight
### Bugfix
- Remove some debug prints left in by accident

# BetterBlizzFrames 2.0.2c
## Midnight
### Tweak
- REMOVED: Party Frame scale is removed cuz edit mode now has settings for it. Set it with edit mode instead.
- Tweak castbar position values a bit (so theyre identical to default by default). You might have to tweak your values a bit again if you notice this (apologies).
- Move "Raise Castbar Strata" setting into castbar section from Misc.
- Tweak some layer issues between tot frames, classic frames, and castbars.
### Bugfix
- Fix "Raise Castbar Strata" setting not working properly.
- Fix "modern role icons" setting causing new secret errors in 12.1
- Fix color error when BBP's npc colors was enabled.
- Fix new 12.1 aura layer issues.
- Fix Class Color replacement "One Color for All" setting not working after I disabled the custom coloring, this can still function ofc.
- Fix Friendlist Class Colors setting.
## All versions
### Tweak
- Fix some locale key mistakes from a while back causing wrong text here n there.

# BetterBlizzFrames 2.0.2b
## Midnight
### New
- Add new setting to separate aura row width between Target/Focus (ill add more of these split settings later prob)
### Tweak
- "Remove Debuff Color Border" now works on Player auras as well, and with Dark Mode: Auras or Pixel Border Auras enabled debuffs get that same border instead of nothing, matching the look of buffs.
- Clean blacklist & whitelist from old named entries (not spell ids) and disallow name entry.
- Force player aura spacing "Horizontal Padding" to the default value of 5 because I made an oopsie here. If you had changed this you will have to tweak it again :x
- Update Saul profile (www.twitch.tv/saul)
- Improve No Portrait: Pixel Border.
- Fix auras not being scaled with the Target/FocusFrame like how default auras are.
### Bugfix
- Fix secret errors in custom class colors. Custom class colors are dead I think though :/
- Fix issues with No Portrait: Pixel Border
- Fix issues with castbar positioning for Target/FocusFrame.
- Fix Highlighted Auras Scale not saving its value after reload.
- Fix Remove Debuff Color Border for auras not applying a dark border

# BetterBlizzFrames 2.0.2
## Midnight
### New
- Aura settings has been completely remade with the new 12.1 API. Filters, Sorting, Glows, etc. You will have to re-do your aura settings.
### Tweak
- Tons of things to make things work on 12.1. Too many to mention x.x
- Make UnitFrame castbar texture setting affect party castbars.
### Bugfix
- Fix TRP3 names being active on npcs and causing some issues.
### Notes
- I want to thank Verz and Muleyo for helping me understand some of the new 12.1 API with examples and stuff. Thank you<3
- Please report any issues as always.
## All versions
### New
- Target Text setting now has right click options to move the text ouside of the castbar and also to hide it for npcs.
## Classics
### New
### Bugfix
- For Wrath enable the same unified classic version of the addon as Wrath still loaded older version files.
- Fix texture unitframe healthbar, manabar & castbar not affecting the default party frames.

# BetterBlizzFrames 2.0.1c
## Classics (Era, TBC & MoP)
### New
- "Larger Frames" setting for default Party Frames (Non-raid). Makes them similar to TargetFrame. On by default while "Bigger Healthbars" is enabled and optionally under PartyFrames in /bbf otherwise.
- "Cast Target Text" setting in Castbars section. This shows name of true target of spell cast inside the castbar. Same as on retail just ported to classics now.
- "Cast On Me Highlight" setting in Castbars section. Red highlight around castbar when the cast is being casted on you (true target, no macro workaround)
## Midnight
### Bugfix
- Fix castbars showing normal cast/channel texture on an uninterruptible cast with certain specific settings. (2.0.1d: fix a missing check causing lua errors)

# BetterBlizzFrames 2.0.1b
## Retail
### Tweak
- Update Nahj profile (www.twitch.tv/nahj)
## TBC
### Tweak
- Add missing kick spell id for LossOfControl

# BetterBlizzFrames 2.0.1b
## Classic Era/SoD
### Tweak
- Remove Era Player Castbar Moving in BetterBlizzFrames since it now exists in Edit Mode. Use Edit Mode instead.
- Add some tweaks to OCD Tweaks setting that fixes Blizzards position of ToT and Pet Health/Manabars and Portrait.

# BetterBlizzFrames 2.0.1
## Midnight
### Bugfix
- Bugfix in the big player healthbar setting fixing some texture height issue. Again PR by Wildu, thank you!
## Classic Era/SoD
### New/Bugfix
- Quick patch update for Classic Era/SoD version of addon to the TBC version so it works on new Blizzard patch. Might need to sort a few things later on. Please report issues.

# BetterBlizzFrames 2.0.0e
## Midnight
### New
- Big Player Healthbar setting in Misc from a PR by Wildu. Thank you for your contribution! At the moment this only works for the "No Portrait" setting specifically. I plan to extend it to the No Portrait pixel and also default frames when I find the time.
## The Burning Crusade
### Bugfix
- Fix OCD Tweaks setting

# BetterBlizzFrames 2.0.0d
## The Burning Crusade
### Bugfix
- Fix party frame alpha setting not sticking on reloads. (This needs a few more tweaks, for pet frames etc, need to look at blizz code)

# BetterBlizzFrames 2.0.0c
## The Burning Crusade
### Bugfix
- Fix some errors and do some early adjustments for the new TBC patch. Please report issues.

# BetterBlizzFrames 2.0.0b
## Midnight
### Tweak
- OCD Tweaks: Change the position of level text slightly for Player/Target/FocusFrame. Should hopefully be properly positioned for everyone now.
## The Burning Crusade
### Tweak
- Add a fix for Blizzards sloppy code that positions FocusFrame healthbar center statusbar text wrong if the frame was small (Large Frame disabled in Edit Mode).

# BetterBlizzFrames 2.0.0
## Midnight
### New
- Add buff/debuff max limit setting for Target/Focus in Buffs & Debuffs section.
- Add Personal Resource Display settings. Legacy Style PRD that reverts the look back to how it was pre 12.0.7 (Misc) and re-texture settings (Font & Texture). These settings already exist in BBP but now also in BBF for people without BBP.
### Tweak
- Add a workaround fix to stop showing double names when HealthBarColor addon was also enabled.
- Add a workaround fix for "Arena Names" for ToT frame names.
- Fix "Stealth Indicator" texture for the no portrait settings.
- Some minor tweaks for Classic Frames setting (gaps around bars)
- Update Nahj profile (www.twitch.tv/nahj)
- Update Dissonance profile (www.twitch.tv/dissonancewow)
### Bugfix
- Classic Frames: Fix statusbar text and level text not being positioned correctly on chinese client with Classic Frames setting on.
- Fix potential lua error from entering/leaving arena while in combat with Minimap Hider setting on.
- Fix purge texture recolor not working.
## The Burning Crusade
### Tweak
- Remove Wyvern Sting DoT (not CC) spell ids from LoC CC list.

# BetterBlizzFrames 1.9.9g
## General
### Tweak
- Tweak party frame getter for party castbar position for Grid2
## Midnight
### Bugfix
- Fix secret errors from TRP3 functions. By keyboardturner @ GitHub. Thank you for your contribution!

# BetterBlizzFrames 1.9.9f
## Midnight
### Bugfix
- Fix lua error from instant combo points setting after changes to PRD from Blizzard

# BetterBlizzFrames 1.9.9e
## Midnight
### Bugfix
- Even more fixes for font settings for 12.0.7

# BetterBlizzFrames 1.9.9d
## Midnight
### Tweak
- WoW 12.0.7 comes with more bugs. Important aura filter is broken because of Blizzard and shows a bunch of trash auras. Temporarily disabled important auras until Blizzard fixes it.

# BetterBlizzFrames 1.9.9c
## Midnight
### Bugfix
- More fixes for font settings for 12.0.7

# BetterBlizzFrames 1.9.9b
## Midnight
### New
- New JFarm profile (www.twitch.tv/jfarm_ & www.youtube.com/@Jfarm_). Thank you for sharing.
### Bugfix
- Fix lua error in unitframe font change setting

# BetterBlizzFrames 1.9.9
## Mists of Pandaria
### New
- Add Edit Mode transparency setting (Misc & in Edit Mode menu)
- Add PartyFrame range alpha setting (General)
- Add Improved AddonList setting (Misc)
### Bugfix
- Fix Target/FocusFrame background texture being too low on Minus mobs
- Fix adding duration to smoke bomb aura for MoP.
- Fix PlayerFrame elite texture being wrong size after MoP changes.
## Midnight
### Bugfix
- Fix "Hide Player Resource/Power" hiding some classes resources despite ignore setting being enabled.
## Classic Era
### Bugfix
- Fix Player Castbar not getting moved with settings after removing it for MoP & TBC.

# BetterBlizzFrames 1.9.8e
## Mists of Pandaria
### Bugfix
- More tweaks and fixes for the new 5.5.4 patch.
## Era
- Fix lua error due to missing check for focus castbar (which doesnt exist on Era)

# BetterBlizzFrames 1.9.8d
## Mists of Pandaria
### Bugfix
- More tweaks and fixes for the new 5.5.4 patch.

# BetterBlizzFrames 1.9.8c
## Mists of Pandaria
- More adjustments and bugfixes to work around new Blizzard spaghetti.
- Fix issues with bigger healthbar setting.
- Disable Player/Target/Focus scale settings now that Edit Mode handles this. You have have to tweak ur settings in edit mode now.
## TBC
- Disable Player/Target/Focus scale settings now that Edit Mode handles this. You have have to tweak ur settings in edit mode now.

# BetterBlizzFrames 1.9.8b
## Mists of Pandaria
### Tweak
- Update to support MoP patch 5.5.4. Patch 5.5.4 was big and this is just a quick update and might require some minor bug fixes here and there, please report bugs!

# BetterBlizzFrames 1.9.8
## Midnight
### New
- Hide PlayerFrame setting (General).
### Tweak
- "Hide PlayerFrame 2nd Bar Resource" (Misc) now also works with both default frames and classic frames.
- Add same Player Castbar tweaks to "PetCastingBarFrame" aka Vehicle casting bar. (Untested, /pray)
- Made the "Arena Optimizer" (Misc) setting more annoying with it's print when changing CVars so it is hopefully more noticeable and getting people to either turn off the message or let them figure out why their CVars change if theyve imported a profile from someone else where it was enabled.
- Castbar Quick Hide tweak for channeled casts now hides immediately again (but not when a castbar is kicked).
### Bugfix
- Attempt fixes for some issues with Kick Popup showing wrong stuff.
- Fix issue with rogue combo point size on first time login (not reload) with Classic Frames enabled.

# BetterBlizzFrames 1.9.7g
## Midnight
### Tweak
- Now checks for tullaCTC handling of aura cooldown text and ignores BBF setting if thats the case.
### Bugfix
- Fix error related to darkmode and tooltips due to secrets.

# BetterBlizzFrames 1.9.7f
## All versions
### New
- New setting for Party Castbars to force anchoring to default party frames instead of detected party frames addon. (Castbars section)
## Midnight
### Bugfix
- Fix "Classic Castbar" setting for Player Castbar sometimes showing a big non-classic glow texture.

# BetterBlizzFrames 1.9.7e
## Midnight
### Tweak
- Tweak chat filters to add a few more spammy system messages and improve the detection method.

# BetterBlizzFrames 1.9.7d
## Midnight
### Tweak
- Tweak most chatframe filters to use Blizzard globals instead so it also accounts for localization and not just English.
## All versions
### Tweak
- Party Castbars now supports other party addons as well (DandersFrames, ElvUI, Cell, Grid2, VuhDo & ShadowedUnitFrames)
- Interrupt logic: Replace IsSpellKnown API call with IsPlayerSpell because IsSpellKnown returns false on known spells on some clients causing interrupt logic to not detect an interrupt.

# BetterBlizzFrames 1.9.7c
## Midnight
### Bugfix
- Fix layer issue introduced in 1.9.7b showing Stealth Indicator above PlayerFrame unintentionally. 

# BetterBlizzFrames 1.9.7b
## Midnight
### Bugfix
- Fix an issue with party castbars getting stuck on if party members left group while casting.
- Fix overshield not updating immediately on the PRD when it was set to shown in combat only.
- Fix a layering issue with overshields on normal UnitFrames.
- Fix nil error related to new party castbars and castbar coloring.
## All versions
### Tweak
- Update the new Midnight Stealth Indicator logic for all other versions too (and fix it for TBC).

# BetterBlizzFrames 1.9.7
## Midnight
### New
- Party and Pet castbars are back and working!
- Overshields is fixed and back. If you have used an alternative then either turn off this setting or the alternative so you dont run it twice. (And again huge thanks to Verz (MiniCC, FrameSort, etc) for being the goat and helping me a bit here)
- Hide External Defensives Tooltip (Misc).
### Tweak
- BetterBlizzFrames now makes External Defensives clickthrough by default so you can actually move your camera.
### Bugfix
- Fix "Arena Names" on Target/Focus sometimes showing wrong name.
## The Burning Crusade
### Bugfix
- Add another detection method for spell interrupt ids so Earth Shock (and maybe others) should hopefully be picked up more consistently now.
- Fix Overshields for enemy units showing absorb on entire healthbar (since they dont have proper health info in TBC). It will now just hide unless you have MiniHealthNumbers addon. If you get MiniHealthNumbers to calculate health on enemy units overshields will work on enemy targets.

# BetterBlizzFrames 1.9.6d
## Midnight
### Tweak
- Fix "Fix ActionBar Cooldowns During CC" removing existing cooldown entirely on macros for items (Trinket macro).

# BetterBlizzFrames 1.9.6c
## Midnight
### Tweak
- Fix and improve PlayerFrame stealth indicator (Misc) for Midnight.

# BetterBlizzFrames 1.9.6b
## All versions
### Tweak
- Add helper functions to make adding fonts & textures via custom code a little simpler. Guide in Font & Textures section updated, can now just use "BBF.AddFont("Fontname")" and "BBF.AddTexture("Texturename")".
## Midnight
### Bugfix
- Fix forbidden error on darkmode tooltip hook.
## The Burning Crusade
### Bugfix
- Fix custom code font validator

# BetterBlizzFrames 1.9.6
## Midnight
### New
- Cast Target Text: Show true target of who the spell is being cast on (Castbars section).
- Cast On Me Highlight: Show red highlight around the castbar when the cast is being cast on the player (Castbars section).

# BetterBlizzFrames 1.9.5l
## Midnight
### Tweak
- Tweak darkmode aura border to show beneath the purge texture on target/focus frames.
### Bugfix
- Fix the Midnight version of "Fix ActionBar Cooldowns during CC" (Misc) not working properly as intended when you get CC'ed.
## All classics
### Bugfix
- Fix combination of Bigger Healthbars (and disabled on PlayerFrame) + PlayerFrame No Mana + Elite Frame texture causing it to use the wrong texture.

# BetterBlizzFrames 1.9.5k
## Midnight
### Tweak
- Update Dissonance profle (www.twitch.tv/dissonancewow)
## Mist of Pandaria
### Tweak
- Healing Absorb on Player/Target/Focus now appear identical as the ones on raidframes (dark overlay instead of green tint).
## Classic Era
### Bugfix
- Fix status text on healthbars not being postioned correctly with Bigger Healthbars enabled from a previous patch adding the hide mana settings.

# BetterBlizzFrames 1.9.5j
## All versions
### Bugfix
- Fix issue with custom font addition validation causing fonts to not be added.
## The Burning Crusade
### New
- Add "Improved Addon List" setting to TBC as well (Misc).
### Tweak
- Update absorb stuff to work on TBC. The accuracy of it is TBD.
## All Classics
### New
- Add right-click options for "Bigger Healthbars" setting allowing you to disable it on individual frames.

# BetterBlizzFrames 1.9.5i
## Midnight
### Tweak
- Add Bartender4 support for "Fix ActionBar Cooldowns During CC" (Misc).

# BetterBlizzFrames 1.9.5h
## All versions
### Bugfix
- Fix an issue with adding fonts via custom code causing lua errors for others not having the font after Blizzard changes. Now it just uses default font if missing custom font.

# BetterBlizzFrames 1.9.5g
## Midnight
### Bugfix
- Fix lua error with hiding Dispel Overlay (this setting is likely gone now in 12.0.5, use Blizzards settings to hide it).

# BetterBlizzFrames 1.9.5f
## All versions
### Bugfix
- Fix issues related to font settings causing lua errors.

# BetterBlizzFrames 1.9.5e
## TBC
### New
- Add new "Hide Player/Target/Focus Mana" settings in Misc. These work both together with the Bigger Healthbar setting and with it off and extends the healthbar. (i forgot in last)

# BetterBlizzFrames 1.9.5d
## Midnight
### Bugfix
- Fix a lua error related to darkmode tooltips.
## Classics (Era, TBC, MoP)
### New
- Add new "Hide Player/Target/Focus Mana" settings in Misc. These work both together with the Bigger Healthbar setting and with it off and extends the healthbar.
### Bugfix
- MoP: Fix issues with Bigger Healthbars setting and being in vehicle. Havent been able to test these for Era/TBC so not implemented there yet (if vehicles even exist).

# BetterBlizzFrames 1.9.5c
## Midnight
### Bugfix
- Fix a mistake in interrupt popup causing it to popup on abilities player was channeling and stopped.

# BetterBlizzFrames 1.9.5b
## Midnight
### Bugfix
- Fix a mistake in interrupt popup causing a lua error.

# BetterBlizzFrames 1.9.5
## Midnight
### New
- New setting for ChatFrame: Hide background (and tabs). Shows tabs on mouseover.
- "Zoom ActionBars" setting now also work for Dominos bars.
### Tweak
- Add more missed tooltips for the darkmode tooltip setting.
- "Quick Hide Castbars" setting no longer insta hides channel casts due to a combination of API restrictions and 20+ year old Blizzard bug making it so I cannot keep an interrupted channel castbar visible after kicking it.
- Hook Duration text on BuffFrame's aura with dark mode enabled due to Duration text changing position from Blizzard updates.
- "Class Color FrameTexture" setting now also works on the "Mini-PlayerFrame" etc settings.
- OCD Tweaks now also fixes duration text on player buffs/debuffs going up into the border after Blizzard decided that was a great idea.
### Bugfix
- Fix Kick Popup not working when kicking channeled casts due to a 20+ year old Blizzard bug (i forgot).
- Fix purge texture size on auras when the scale has been adjusted.
- Fix parts of OCD Tweaks setting being unintentionally active when No Portrait was enabled causing it to look weird and other glitches.
- Fix tooltip locale mistake on "Move Resource".
## Classic Era
### Tweak
- Add missing castbar icon X/Y offset sliders for player and pet. By Shadeqt@GitHub
- Improve darkmode setting for CompactPartyFrameMembers borders. By Shadeqt@GitHub
### Bugfix
- Fix many inconsistencies and some wrong values with castbar settings on Era. By Shadeqt@GitHub

# BetterBlizzFrames 1.9.4d
## Midnight
### New
- Add font outline & shadow settings for the Kick Popup feature. Outline is now default enabled.
## Titan Reforged
- Change Titan Reforged to load TBC files instead as a temporary solution because of new API changes. Very difficult for me to do any testing here so please report any errors with BugSack and BugGrabber.

# BetterBlizzFrames 1.9.4c
## The Burning Crusade
### Tweak
- Tweak Castbar Spark Heights to better fit castbars.
## Classic Era
### Tweak
- Add missing reputation bar to dark mode. By Shadeqt@GitHub
- Add bag icons to OCD Tweak's icon zoom. By Shadeqt@GitHub
### Bugfix
- Fix castbar icon border from darkmode showing without icon enabled. By Shadeqt@GitHub
- Fix capitalization mistake in some pet castbar settings. By Shadeqt@GitHub

# BetterBlizzFrames 1.9.4b
## All versions
- Add French localization by Timikana@GitHub. Thank you!
## Midnight
### Tweak
- Fix "Fix ActionBar Cooldowns in CC" setting in Misc for Midnight.
- Fix Nameplate/PRD instant combo points setting.
- Add ExtraActionButton1 to hide hotkey setting.
### Bugfix
- Fix actionbar font change not applying of first time login.
## Classic Era
### Tweak
- Thanks to Shadeqt@GitHub for all of these tweaks below.
- Add MinimapBorderTop to minimap darkmode (was not being darkened)
- Add dark borders to pet buff icons (PetFrameBuff1-16) with UNIT_AURA event hook for dynamic updates
- Add dark borders around castbar spell icons (target, player, party, pet) with proper lifecycle (created on enable, cleaned up on disable, matching aura border pattern)
- OCD icon zoom fix for pet and stance buttons
- Fix Hide Combat Glow for PetFrame

# BetterBlizzFrames 1.9.4
## Midnight
### New
- Kick Popup: Show icon + spellname of the spell you interrupted. (/bbf -> Extra Features right side)
### Tweak
- Castbar Quick Hide fixed again to not immediately hide if the castbar was interrupted (so you can see it got interrupted and by who).
- Sort some castbar color issues

# BetterBlizzFrames 1.9.3i
## Midnight
### Bugfix
- Add some secret checks to avoid potential errors.

# BetterBlizzFrames 1.9.3h
## Midnight
### Bugfix
- Fix healthbar sticking out a bit from frame on minus mobs for classic frames setting.
- Fix castbar color logic if classic castbars were enabled but not classic frames.
- Fix "DarkMode: Tooltip" covering gems on tooltip with dark overlay.
- Fix "No Portrait: Pixel Border" settings pixel border on minus mobs' manabar being out of position.
- Fix some player name changes not going through on login like RP names.

# BetterBlizzFrames 1.9.3g
## Midnight
### Bugfix
- Fix aura durations on Player Auras not showing if moving auras upwards + dark mode.

# BetterBlizzFrames 1.9.3f
## All
### Bugfix
- Fix an issue causing custom fonts to not load on first time login on some elements but fixed by a /reload.
## Midnight
### Bugfix
- Fix issues with interrupt color. /pray its better now.
- Fix castbar color issue getting stuck red on finished casts.
- Fix a secret error.

# BetterBlizzFrames 1.9.3e
## Midnight
### New
- Add Dissonance profile (www.twitch.tv/dissonancewow). Ty for sharing.
### Tweak
- CDM: Center Icons now also centers vertical ones. For Vertical ones the Icon Direction setting in Edit Mode will decide which side any icons going over the row limit gets centered on. Up for on the right side and down for the left side. This may change your setup a bit.
- Fix frame level for manabar for non-grouped raidframes with the Better Target Highlight setting.
- Move Player Auras (topright) duration text on buffs down a little (after blizzard moved them up) when Darkmode: Auras is enabled to give the border some space and not overlap the duration.
- Update Venruki and Wolf profile. Ty for sharing.
### Bugfix
- Fix issues with the kick tracking/coloring. Should be better now hopefully.


# BetterBlizzFrames 1.9.3d
## Midnight
### Bugfix
- Fix "Better Target Highlight" showing on nameplates. Oops.
- Fix CDM: Center Icons affecting the gap setting unintentionally. Due to this you may have to adjust ur gap setting in edit mode for it.
- Fix CDM: Center Icons setting not centering the buff icons properly.
- Fix big debuffs aura logic not filtering out trash auras

# BetterBlizzFrames 1.9.3c
## Midnight
### Bugfix
- Fix cooldown stuff that needed updating for new api changes that slipped through the cracks of my sleep deprived ass.
- Fix the new party highlight seting to work properly on raidframes too.
### Tweak
- Fix offsets for darkmode border on Player Auras (topright next to minimap)

# BetterBlizzFrames 1.9.3b
## Midnight
### Tweak
- Fix cooldown stuff for upcoming Midnight changes.
### Bugfix
- Fix the "Hide Shadow" setting for All Frames not working on rares.

# BetterBlizzFrames 1.9.3
## Midnight
### New
- Add Jazggz profile (www.twitch.tv/jazggz). Thank you for sharing <3
- New "Improved Target Highlight" setting for PartyFrames (General).
- New "Hide Dispel Icon" sub-setting for "Hide Dispel Overlay" for PartyFrames (General).
- New "Change ActionBar CD Size" setting (Misc).
- New "Hide All Manabar Text" setting (Misc).
### Tweak
- Interrupt Icon no longer shows up on un-interruptible casts like how it used to before Midnight.
- Add few more Edit Mode stuff to the Edit Mode transparancy slider.
- Change border style a bit on PartyFrames due to a secret issue in Blizzards code.
### Bugfix
- Fix secret error issue due to aura borders on partyframe doing some lua errors.
- Temporary fix with debug print on secret error on party arena names settings. Pls report if you see it.

# BetterBlizzFrames 1.9.2c
## Midnight
### Tweak
- Update Gladiator/Strategist/Legend achievements for Glad Tracker.
- Potential fix for a secret error.
- Update Mes Profile (www.twitch.tv/notmes). Thank you for sharing.

# BetterBlizzFrames 1.9.2b
## Midnight
### New
- Buffs & Debuffs: New "Only mine" setting for Show cooldown text on auras. Will only show cd text on your own auras to reduce some clutter. This is now enabled by default.
### Tweak
- DarkMode: Auras now also skins PartyFrame Buffs (Raid-Style). Does not do raid atm.
- Fix FocusFrame Castbar position (with aura settings enabled and normal castbar behaviour) being 5 pixels too low compared to TargetFrame castbar. They're now identical as they should be.
- Move the Big Debuffs setting from Misc to Extra Features topright in /bbf.
- Fix position of "Unconscious" text on healthbar for Classic Frames and No Portait settings.
- Fix a potential error Mini-PlayerFrame ran in combat during login.
### Localization
- Add Simplified Chinese localization by LDZhou @ GitHub. Thank you!

# BetterBlizzFrames 1.9.2
## Midnight
### New
- Added Xaryu profile. Thank you for sharing.
- Aura stuff for cc/buffs etc updated. Again huge thanks to Verz for the help here. Still recommend getting his MiniCC addon anyway as it is much better for this with way more options so check that out if you havent (The BBF setting checks for MiniCC and disables itself if MiniCC is on to avoid double work).
### Tweak
- BetterBlizzFrames now syncs npc colors with BetterBlizzPlates again. So if you color npcs via BBP they will get the same color on unit frames in BBF.
- Fix castbar color for Classic Frames on un-interruptible castbars back to gray after recent changes.
### Bugfix
- Yet another attempt at hiding PetFrame text.

# BetterBlizzFrames 1.9.1c
## Midnight
### Tweak
- "Normal Evoker Castbar" setting is now fixed again after changes from Blizzard allows it again.
### Bugfix
- Fix castbar color issue for Classic Frames setting when no color settings were enabled due to a mistake in last patch.
## TBC
### Tweak
- Add few more auras to Loss of Control list.

# BetterBlizzFrames 1.9.1b
## Midnight
### Bugfix
- Fix some castbar coloring issues with Classic Frames enabled. Interrupt color being one of them.
- Fix castbar colors not updating immediately as interrupt becomes available again.
- Fix Dispel Overlay settings to properly work on lazy loaded raidframes.
- Fix PetFrame StatusBar Text showing despite setting to hide it being enabled if Format Numbers was enabled.

# BetterBlizzFrames 1.9.1
## All versions
### New
- New setting "Remove Debuff Color Border". This hides the different colors on debuffs for Target/Focus Frame. This is both a setting in the Buffs & Debuffs section and a sub-setting for DarkMode: Auras (right-click the auras checkbox).
- New "Hide ActionBar Equipped Overlay" setting in Misc. Hides the green overlay on equipped items from default action bars.
## Midnight
### New
- The "Custom Color Health/Mana" setting now has an extra setting to also color names on UnitFrames/RaidFrames. Before it used to do this by default if Class Color Names was enabled but now names will be kept class color unless this is checked and do the custom color instead.
### Bugfix
- Fix Arena Names. ToT frames are no longer possible to rename due to restrictions.
- Fix "Hide ActionBar1" setting also hiding the Vehicle Exit Button unintentionally.
## Classics
### Tweak
- Fix Player Castbar border flash size not being properly sized.

# BetterBlizzFrames 1.9.0h
## Midnight
### New
- Add Saul profile (www.twitch.tv/saul). Thank you for sharing.
### Tweak
- Remove Trimaz profile upon request after a change of hearts.

# BetterBlizzFrames 1.9.0g
## Midnight
### Bugfix
- Fix Classic setting for Player Castbar not showing Border.

# BetterBlizzFrames 1.9.0f
## Midnight
### Tweak
- Update profiles: Aeghis, Aswog, Pinkteddyp, Pmake, Snupy, Venruki & Wolf. Thank you all for sharing.
### Bugfix
- Fix Hide PetFrame setting causing a lua error in combat sometimes on PetFrame updates. Fix by ptarjan @GitHub. If PetFrame pops back up now please report it.
- Add temporary workaround for a resto druid specific combat error when shifting form. Avoids error but combo points might be slightly out of position on this update until fix.

# BetterBlizzFrames 1.9.0e
## Prepatch/Midnight
### Tweak
- Update Venruki profile (www.twitch.tv/venruki). Ty for sharing.
### Bugfix
- Another round of minor misc bugfixes.

# BetterBlizzFrames 1.9.0d
## Prepatch/Midnight
### Bugfix
- Minor bugfixes (and fix typo in mmarkers profile string import)

# BetterBlizzFrames 1.9.0c
## Prepatch/Midnight
### Tweak
- No Portrait setting no longer force hides Group Indicator (This still has a separate setting to hide it). Instead it moves it on top of the name.
- Update Mmarkers profile (www.twitch.tv/mmarkers). Thank you for sharing.

# BetterBlizzFrames 1.9.0b
## Prepatch/Midnight
### New
- Add Misc setting to disable castbar tweaks (for use with other castbar addons)
- Add Pinkteddyp profile (www.twitch.tv/pinkteddyp). Thank you for sharing.
### Bugfix
- Fix hiding format numbers on dead targets
- Fix some secret and nil errors.
- Potential fix for PetFrame popping back up when meant to be hidden.

# BetterBlizzFrames 1.9.0
## Prepatch/Midnight
### New
- Add Aswog profile (www.twitch.tv/aswog). Thank you for sharing!
### Tweak
- Party Range Frame Alpha adjustment setting is now enabled by default in the addon. You'll have to turn it off if you dont want it.
### Bugfix
- Fix cast timers
- fix hide realm name
- Fix vehicle leave button being hidden when actionbar 1 was hidden
- Fix custom code section not being clickable in its entire window without text being there
- Fix misc things

# BetterBlizzFrames 1.8.9h
## All
### Bugfix
- Fix missing locale causing import/export to break

# BetterBlizzFrames 1.8.9g
## Midnight/Prepatch
### New
- New setting: Hide aura tooltips for Target/Focus/Player
- New setting: Clickthrough Player Auras (you wont be able to click off auras anymore)
### Bugfix
- Misc small bugfixes, secret this, bad argument that.

# BetterBlizzFrames 1.8.9f
## Midnight/Prepatch
### Bugfix
- Fix a lua error related to new castbar color stuff.

# BetterBlizzFrames 1.8.9e
## Midnight/Prepatch
### New
- New Bualock profile (www.twitch.tv/bualock). Thanks for sharing!
### Bugfix
- Fix castbar color issues due to Midnight restrictions. Uninteruptible should work fine now. Please report any issues.
- Fix a nil error with party range alpha setting

# BetterBlizzFrames 1.8.9d
## Midnight/Prepatch
### Bugfix
- Fix lua errors from now new restrictions from Blizzard related to castbar types (uninterruptible status).
    This means currently not possible to color/texture an uninterruptible cast without some sort of wonky workaround maybe.
    Disabled for now and will just color depending on cast/channel, this may be confusing on uninterruptible casts.
    Consider disabling castbar color/texture and for now until maybe a solution arrives.

# BetterBlizzFrames 1.8.9c
## Midnight/Prepatch
### Bugfix
- Fix forcing manabars borders to show with Pixel No Portrait setting even though "Hide Target/Focus Manabar" was enabled.

# BetterBlizzFrames 1.8.9b
## Midnight/Prepatch
### New
- Add sub-setting to the party range alpha setting that keeps the background always solid non-transparent. This is enabled by default now (as it was before).
- Add variable to skip bug warning on login (will remove this ofc when I feel like it), type: /run BetterBlizzFramesDB.skipBugWarning = true
### Bugfix
- Fix nil frame error
- Fix some locale issues for gui tooltips

# BetterBlizzFrames 1.8.9
## Midnight/Prepatch
### New
- Show CD Timer on Auras (Buffs & Debuffs) and size setting for it.
- Split "Hide Target/Focus Auras" into "Hide Target/Focus Buffs/Debuffs".
- Add Wolf profile (www.twitch.tv/wolfzx)
- Add Trimaz profile (www.twitch.tv/trimaz_wow)
### Tweak
- Force show No Portrait pixel border on manabar on targets without mana as well for consistency.
- Add new damage meter header to dark mode.
### Bugfix
- Fix aura stack scale setting not being properly implemented, size slider works now.
- Fix No Portrait's border glow texture not being the smaller one when manabar was hidden.
- Fix own Pet detection in Class Icon/Party Pointer now that Blizzard allowed it again.
- Fix lua error on login as petclass with texture changes enabled.
- Fixes to No Portrait setting Healthbar getting weird on party frames (hopefully)
- Many minor misc things I've probably forgot to mention. Please continue to report bugs and thank you so much!
## All classics
### Tweak
- TBC: Add missing roots to Loss of Control setting.
- Fix Class Icons setting to work on default party frames.
## Note
- Spec name stuff might be dead, probably, we'll see.
- The game is still undergoing tons of changes and in an extremly buggy state despite being in Prepatch and releasing in a few weeks. Many things are getting restricted and unrestricted and its a pain to develop for as we have no idea what is happening most of the time. 

# BetterBlizzFrames 1.8.8e
## Midnight/Prepatch
### Bugfix
- Fix party name width error

# BetterBlizzFrames 1.8.8d
## Midnight/Prepatch
### Tweak
- Improve Target/Focus CC icon now that Blizzard unrestricted things again. Could do with more testing and tweaks.
### Bugfix
- Fix "CDM: Center Icons" (Misc) setting having some gap issues. Ty to Kaje@CurseForge for sending fix.
- Fix PartyFrame Range Alpha setting unintentionally affecting nameplates.
- Fix two midnight secret errors.

# BetterBlizzFrames 1.8.8c
## Midnight/Prepatch
### Tweak
- Update mes profile

# BetterBlizzFrames 1.8.8b
## Midnight/Prepatch
### New
- Add CompactPartyFrame out-of-range alpha setting. (General)
### Tweak
- Remove some dead code which could potentially cause game crash for some people since we are playing the Alpha (Prepatch).
## All versions
### Tweak
- Add /rl command to reload ui.
- Don't attempt to make SettingsPanel moveable if MoveAny is loaded.

# BetterBlizzFrames 1.8.8
## Midnight/Prepatch
### New
- Add Mysticall profile! (www.twitch.tv/mysticallx). Thank you for sharing! <3
### Bugfix
- Fix "No Portrait" Target of Target background being sized wrong with hide mana setting.
- Fix custom background color on raidframes not activating.
- Add forbidden check for hide absorb setting fixing lua errors
## The Burning Crusade
### Tweak
- Fix missing fix: Fix default TargetFrameToT and FocusFrameToT position on TBC. You will have to tweak your ToT positions. 0,0 is default. It was changed +18 x-axis and -5 y-axis.

# BetterBlizzFrames 1.8.7j
## Midnight/Prepatch
### Tweak
- Update Aeghis profile

# BetterBlizzFrames 1.8.7i
## Midnight
### Bugfix
- Ignore "Show last name only" setting as this now contains secret and causes errors. Dont think theres a workaround but not looking into it right now. Assuming its gone.

# BetterBlizzFrames 1.8.7h
## The Burning Crusade
### New
- Add Edit Mode Transparency slider in the Edit Mode settings (top right).
### Tweak
- Fix default TargetFrameToT and FocusFrameToT position on TBC. You will have to tweak your ToT positions. 0,0 is default. It was changed +18 x-axis and -5 y-axis.

# BetterBlizzFrames 1.8.7g
## Midnight
### Tweak
- Added back Player Auras gap settings in the buffs & debuffs section.
## The Burning Crusade
### Bugfix
- Fix names on default party frames.
- Fix default background color for TargetFrame for Blizzard.
- Fix talent tree icons being scrambled due to class portrait setting.
- Fix tooltip for Hide Player Power in gui.
## Era
### Tweak
- Add font settings support for Verz's MiniHealthNumbers addon.


# BetterBlizzFrames 1.8.7f
## The Burning Crusade
### Tweak
- Update aura stuff with late changes made to mop version. Hopefully things like the glows etc are positioned correctly now with all sorts of settings. If you notice anything weird please let me know.
### Bugfix
- Fix some bugs caused by leftover retail code in tbc version.

# BetterBlizzFrames 1.8.7e
## The Burning Crusade
### Tweak
- Remove Player Castbar handling by BBF in TBC since this is now handled by Edit Mode instead. Your player castbar mightve moved due to this so make sure to re-adjust it in edit mode.
#### Bugfix
- Fix a nil error due to darkmode castbar logic looking for old castbar name
- Fix some old aura settings needing update for TBC. Causing Masque support to break and a few other things.

# BetterBlizzFrames 1.8.7d
## The Burning Crusade
### Bugfix
- Fix issue with OCD Tweaks setting causing healthbars and stuff to be in wrong positions.

# BetterBlizzFrames 1.8.7c
## The Burning Crusade
### Tweak
- Fix healthbar height for large healthbar setting.
## All versions
### Tweak
- Classics: Fix ToT Portrait for Class Portrait setting. Also fix it messing up Character Panel icon.
- Class Color Names setting now also supports the custom colors and also forces reaction colors on npcs instead of gray color if tapped unit.
- Fix font settings for default party frame names and increase width for larger font sizes.
### Bugfix
- Classics: Fix missing gui element causing "Class Color Names" to not show/hide the Level option on click.
- Classics: Fix DarkMode for Auras.
- Fix Format Numbers not working properly on first login on game launch.

# BetterBlizzFrames 1.8.7b
## Classic Era
### Tweak
- Add font settings support for TargetHealthPlus addon.
## All versions
### Tweak
- Swapped out Blizzards fade functions with own copy to avoid potential taint/combat issues.
- Removed Double Press setting.

# BetterBlizzFrames 1.8.7
## All versions
### New
- Misc: Keybind Double Press. Activate keybind presses both on key down and key up. (Default ActionBars only)
## Bugfix
- Classics: Fix some issues with Hide Level settings and Bigger Healthbars
## Retail & Midnight
### Tweak
- No Portrait: Tweak Group Indicator to not show background.
## The Burning Crusade
### Bugfix
- Fix a lua error due to old API call on TBC client regards to hiding level.
## Mists of Pandaria
### Bugfix
- Fix a lua error due to wrong player castbar name on MoP.
## Classic Era
### Tweak
- Rare elites now get the rare silver dragon frametexture instead of the normal gold elite dragon, as in newer expansions.

# BetterBlizzFrames 1.8.6e
## The Burning Crusade
### Tweak
- Remove Thorns from PvP Buffs whitelist import.

# BetterBlizzFrames 1.8.6d
## The Burning Crusade
### Tweak
- Fix Queue Timer window size.

# BetterBlizzFrames 1.8.6c
## The Burning Crusade
### Tweak
- Loss of Control feature now adjusted for TBC. Might still need more tweaks please let me know.
- Some more spell ids adjusted around in the addon.
## Mists of Pandaria
### Bugfix
- Fix darkmode for default party frames causing lua error due to PartyFrame being different in MoP and TBC.
## All versions
### Tweak
- Add back code to force certain nameplate font sizes for "Change all fonts" setting to hopefully avoid some users having massive nameplate names.
- Retail & Midnight: "Hide PlayerFrame 2nd Resource" (Misc) now works with Classic Frames setting enabled as well.

# BetterBlizzFrames 1.8.6b
## The Burning Crusade
### Tweak
- Hide default PlayerFrame Background when BBF Background Texture is enabled and tweak its position slighly.

# BetterBlizzFrames 1.8.6
## The Burning Crusade
- Early and scuffed TBC support. Aka made the addon launch and fixed the obvious things that presented itself while standing still after login. Anything else is experimental so use at own risk.
## All versions
### Tweak
- Update the "One font for all text ingame" setting to use proper API to get all fonts instead of a hardcoded list of fonts. Still certain fonts that are not possible to change via this method (like floating dmg numbers) but should cover more.
- Fix some localization issues.
## Retail & Midnight
### Tweak
- Tweak target of target debuffs positions for No Portrait settings.
- Midnight: Tweak darkmode aura border position and fix pixel border being set on debuffs without that setting being enabled.
## Classics
### Bugfix
- Fix missing "Focus ToT" text in gui on MoP

# BetterBlizzFrames 1.8.5b
## Retail & Midnight
### Tweak
- Fix PetFrame's clickable area. (By default from Blizzard only clickable on Portrait instead of entire frame like everything else in the game)
## Classics
### Bugfix
- Fix issue with one localization key causing string.format to error and causing it not to load the gui.

# BetterBlizzFrames 1.8.5
## All versions
### New
- Localization support! Thank you so much to 007bb who has added localization support with English and Korean included. And some cleanup in some of the code.
## Retail & Midnight
### Tweak
- Fix No Portrait settings click area and edit mode selection highlight.
- Adjust threat glow on Classic Frames setting to fit the frame better, especially on Minus mobs.
- Tweak castbar positioning to not be affected by hidden auras when "Show Buffs/Debuffs" is disabled.
### Bugfix
- Fix health background for No Portrait setting being positioned wrong when targeting Minus mobs.
- Retail: Fix Target/Focus castbar flashing wrong texture and color at the end of a cast when interrupt color was enabled.
- Fix PlayerFrame's "Hide Resource/Power" setting sometimes causing lua errors for Brewmaster monk due to some old code that needed change due to Blizzard changes.
## Classic Era
### Bugfix
- Fix some castbar logic trying to adjust for FocusFrame (which doesnt exist on Era) causing a lua error.

# BetterBlizzFrames 1.8.4d
## Retail & Midnight
### Tweak
- Fixup OCD Tweaks a little due to new secret values.
- Fix default background color for no portrait not being active accidentally turning it off due to the custom background color setting.
- Tweak background color mask to it doesnt bleed on edges.
### Bugfix
- Classic Frames: Fix error on aug evoker due to a missing value.

# BetterBlizzFrames 1.8.4c
## Retail & Midnight
### Tweaks
- Custom Health/Mana Colors now works for transparancy as well like intended.
- Some settings extended to BossFrames, with more to come later. In this go: Darkmode, Hide reputation color (will trigger if either Target/Focus is selected), "Hide Threat" and "Hide Combat Glow".
- Opening settings in combat no longer possible, even when already loaded (due to restrictions/bug on Beta). Now avoids error by waiting and settings will instead wait for combat drop to open.
- Add a variable that lets you skip "No Portrait" setting on Target and/or Player. To enable do "/run BetterBlizzFramesDB.noPortraitSkipPlayer" or SkipTarget
### Bugfix
- Midnight: Fix lua error caused by "Hide Minimap Buttons" (when mousing over to show).
- Fix Classic Frames setting in combination with hide level still showing level and wrong glow texture on some types of npcs.

# BetterBlizzFrames 1.8.4b
## Mists of Pandaria
### Bugfix
- Fix missing parentheses on function call causing addon to not load properly.

# BetterBlizzFrames 1.8.4
## GitHub
- With this version and forward my addons will also have GitHub releases. Huge thanks to zerbiniandrea for the pull request with everything set up for me to get quicky started with this.
## Retail & Midnight
### New
- New "Class Color Friendlist" setting (Misc)
- New "Pixel Border" setting for CompactPartyFrames. Makes things a bit cleaner than Blizzard default. (This setting also auto toggles on Hide RaidFrame Background and Background Texture Change)
- "New Role Icons" setting for raidstyle partyframes that replaces the role icons with the more modern ones from the game. (General, PartyFrames)
- New setting to hide the background texture on RaidFrames (Misc)
- New "Hide All Absorb Glow" setting that hides the Absorb glow usually resting at full health on all frames (Misc)
- The raidframe and unitframe background color setting now lets you change texture as well. (Font & Textures / Custom Colors in General)
### Bugfix
- Hide BossFrames setting potentially fixed with new workaround.
- Fix Classic Frames setting not applying correct texture set to target/focus. Midnight secrets related issue.
- Fix No Portrait settings causing a lua error on combat drop due to a mistake. (Also tweak them to hopefully be more reliable, Thank you to Verz for helping with this)
- Fix "UnitFrame Background Color" setting not being able to change color of healthbars (not party ones).
### Tweak
- CompactParty-PetFrames now also get background color.
- Fix Resto Druid specific setting causing manabar to be shown while in Cat/Bear when selected to hide mana.
## All versions
### New
- New "Zoom ActionBar Icons" setting that crops the icon textures a bit on default action bars.
- Add a new setting to disable all castbar movement from BBF. Not recommended but useful for those who might have conflicting addons without options to turn it off there. This WILL make the castbar act weird if you have aura settings enabled (and no other addon to deal with it). Again; Not recommended.
### Tweak
- "Change UnitFrame Font" now also changes the font of the Player/Target/Focus castbar.


# BetterBlizzFrames 1.8.3 & 1.8.3b
## Note
- Very busy, lots of work. If you want these Custom Color settings for Era/MoP please be vocal and let me know and I'll try get them done soon but for now only Retail & Midnight.
## Retail & Midnight
### New
- Custom Colors setting under "All Frames". Lets you recolor health, mana and background color for everything.
- Hide RaidFrame background setting.
- Midnight: Right-click options for "Hide Dispel Overlay" setting to keep border and/or gradient.
### Tweak
- Adjust Simple Castbar setting for Player Castbar to move icon up slightly to properly align left side with the slimmer castbar.
- Misc setting "UnitFrame Background Color" has been moved to inside of "Custom Color Health/Mana" on the general page and also been split up into health & mana.
- Elite Icon now present on No Portrait settings. (Hide option still available if you want it gone)
- Delete unused Library included.
- Fix opening settings causing errors on Midnight Beta due to new changes from Blizzard.
### Bugfix
- 11.2.7: Fix for Blizzard renaming the main action bar causing havoc.
- Wrath/TitanForge: Fix toc file not loading all files.
- Classic Frames: Fixed errors (by removal) caused by ToT Debuff refresh updates since Blizzard removed it.
- Fix No Portrait settings causing text on alt manabar to not be visible.
- Fix Player Castbar Icon X/Y Sliders not being setup correctly and adjusting wrong and irrelevant values. Should now be working properly.
- Fix a protected call issue caused by a hook into Player Castbars' SetScale function when "Cast Bar Underneath" was selected in Edit Mode on PlayerFrame. This would cause a lua error in Edit Mode when opening CDM settings and possibly other things. Recommend turning that off if you have it on regardless since you can adjust it with BBF anyway.
- Midnight: Fix up cast colors for Midnight
- Midnight: Fix up interrupt color/icon stuff for Midnight
- Fix elite dragon texture on No Portrait settings.


# BetterBlizzFrames 1.8.2b
## All versions
### Tweak
- Class color stuff now supports party npcs in follower dungeons.
- Improve "UnitFrame Backgound Texture Color" setting to properly fit with all settings.
- Fix channel cast coloring for Classic Castbars / Cast color settings. typo, channel ~= channeled
### Bugfix
- Midnight & Retail: Fix "Hide PlayerFrame Mana" (which also hides PetFrame Mana) not changing the frame textur on PetFrame with the Pixel Border setting off.
## Retail
### Bugfix
- Fix the slider tip text being anchored wrong causing it to be stuck on screen after opening settings.
## Midnight
### New
- New "Hide Range Icon" setting for Party/RaidFrames hiding the new Midnight range eye icon.
### Bugfix
- Fix Interrupt Icon being enabled if target/focus setting for it was enabled was even though the main setting was off.

# BetterBlizzFrames 1.8.2
## Midnight & Retail
### New
- Midnight: New "Hide Dispel Overlay" setting for Party/RaidFrames
- New Venruki Profile (www.twitch.tv/venruki)
- New Player Castbar Icon X/Y Offset sliders in Castbar section
- New Player/Target/Focus Castbar and Castbar Icon Hide options.
- New Class Color Names setting for Party/RaidFrames.
- New "Hide ActionBar Active Overlay" (Misc) that hides the green overlay on placement spells, for example Ice Wall when that is being placed.
### Tweak
- Update Mes Profile
- Midnight: Removed Cooldown Manager section (since most of this is in the default Cooldown Manger now)
- Midnight: "Center Icons" for Cooldown Manager has been moved to Misc and the rest has been removed since not needed due to upgrades from Blizzard.
- Midnight: Disable blue legacy blue combo points temporarily while waiting for Blizzard to re-open it to avoid errors.
- Some No Portrait Pixel Mode tweaks. Still not perfect. Timesink of the century, can't prio it atm.
### Bugfix
- Fix issue with No Portrait setting healthbar getting weird on Evoker (Aug?) class.
- Fix ToT Name position on Classic Frames setting.
- Fix new Demon Hunter specs Soul Fragment bar for Classic Frames setting.
- Fix some issues with UnitFrame Background Color combined with No Portrait settings.
## All versions
### Tweak
- Improve Clickthrough setting for Player/Target/Focus making it force frames clickthrough as combat starts so you don't end up with clickable frames if you were holding down shift as combat started.

# BetterBlizzFrames 1.8.1c
## Midnight
### Bugfix
- Minor bugfix due to comparing a now secret value in the new Beta.

# BetterBlizzFrames 1.8.1b
## Midnight & Retail
- Fix default party frames causing lua error in combat. This is a temporary workaround.
Unfortunately this means party frames can't be updated during combat causing them to look off if they need to be updated in combat.
I'm not 100% sure how I will deal with this atm. Annoying Blizzard shit...
- Reverted the "click area fix for unitframes" since it was causing a few issues, like no Clique support and no tooltip.
I'll fix this up at a later time again, Beta is down as of writing this and I want to get this minor patch with a fix out to avoid errors.

# BetterBlizzFrames 1.8.1
## All versions
### New
- Hide PetFrame setting.
## Midnight & Retail
### New
- New "Keep Fancy Mana" setting for the "Change UnitFrame Manabar Texture" setting. Keeps the default texture and color for the bars that have fancy textures. Things like Insanity, Lunar Power, Fury etc.
- Added new "Blizzard Retail Bar Crop" textures. Cropping off a bit of the dark edges. This will be enabled by default when enabling the No Portrait Pixel Border setting from now on (if texture change was not already enabled). Texture swap needs to be enabled for the Pixel Border settings due to the original texture not actually filling the entire texture space.
### Tweak
- Improve coloring on the 2nd resource bar.
- Force hide the Leatrix Plus class color reputation thing on PlayerFrame if "No Portrait" is enabled.
- "Hide Player Mana" now also hides Pet Mana.
### Bugfixes
- Fix Demon Hunter's new spec not being accounted for in some settings. "Hide PlayerFrame 2nd Resource" for example.
- Fix click area for all the UnitFrames when No Portrait is enabled.
- Fix some Midnight errors here and there on Retail code that is now restricted and needs workarounds.
## Some notes
- Many settings planned, lots of my plate.
- Currently the "No Portrait Pixel Border" setting is difficult to get pixel perfect on every possible resolution and ui scale. Tweaking your settings might solve it. I will experiment more with it but it will take some time to get perfect. Any feedback in regards to it is greatly appreciated and please note your resolution, ui scale, and the scale of your frames in edit mode.
- Currently on Beta some things are intentionally disabled while working on a fix or will be scrapped if completely restricted. 


# BetterBlizzFrames 1.8.0
## Midnight & Retail
### New
- New Pixel Border setting for No Portrait.
- New Pixel Border Auras setting
- New settings to hide manabar for target/focus (Misc)
- New settings to hide player manabar (Misc)
- New setting to hide alt resource (alt mana, stagger, evoker thing) (Misc)
- Midnight: Hide Target/Focus Auras re-added.
### Bugfixes
- A lot of tweaks and fixes for the No Portrait setting. Probably new issues added too. Please report issues and if things look off and should be adjusted!
- 1.8.0b: Minor tweaks with some missed stuff.
- 1.8.0c: Fix backwards setting enforcing meaning you got stuck in No Portrait Pixel Border mode. Oops. Chat Im cooked after entire day of working on addon. Need bed.


# BetterBlizzFrames 1.7.9b
## Midnight & Retail
### Tweak
- Many tweaks to No Portrait setting to make it better.
- Dark Mode now also darkens the buff bar borders from Cooldown Manager.

# BetterBlizzFrames 1.7.9
## Midnight & Retail
### New
- New "No Portrait" setting. Not well tested, please report any issues :x
- Midnight: BigDebuffs for enemy units while in arena works again.
### Tweak
- Hide Shadow setting that hides the background behind names on UnitFrame now also toggles on "Hide Reputation Color" for both Target & Focus since this is the look most people are going for enabling this. Avoiding some confusion (potentially adding some too but als).
### Bugfixes
- Misc midnight related bugfixes/temporarily disabling stuff to avoid errors.

# BetterBlizzFrames 1.7.8d
## Midnight
- Few more fixes for Midnight

# BetterBlizzFrames 1.7.8c
## Midnight
- Many fixes for Midnight. Damn you Blizzurd.
- Aura settings for Target/Focus should now work again too (minus the filtering etc ofc, just size and position)

# BetterBlizzFrames 1.7.8b
## Midnight & Retail
### Bugfix
- Fix dark mode castbar settings not working due to a capitalization mistake.

# BetterBlizzFrames 1.7.8
## MIDNIGHT
- Midnight support is live. Keep in mind this is an early version. Lots of work is still required. Please report bugs. Settings might be unresponsive either because they need new methods to work or because they are getting removed.
- 1.7.8b: Enable new BigDebuffs setting by default. Rip to a real one you will be missed. 
## All versions
### Bugfix
- Fix font changes causing the range dot hotkey text on action buttons with no keybind to appear as a square (due to new font missing that sign). Keep default font for dot.

# BetterBlizzFrames 1.7.7c
## Retail
### Note
- Midnight support is moving along well. Aura filtering is gone as expected. Will launch an early version that works on Alpha probably in a weeks time. Any help testing that and reporting issues will help a ton.
### Bugfix
- Fix Castbar Texture Change for modern castbars hiding the entire new texture due to the mask texture accidentally pathing towards my other addon sArena Reloaded after forgetting to change path in the copypaste towards BetterBlizzFrames.

# BetterBlizzFrames 1.7.7b
## All versions
### Tweak
- Fix DarkMode: Castbars not applying to Party & Pet Castbars.
## Retail
### Bugfix
- Fix castbar texture change from Font & Texture section not working on Party & Pet castbars for modern castbars.

# BetterBlizzFrames 1.7.7
## All versions
- ActionBar charges can now also be changed font for in Font & Textures section
- Classic versions have had some more settings added to the Font & Textures that were missing. Color etc.
## Retail
### New
- Added Pmake profile (www.twitch.tv/pmakewow)
- Added my own personal profile (i havent played since march or so)
- Castbar Texture change now also available for modern (non-classic) castbars in the Font & Texture section.


# BetterBlizzFrames 1.7.6d
## Retail
### New
- Simple Castbar setting for Target, Focus & Party castbars. Removes text background and moves the text up into the castbar.
### Bugfix
- Fix Legacy Combo Points for Other Classes not working for DeathKnight due to it checking Runic Power and not Runes because Blizzards API here is unique for DK only.

# BetterBlizzFrames 1.7.6c
## All versions
### Bugfix
- Fix Dark Mode changing action bar colors regardless if actionbar setting was enabled or not. This change only matters for when other addons were trying to do things with actionbar colors and clashing with the BBF setting that shouldnt have been active.

# BetterBlizzFrames 1.7.6b
## All versions
### New
- Class Color Health: New "Keep friendly units green" setting. Shift+RightClick "Class Color Health" setting to enable.

# BetterBlizzFrames 1.7.6
## All versions
### New
- Buffs & Debuffs: Add new Ctrl+Alt+Rightclick option for important color that colors ALL whitelist auras at once. This is irreversible so only do this if you are planning and wanting to easily change the color on every single aura at once.
## Retail
### Tweak
- Desaturate Classic Frames textures when using Class Color FrameTexture.
- Class Color FrameTexture: Also color PetFrame after Player class.
- Change method of hiding Action Bar Quality Icon to avoid resets where it pops back up.
## Mists of Pandaria
- Add Hunter Silence Shot for Interrupt Icon and Castbar Interrupt Color. Thanks to Snackqt @ CurseForge.


# BetterBlizzFrames 1.7.5e
## Retail
### Tweak
- Potential fix for Hiding Boss Frames. (This still got kinda messed up in 11.1.7 cuz Blizzard changes and im not sure if this will work, report pls)
- Minor Dark Mode Color tweaks, most for while Classic Frames is enabled.
- Add missing spanish spec names to spec detection. Thanks to Dardo7 @ Discord
- Minor tweaks to OCD setting and its gray lines behind PlayerFrame. They were sticking out slightly. (meant to hide gaps between frametexture and healthbar etc)
- Changed method of hiding action bar hotkeys and macro names. Hopefully text wont pop back up now, if it does please report it.
- Player Castbar setting "Simple Castbar" now puts an outline on castbar text to make it easier to read.
## Classics
### Bugfix
- Fix issue with castbar texture layering after introducing texture settings.


# BetterBlizzFrames 1.7.5d
## Retail
### Bugfix
- Christmas lights on classic frames healthbar has been cancelled. Second attempt. (I forgot how much Blizzard hates touching this and it needs to only be done once to avoid it going crazy.)

# BetterBlizzFrames 1.7.5c
## Retail
### Bugfix
- Fix Classic Frames setting having issues with texture and color after recent change

# BetterBlizzFrames 1.7.5b
## Retail
### Tweak
- Revert decision for Format Numbers to show extra decimal. It is now instead an optional setting that is off by default. Right click Format Numbers to enable extra decimal.

# BetterBlizzFrames 1.7.5
## All versions
### New
- Add new Spec Icon portrait settings under All Frames. On Retail it is its own setting. On Classics this is a right-click option on Class Portraits to use spec icons instead. On Classic and MoP this requires Details and will not always have spec info available.
- Change castbar texture (Font & Texture) (on Retail it's only while Classic Frames is enabled for now. If you want this for modern castbars too let your voice be heard)
- Change name background texture (Font & Texture) (on Retail only while Classic Frames is enabled) This was possible before but only if also changing healthbar texture.
### Tweak
- Added some custom code for Buff & Debuff filtering that allows you to for example anchor a WeakAura to a specific aura on TargetFrame/FocusFrame. I don't intend to do much with this but now it is for Classics too. If this sounds interesting to you and you want to know how it works just ask me about it on the Discord.
- Classics: Fixed party castbar finished cast flash not being properly sized
### Bugfix
- Fix LossOfControl frame moving when scaling it anything other than 1. If this fix issues for you please let me know.
## Retail
### New
- Added Mes Profile (www.twitch.tv/notmes). Thank you <3
- Classic Castbars: Modern Spark setting.
### Tweak
- Tweak darkmode colors a little bit for when Classic Frames is enabled, especially for windwalker chi.
- Tweak darkmode player auras buff border size a little for smaller icon sizes, thicker border on smaller sizes for a more visually appealing border.
- If hide actionbar hotkey and actionbar hotkey color is both set the color portion will cancel.
- Tweak GladTracker a bit.
- Format Numbers now show three decimals for billions and two decimals for millions.
### Bugfix
- Fix Classic Frames healthbar texture on Player Pet being halved in some specific cases.
- Fix Classic Frames setting reskinning Pet healthbar unintentionally (should only be on if user picks healthbar texture change in Font & Texture section)




# BetterBlizzFrames 1.7.4f
## All classics
### Bugfix
- Fix Elite Frame texture setting not working unless Bigger Healthbars was enabled.


# BetterBlizzFrames 1.7.4e
## Retail
### Tweak
- Kalvish profile update
- Made some tweaks for ppl who have "Attach castbar to PlayerFrame" setting enabled. You may have to re-adjust your settings due to this.
### Bugfix
- Fix interrupt cast color coloring un-interruptible casts unintentionally.
- Fix the new glad tracker not being enabled on login.


# BetterBlizzFrames 1.7.4d
## Retail
### New
- Gladiator/Legend/Strategist win progress tracker on Honor panel. Enabled by default. Only shows if you have 1 win or more.
### Tweak
- Aeghis profile update
### Bugfix
- Fix some Elite Frame Texture modes not hiding PlayerLevel with Classic Frames enabled where it makes sense.
## Mists of Pandaria
### Tweak
- Raise DK's RuneFrame FrameStrata so runes don't appear behind FrameTexture.

# BetterBlizzFrames 1.7.4c
## All versions
### Bugfix
- Fix healthbar texture change not applying to PlayerFrame name background on login/reload for Classic Frames.

# BetterBlizzFrames 1.7.4b
## Classics
### New
- Added "Elite Texture" setting for PlayerFrame. Right click setting to change between 3 options.
### Bugfix
- Fix Hide Player Resource setting causing lua errors on Paladin.

# BetterBlizzFrames 1.7.4
## Retail
### Tweak
- Castbar glows on Player Castbar looked wonky when reducing the castbar width. Should be fixed.
- Added some custom code for Buff & Debuff filtering that allows you to for example anchor a WeakAura to a specific aura on TargetFrame/FocusFrame. I don't intend to do much with this, if you want to know how it works just ask me about it on the Discord.
## Mists of Pandaria
### New
- Aeghis profile for MoP
- Added color options to Font settings in Fonts & Textures section like on Retail.
- New setting to hide Druids Eclipse Bar Text in Misc section.
### Bugfix
- Fix some issues with background color on minus frames (small unitframes)


# BetterBlizzFrames 1.7.3e
## Retail
### Bugfix
- Fix some scaling issues with aura glows (Important, Pandemic, etc).
## Mists of Pandaria
### Tweak
- Living Bomb now shows Pandemic Glow when its below 3 seconds left instead of the default 5 (explode refresh window)
## All versions
### Tweak
- Buffs & Debuffs: Unselecting Filtered Buffs Icon now also deletes its saved position. Use that should the icon ever accidentally get saved in some hidden location.



# BetterBlizzFrames 1.7.3d
## Retail
### Tweak
- Fix some lines from OCD Tweaks setting meant to fill gaps on PlayerFrame gaps still showing when using MiniFrame setting for PlayerFrame.
## MoP/Cata/Wrath
### Tweak
- Settings with checks for Dragonflight UI now only sends a chat message it might conflict with DFUI but does not turn the setting off unless specificaly mentioned.

# BetterBlizzFrames 1.7.3c
## MoP/Cata/Wrath
### Tweak
- Added check for Dragonflight UI before enabling OCD Tweaks and Class Color Frames to avoid conflicts. Will be turned off if DF UI is enabled (Use the settings in DF UI instead for those).
- SettingsPanel now resets to its default location between reloads as intended. If you really dont want to be able to drag-and-move this at all then type /run BetterBlizzFramesDB.dontMoveSettingsPanel = true

# BetterBlizzFrames 1.7.3b
## Retail
### Bugfix
- Fix "Color FrameTexture" setting not working properly for Target ToT and Focus ToT
## Cata/Wrath
### Bugfix
- Fix new Format Numbers lua file missing reference in the toc file on Wrath/Cata causing lua errors

# BetterBlizzFrames 1.7.3
## Retail
### New
- Hide ActionBar1 (Misc) (Edit Mode wont let you)
### Bugfix
- Fix font settings for default PartyFrames' health & mana text not working.
- Fix issue with healthbar color + changed texture
## Mists of Pandaria
### New
- Format Numbers setting (under "All Frames" in /bbf). 
### Tweak
- Minor tweaks to Important Glow texture positions and some minor bugfixes with its size depending on settings.
## All versions
### Bugfix
- Fix some minor issues with castbar "ToT Offset" settings impacting both default castbar movement and with Aura Filtering enabled.


# BetterBlizzFrames 1.7.2d
## Retail
### Bugfix
- Fix errror in Format Numbers due to nil unit on dead check.

# BetterBlizzFrames 1.7.2b-c
## Retail
### Tweak
- Add missing AlternateFrameTexture (Shadow Priest etc) to "Color Frame Texture" setting.
### Bugfix
- Fix "Simple Castbar" setting for Player Castbar sometimes displaying text shadow texture again.
- Fix Format Numbers displaying numbers when unit was dead.
- Fix overlapping alternate manabar text with always show manabar for rdruid setting.
## Mists of Pandaria
### New
- Added Icon XY sliders for Player Castbar Icon
### Tweak
- Player Castbar Icon moved down 2 pixels to align properly with the castbar.
### Bugfix
- Bigger Healthbars: Fix TargetFrame/FocusFrame threat glow texture sometimes resetting to the smaller healthbar size texture.
- Fix "Color Level Text" not being displayed and toggled properly.


# BetterBlizzFrames 1.7.2
## Retail
### New
- New Player Castbar setting: "Simple Castbar". Hides the text background on the player castbar and moves the text up inside of the castbar.
### Bugfix
- Fix "Fade MicroMenu" setting fully hiding BagsBar. Also tweaked how it fades things a bit.
## Mists of Pandaria
### Tweak
- Dark Mode: Added Priest's Shadow Orbs background texture to dark mode.
- LossOfControl: Add missing some missing interrupts and fixed some durations. Thank you to Moonfirebeam & Jumpsuitpally for reporting <3
- Player CastingBar has had it's position moved up 9 pixels to match Blizzard's location for it. You might have to move it back down 9 pixels to fit your UI. Apologies for the inconvenience. It has also recieved a very minor tweak to its border size.
### Bugfix
- Buffs & Debuffs: Important Glow & Purge Glow had their positioned tweaked and fixed a bit.
- Fix "Hide Arena Frames" setting to not cause lua errors due to Blizzard changes in 11.1.7 (thats also active on classics)
- Fix background color on unitframes not being positioned correctly while using Bigger Healthbars and targeting a "minus" mob.



# BetterBlizzFrames 1.7.1l
## Retail
### Bugfix
- Fix some bugs with Cooldown Manager settings. Properly centers the "Tracked Buffs" bar and no longer shows some icons that should be hidden (like non-active buffs). Vertical layout however is still not properly supported.
- Fix "UnitFrame Background Color" setting not being positioned correctly on the FocusFrame.
## Cata/MoP
### Tweak
- Remove custom Dampening Display since Blizzard added it by default.
## All versions
### Tweak
- Dark Mode: Now colors Bartender4 oldschool ActionBar art as well.
### Bugfix
- Fix Queue Timer playing the alert sound for 5sec left when already accepted into the Dungeon.
- Classics: Fix an issue with font replacement causing it to not properly change font on everything it should.


# BetterBlizzFrames 1.7.1k
## Cata/MoP
### Bugfix
- Fix nil error due to a copypaste error between BetterBlizzCC & BetterBlizzFrames

# BetterBlizzFrames 1.7.1j
## All versions
### Tweak
- Dominos support for ActionBar Font Change & Hiding Macro/Hotkey Text.
- Classics: Added instructions on how to import custom fonts and textures to that section.
## Cata/MoP
### Tweak
- Blizzard added LossOfControl by default for MoP. The BBF version still has a few improvements but also limited to PvP only spells for the most part. So if the setting is enabled it will show the BBF version everywhere except for instanced PvE content.
### Bugfix
- Fix healthbar texture change not changing the name background texture of FocusFrame.
## Retail
### New
- Added Clasic Frames specific right-click subsetting for "Change UnitFrame HealthBar Texture" that also changes the name background texture.

# BetterBlizzFrames 1.7.1i
## Retail
### New
- Hide ActionBar Crafting Quality Icon setting.
- Dark Mode: Elite Texture, for Target/Focus Elite Texture. 
## Mists of Pandaria
### Tweak
- Added missing Eclipse Bar and Shadow Orbs to "Hide Player Resource" setting.

# BetterBlizzFrames 1.7.1h
## Retail
### Bugfix
- Fix typo in Aeghis profile import, making it impossible to enable the profile.
- Fix MicroMenu size (edit mode box) getting wild because of Move Queue Eye setting after changes from Blizzard in 11.1.7. Your MicroMenu might move slightly due to this new change.

# BetterBlizzFrames 1.7.1g
## Mists of Pandaria / Cata
### Bugfix
- Fix UnitFrame Number Font setting not working properly on all numbers.
## All versions
### Bugfix
- Fix Queue Timer's audio warnings when below 5 sec not playing for PvE queues.

# BetterBlizzFrames 1.7.1f
## Retail
### Bugfix
- Fix Hiding Arena Frames causing addon action blocked error. This may cause them to pop back up during combat, need more testing.

# BetterBlizzFrames 1.7.1e
## Retail
### Tweak
- Aeghis profile update

# BetterBlizzFrames 1.7.1d
## All versions
### New:
- Hide CompactRaidFrame Border setting. Tldr: lets you keep Blizzards "Border" setting on for a thin border around each party member but remove the thick border surrounding all of them.
### Tweak
- Dark Mode now also darkens RaidFrame Border.
- Names on frames should now have identical width as default names.
- Party Castbars no longer shows pet castbars
## Mists of Pandaria & Cataclysm
### New
- Mmarkers profile added.
### Tweak
- More tweaks to Loss of Control. Now always prioritizes stuns/horrifies over other CC regardless of duration and if other hard CC is active it puts that on the smaller side icon.
## The War Within
### Tweak
- "Hide Dragon" setting now also hides Dragon while using Classic Frames setting.
### Bugfix
- Fix Arena Names group member update not working properly in starting room on group member updates
## All classic versions
### Bugfix:
- Fix Debuff Aura Filtering not positioning debuffs correctly.


# BetterBlizzFrames 1.7.1c
## MoP & Cata
### Tweak:
- Added few more absorb spells to absorb trackers while Blizzards searches for their lost Absorb API
- Tweaked "Purgeable" buff filter to show all Magic regardless if you had "Always show purgeable texture" enabled or not.
### Bugfix:
- Fix missing Solar Beam ID and some interractions between Solar Beam Interrupt and Silence duration.
- Fix Loss of Control showing up when getting "Interrupted" on things like First Aid Bandages etc.
- Fix missing queue timer settings on MoP/Cata.

# BetterBlizzFrames 1.7.1b
## MoP & Cata
### Bugfix:
- Fix Solar Beam not showing on Loss of Control due to having no duration. That is now accounted for and shows proper duration.

# BetterBlizzFrames 1.7.1
## MoP & Cata
### New:
- "Icon Only" mode for Loss of Control. Right click "Enable Loss of Control" to toggle on/off.
- MoP PvP Whitelist import button in Buffs & Debuffs aura section!
- Hide Totem Timer Text (Misc. MoP specific.)
- TotemFrame scale setting (Misc. MoP specific)
### Tweaks:
- Updated "Stealth Indicator" in Misc to work for Cata/MoP.
- Loss of Control tester is now working for Cata/MoP.
- Few more missing auras for Loss of Control added.
- Add TotemFrame borders to dark mode.
- Fix some party/pet castbar issues on Cata/MoP
## All versions
### Bugfix
- Changed Race Indicator to use Race ID's instead so its both easier and works properly on non-english clients.

# BetterBlizzFrames 1.7.0g
# MoP & Cata
- Minor tweaks & bugfixes

# BetterBlizzFrames 1.7.0f
# MoP & Cata
- More tweaks to Loss of Control frame.
- Added missing CC to Loss of Control frame.
- Added setting to hide background on Monk Chi Resource.
- Added "Raise Castbar Strata" setting to misc.
- Added Shadow Priest Orbs to Resource Scale/Position settings.
- Fixed Monk Resource being almost impossible to move.
- Fix Legacy Combo Point support for Arcane Mage staying active when not specced Arcane.

# BetterBlizzFrames 1.7.0e
# MoP & Cata
- Fix oopsie in LoC.

# BetterBlizzFrames 1.7.0d
# MoP & Cata
- More tweaks and spells to Loss of Control frame.

# BetterBlizzFrames 1.7.0b & 1.7.0c
## MoP & Cata
- Fix some issues with Loss of Control frame.

# BetterBlizzFrames 1.7.0
## Mists of Pandaria & Cata
- Lots of Retail features brought to MoP and Cata and fixed some things.
### New:
- Loss of Control feature (on by default) which is very similar to retail but with a few improvements like showing what you are interrupted on and a 2nd icon to keep viewing your lockout duration during a different CC.
- BBF adds Dampening stack count on Debuff in Arena.
- Hide Arena Frames fixed for Cata/MoP
- Queue Timer added for Cata/MoP
- Legacy Combo Points settings (position & size etc) added for Cata/MoP
- Move and scale resource added for Cata/MoP
- BBF fixes missing Purge texture on TargetFrame for Druids with Symbiosis on Shaman (With aura settings enabled)
- BBF makes Astral Power always show on Druid's Eclipse bar.
### Bugfix:
- Fix "Always show purge texture" causing enrage dispel effects to not glow.
- Fix Print Spell IDs setting in Buffs & Debuffs section.
### Note:
- Very many changes behind the scenes so possible I've missed a bug or two and forgot to mention smth in notes. Please report if you encounter bugs.


# BetterBlizzFrames 1.6.9b
## Retail
### Tweak:
- Cooldown Manager settings now properly supports Vertical layout.
## All versions
### Bugfix:
- Fix an issue causing the Important Aura Glow appear to flicker on auras when Important, Pandemic and Dark Mode: Auras were all enabled.



# BetterBlizzFrames 1.6.9
## Mop Beta
- MoP Classic now loads Cata files. This is not fully updated to MoP and will more than likely require tweaks. Please bugreport so I can fix.
## Retail
### New:
- Healer Indicator setting: Adds a cross icon on Target/Focus if they are a healer and also changes portrait to healer icon. Settings for both in Advanced Settings.
### Tweak:
- Cooldown Manager: Now supports centering and re-arranging on the "Tracked Buffs" bar as well.
- Added a missing Solar Beam Spell ID to the "Interrupt CD Color" castbar setting and also added Priests Silence back to it.
### Bugfix:
- Fixed a couple of issues with the Cooldown Manager settings. Please Bugreport if you run into more issues.
- Fix "Format Numbers" setting still showing numbers when the "Dead" text is showing on a dead unit.



# BetterBlizzFrames 1.6.8e
## Retail
### Tweak:
- Skip "OCD Tweaks" setting if EasyFrames is enabled (not needed)
- "Hide Level: Always" now also hides the Skull texture for bosses etc.
### Bugfix:
- Fix Castbar Interrupt Color's "Soon Highlight Spark" Position on Evoker Empowered Casts.
## Classic & Cata
### Tweak:
- Slight tweak to "Bigger Healthbar" setting because with some size combinations the healthbar showed a few pixels outside of the frame border.


# BetterBlizzFrames 1.6.8d
## All versions
### Tweak:
- If "Class Color Health" is enabled in BBF and BetterBlizzPlates' "NPC Color" is enabled the Target/Focus healthbars will now be colored their BBP Nameplate Color as well.
- UnitFrame Background Color (Misc) now supports EasyFrames.
### Bugfix:
- Fix Arcane Mage Charges not being moveable with "Move Resource" setting due to it being missing after some code cleanup.
- Fix DarkMode setting affecting ActionBars without that part enabled when the dark value was set to 0.

## Retail
### Tweak:
- Quick Hide Castbar setting now also works on sArena castbars.
- Aeghis profile update.
- Tweaks to Interrupt spell list for Castbar Interrupt Color.
### Bugfix:
- Fix inconsistencies for Castbar Interrupt Color.


# BetterBlizzFrames 1.6.8c
## Retail
### Tweak
- Added a safe check for Buffs & Debuffs filtering so it wont error if Blizzards BuffFrame.auraInfo is missing. This missing is highly unexpected and I have no idea why/how it can even be missing. Temporary workaround so addon loads normally with Buff Filtering enabled until I can figure out why this is. For the extremely few affected (1?) Buff Filtering on Player Auras won't work, but it wont error now and addon functions normally.



# BetterBlizzFrames 1.6.8b
## Retail
### New:
- Interrupt CD Color (Castbars) now has a subsetting that also enables it on Arena Frames (Blizzard, Gladius, GladiusEx, sArena)
### Tweaks:
- Removed temp OmniCC fix since it has been fixed.
- Removed "Disable AddOn Profiler" since it has been restricted by Blizzard.
### Bugfix:
- Fix Target & Focus Castbar x & y position settings getting reset to 0 when opening the GUI with "Detach Castbar" setting enabled.



# BetterBlizzFrames 1.6.8
## Retail
### New:
- Cooldown Manager Tweaks: New section with settings for Blizzards new "Cooldown Manager" feature. These settings will let you hide, change the priority/position, and center the icons. Early version.
- Temporary OmniCC Fix setting in Misc (Duplicate CD Timer, from a Blizzard change).
### Tweak:
- Changed color on Legacy Combo Points with dark mode enabled a little.
### Bugfix:
- Fix Class Color Health setting causing some npcs that were hostile to show as neutral.



# BetterBlizzFrames 1.6.7f
## Retail
### Tweak:
- Fix a healthbar color function running on login unintentionally potentially causing issues in combination with other color addons.


# BetterBlizzFrames 1.6.7e
## All versions:
### Bugfix:
- Fix Pet Castbar not being created unless Party Castbars were enabled.
## Retail:
### Bugfix:
- Fix issue with healthbar colors when combining class color, TRP3 color and retexturing healthbars.
## Classic Era & Cata:
### Bugfix:
- Fix text position on pet castbar


# BetterBlizzFrames 1.6.7d
## All versions:
### New:
- "Only show last name of NPCs" setting (Misc).
## Retail:
### Tweak:
- Format numbers setting now also formats billions. 12766 M -> 12.8 B
- Made Class Color FrameTexture setting compatible with dark mode setting (if enabled), so that when no class color is available it darkens the frame instead of its original color.
## Classic Era/SoD
### Bugfix:
- Fix Player Castbar Spark being smaller and out of position due to it being different than the Cataclysm one and requiring tweaks.




# BetterBlizzFrames 1.6.7c
## Retail
### New:
- Class Color FrameTexture (General, All Frames) - Class colors the border texture on Player/Target/FocusFrame.
- TRP3 Color FrameTexture (Misc)
### Bugfix:
- Fix hiding Monk Resource causing lua error on zone change loading screens.



# BetterBlizzFrames 1.6.7b
## Retail
### New:
- More TRP3 Stuff: TRP3 Healthbar Color, First & Last Name options, Name color option.
### Tweak:
- Added missing Dominos StanceButtons and PetActionButtons to Dark Mode.
- Made Classic Castbar options color uninterruptible castbars on Target/Focus/Party gray as well.
- StatusBar Text Format setting now also works with "NONE" as StatusText (for mouseover)
### Bugfix:
- Fix Dark Mode darkening all of the textures in Legacy Combo Points and not just the background like intended.
- Fix names not being moved properly in combination with EasyFrames
## Cata
### Tweak:
- Removed old coloring of heal prediction on TargetFrame since Blizzard have now fixed it and it is not needed.


# BetterBlizzFrames 1.6.7
## Retail
### New:
- Hide Resource Tooltip - Hide resource frame mouseover tooltip. (General, PlayerFrame)
- Support for TRP3 Names (Misc)
### Tweak:
- Improved AddonList setting now also adds a "Hide unloaded dependency AddOns" checkbox on the AddonList that sorts unloaded dependency addons down with the other disabled addons.
- Tweaked "Legacy Combo Points" position when using Retail Frames. If you have these settings then you will have to tweak your settings slightly due to this.
### Bugfix:
- Fix issue with Classic Frames setting showing TargetFrame Elite Texture (and some other things) above ToT Frame.
- Fix Party Castbar setting hiding during Test Mode when adjusting settings.

## Classic & Cata
### Tweak:
- Added tweak to "OCD Tweaks" setting so it does not warp the bag menu textures when used together with Dominos due to Dominos changing this.



# BetterBlizzFrames 1.6.6
## Retail
### New:
- Arena Optimizer (Misc): Tune some CVars when entering Arena, and back again when you leave, to boost FPS slightly during Arena.
### Tweak:
- Made the retail elite textures available for PlayerFrame's "Elite Texture" setting while Classic Frames setting is enabled. Now 7 different options total for Classic Frames.
- "Hide Prestige Badge" and "Hide PvP Icon" is now 1 combined setting.
- Buffs & Debuffs: "Increase Aura Frame Strata" setting is now enabled by default.
- Legacy Combo Points "Show Always" now also affects the more classes setting.
- Added "Blizzard CF" texture which is the old default texture. Use this in combination with Classic Frames if you want as similar as old Classic Frames as possible.
### Bugfix:
- Fix Buffs & Debuffs setting "Increase Aura Frame Strata" not showing auras above ToT frames when Classic Frames was enabled.



# BetterBlizzFrames 1.6.5l
## Retail
### Bugfix:
- Fix the "UnitFrame Background Color" setting causing the background made to overlap Portrait texture on Target/Focus.
- Fix naming typo in some of the druid manabar stuff causing a lua error.


# BetterBlizzFrames 1.6.5k
## Retail
### Tweak:
- "Hide Objective Tracker during Arena" is now checked by default.
### Bugfix:
- Fix ToT HealthBar Texture being too small when Classic Frames + Re-texture setting with "Blizzard" texture. I reverted this change to "Blizzard" texture, if you are looking for the default texture please use "Blizzard DF".


# BetterBlizzFrames 1.6.5j
- Skipped.

## Classic & Cata
### New:
- Added "Hide Resource/Power" setting for PlayerFrame (ComboPoints, Runes, etc)


# BetterBlizzFrames 1.6.5i
## Retail
### Tweak:
- Classic Frames: Pixel position tweaks to group indicator. Made Warlock Shards' Border slightly darker to match the UnitFrame texture (only if Dark Mode is not already selected)
- Added Legacy Combo Points to Dark Mode.
- Added duration to show on Sanctified Ground and Absolute Serenity auras with aura settings enabled.
- Added ToT & PetFrame to "UnitFrame Background Color" setting.
### Bugfix:
- Fix Class Color "Skip Self" option showing health as white and not green when texture replacement setting is on.
- Fix default party frames not getting retextured with retexture setting
- Fix oversight on Player Classic Castbar setting not coloring the castbar gray during uninterruptible state.



# BetterBlizzFrames 1.6.5h
## Retail
### Tweak:
- Edit Mode Alpha slider is now top right inside the Edit Mode Window for better visibility.
- More schizo pixel tweaks to Classic Frames setting.
### Bugfix:
- Fix wrong boolean in hide/show level frame on ClassicFrames setting causing it to hide lvl without the setting enabled.


# BetterBlizzFrames 1.6.5g
## Retail
### New:
- Player Elite Frame setting.
### Tweaks:
- A few minor pixel tweaks to Classic Frames.
- Classic Frames: If Hide LvL is selected it now also fixes the Glow texture and uses a better texture.
- Legacy Combo Points default position updated for Retail UnitFrames.
- "Mini-Frame" settings now work with Classic Frames setting as well.
- "UnitFrame Background Color" setting position tweaked to work with Classic Frames
### Bugfix:
- Fix absorb texture not showing properly with texture swap enabled.
- Classic Frames: Fix Reputation Color (color behind Name) on Target/FocusFrame staying hidden after targeting a minus mob.


# BetterBlizzFrames 1.6.5f
## Retail
### New:
- "Disable Addon Profiling" setting. Should improve performance a tiny bit. (Misc)
### Tweak:
- "Remove AddonList Categories" is now "Improved AddonList". It now in addition to removing categories sorts enabled addons at the top and disabled addons at the bottom for better overview.
- "Hide PvP Timer" is now a default enabled setting. Eyesore (5m timer text on PlayerFrame for no reason)
- Minor pixel position tweaks to some Classic stuff that was off
### Bugfix:
- Fix Dark Mode not coloring Druid Combo Points on login when not in cat form (due to them not existing yet). Added a listener that colors them as soon as they exist.


# BetterBlizzFrames 1.6.5e
## Retail
### New:
- Druid: Show Mana while in Cat/Bear (as resto) (Misc)
### Tweak:
- I've decided to make both Druid: Show mana while in Cat/Bear (as resto) and Druid: Show combo points in normal form on by default. I believe they are so close to core features and something that should already exist that I want them on by default. They can of course still be turned off in Misc.
### Bugfix:
- Fix Legacy Combo Points not turning off after disabling the setting. (Will require a re-toggle for affected users)
- Fix "Always show druid combo points" not working due to a last second typo.



# BetterBlizzFrames 1.6.5d
## Retail
### New:
- Added support for more classes with resources to work with legacy combo points.
- Added sliders to adjust legacy combo point frame position and scale.
- Added optional Legacy Combo Points Class Color setting for the non-standard classes.
### Tweaks:
- Minor tweaks to Classic Frames setting for position/scale of some class resources.
### Bugfix:
- Fix Druid Blue Combos not working due to a mistake after introducing the legacy combo points as well.
- Fix ToT frame texture being being jank when both "Classic Frames" and "Hide Shadow" settings were enabled. Not intended to be run together, now "Hide Shadow" does not get run with Classic Frames enabled.



# BetterBlizzFrames 1.6.5c
### New:
- Blue Legacy Combo Points (Overcharged & Berserk)
### Tweak:
- Add missing spell to Interrupt Indicator: Axe Toss (Demo Warlock)
### Bugfix:
- Fix Player Level Text color being reset back to default on loading screens with color setting on.
- Fix Aura Sorting becoming wonky on Target/FocusFrame from a change a few patches ago.
- Fix "Move Resource" not working if class subsetting of "Move Resource to TargetFrame" was enabled even though "Move Resource to TargetFrame" was unchecked.

# BetterBlizzFrames 1.6.5b
- Minor tweaks and fixes

# BetterBlizzFrames 1.6.5
## Retail
### New:
- ClassicFrames setting. A super lightweight ClassicFrames option. Turn UnitFrames (Player, Target, Focus, ToT, Party) into the old Classic look. (General)
- New setting: Hide Mana Feedback, setting that hides the animation when you lose/gain mana/energy for instant feedback (General)
- New setting: Hide Full Mana FX, setting that hides the glowing animation on the right side of your manabar when you are full mana/energy (General)
- New setting: Player: Hide Health Loss Animation.
- New setting: Show Druid combo points in normal form when you have active combo points.
- Font Color settings in Font & Textures section.
- Reduce Edit Mode Glow: Change the transparancy of the blue select alpha in Edit Mode so you can actually see where you move stuff (Misc)
- New "Legacy Combo Points" setting that enables the old combo points with a CVar (and fixes their positioning)
- Legacy Combo Points: Show Always setting.
- Hide Pet Hit Indicator
### Tweaks:
- Paladins Holy Power and Legacy Combo Points now also supported for "Instant Combo Points" setting.
- Aura Filtering now also shows duration on auras Power Word: Barrier, Earthen Wall and Grounding Totem in addition to Smoke Bomb.
- Dark Mode: Tooltip option now also colors the background black and not just the borders.
- New font used in GUI and tiny makeover to fit some more settings and have it look a tiny bit less messy.
- Texture changing now also effects default party frames
- HealthBar texture change now also changes the textures of Heal Prediction/Absorb textures on the bar.
- Tweaks to interrupt list for interrupt color, only counting pure kicks again.
- Add default Party Frames to Format Numbers setting.
- Aeghis profile update
### Bugfix:
- Fix Classic Castbar Non-Interruptible Border positioning getting messed up without icon scale at 1
### Note:
- Accidentally released the alpha version of 1.6.4 as main release version on CurseForge. There were some minor bugs that was not intended to be released but nothing that would cause issues. I've bumped the version number to 1.6.5 now just to avoid confusion.



# BetterBlizzFrames 1.6.4a
## Retail
- Alpha version of 1.6.5, skipped



# BetterBlizzFrames 1.6.3e
## Retail
- New sub setting to "ActionBar Cooldown Fix for CC" to always hide CC duration from ActionBars
- Fix "ActionBar Cooldown Fix for CC" causing a nil error due to some macros.



# BetterBlizzFrames 1.6.3d
## Retail
- Tweaks to "ActionBar Cooldown Fix for CC" to work with macros properly.


# BetterBlizzFrames 1.6.3c
## Retail
- Tweaks to the new "ActionBar Cooldown Fix for CC" setting. Should be more efficient and reliable now.
- Fixed up some typos relying on my other addon BetterBlizzPlates, instead the addon itself BetterBlizzFrames. Who named these...



# BetterBlizzFrames 1.6.3b
## All versions
- Fix "Hide Error Frame" setting only hides actual errors and not quest progress text etc.
## Classic Era
- Fix typo causing lua error
## Retail
- Remove castbar strata setting after more testing and updated "Raise TargetFrame Level" setting. They essentially had the same purpose. This setting will see more tweaks.





# BetterBlizzFrames 1.6.3
## The War Within
### New:
- ActionBar Cooldown Fix for CC, enable to have your ActionBar cooldowns show their proper duration while youre cced. By default if a CD is lower than the duration of the CC youre in it will not show, potentially baiting you to trinket kick while kick still has 3 sec CD etc.
- Add "Show Purge Texture on Player Buffs" setting (Buffs & Debuffs)
- Raise TargetFrame Level setting (Misc)
- Raise Castbar Stratas setting (Misc)
### Tweak:
- Kalvish profile update
- Tweak to "Remove AddonList Categories" setting to be more reliable.
### Bugfix:
- Even more bugfixes for some classes "Move Resource to TargetFrame" setting.




# BetterBlizzFrames 1.6.2b
### Bugfix:
- Fix missing variable on focus castbar for castbar interrupt color




# BetterBlizzFrames 1.6.2
## The War Within
### New:
- Move Resource setting (Misc). Lets you move Resource freely. (Not wrapped around TargetFrame like the existing setting, which still is there)
- Remove AddonList Categories setting (Misc)
- Kalvish profile (www.twitch.tv/kalvish)
### Tweak:
- Castbar Interrupt Color setting now also now also puts a green line exactly where your interrupt gets ready.
- Blacklisting auras that are already in the blacklist but with a "Show Mine" tag now overwrites it and removes the tag instead of notifying about duplicate.
- "Reset BBF" button moved to show in Advanced Settings section.



# BetterBlizzFrames 1.6.1
## The War Within
### New:
- Instant Combo Points setting (in Misc). Remove combo points animations for instant feedback on Rogue, Druid, Monk and Arcane Mage.
### Tweak:
- Add more auras to to PvP Whitelist. Thanks to Zwacky for gathering the ids.

## Classic Era & Cata
### Tweak:
- Moving BuffFrame/DebuffFrame is now optional but on by default. Depending on your addons BetterBlizzFrames might've taken control over other things moving it.
- Added TempEnchants (Weapon Enchants etc) to Masque frames.
### Bugfix:
- Fix issues with name not showing on default party frames sometimes.




# BetterBlizzFrames 1.6.0i
## The War Within
### Bugfix:
- Another tweak to "Move Resource to TargetFrame" setting that should hopefully make it not bug out when Blizzard have not created the combopoints in time.



# BetterBlizzFrames 1.6.0h
## The War Within
- Added Smoke Bomb ID's to PvP Whitelist. Not sure why I didn't have these included before but I feel theyre important enough. This whitelist is still meant as complimentary to all auras and not meant to be a pure whitelist.
- Nahj profile update

# BetterBlizzFrames 1.6.0g
## All versions
- Remove Skip GUI setting, now on by default.

## Retail
- Move Resource to TargetFrame setting fixed for some classes with unique power.

## Classics
- New Intro screen with profiles for new users.
- Darkmode: Add Minimap texture around Clock Time to be colored as well.
- Fix typo causing lua errors for people without hide realm name on




# BetterBlizzFrames 1.6.0f
## The War Within
- Adding Mage Barriers to Whitelist now only Glows/Enlarges if they are specced into Overpowered Barriers. (This can be turned off with /run BetterBlizzFramesDB.opBarriersOn = false)
- Added Ancient of Lore, Prismatic Barrier Immunity & Bloodstones Haste buff to PvP Whitelist Preset.

## The War Within, Classic Era & Cataclysm
- Fix some default party frame name stuff



# BetterBlizzFrames 1.6.0e
- Added new pvp auras to whitelist preset and removed the ones purged by Blizzard.
- Fix issue with deleting a spell from whitelist/blacklist that no longer has any valid spell information because of removal from Blizzard.
- Fix Monk Combo Points not getting moved to TargetFrame with the setting for that on.
- Potential fix for rare issue with rogue combo points sometimes not being in proper order with the move to targetframe setting.
- Fix frame name issues with EasyFrames



# BetterBlizzFrames 1.6.0d
- Add a new setting for Arena Names to chose between Party1 or SpecName for Party units. (Right-click Show Spec Names)



# BetterBlizzFrames 1.6.0c
- Update Arena Names logic to no longer require Details to get spec names
- Fix missing logic for hiding role icon on default party frames
- Fix old function name in GUI related to hiding role icons causing a lua error when clicked.
- Fix moving of Filtered Buffs Icon potentially causing lua error on Classic versions.



# BetterBlizzFrames 1.6.0b
- Fix Hide Names not working on Era
- Fix aura issues from Buff Filtering on Classic versions after update
- Add missing ToT frames to retexture unitframes setting
- Fix class color names not recoloring when arena names are in effect
- Fix a missing if statement causing some of the new texture logic to go through and color healthbars unintentionally
- Fix name position when using DragonflightUI & EasyFrames
- Fix non-english names having font issues (squares) with default font
- Fix Arena Names with Spec Name + Arena ID showing "Frost Arena 1" instead of "Frost 1"
- Change player aura filtering setting to just hide Buff/Debuff Frame if Show Buff or Show Debuff is unselected. This will stop it from doing a lot of unneccesary filter logic.
- Fix Filtered Buffs Icon causing a lua error on Classic versions due to Blizzard just removing a function that still exists on Retail..
- Fix Arena Names only accounting for party and arena units and others when Hide Realm Name setting was not on.
- Fix Arena Names to again always show friendly units as Party 1 and Party 2 or your own name trumping Spec Names (Its more clear this way imo).
- Fix default party frame names being hidden due to some missing logic.
- Added Dwarf and Dark Iron Dwarf to racial indicator
- Added "Show Race Icon" setting to Racial Indicator. Previously only showed Spell icon for the racial (Shadowmeld etc)

# BetterBlizzFrames 1.6.0
## The War Within, Cata & Era
### Important Note:
- Some of the Buffs & Debuffs sorting settings are now enabled by default. Because of this they may have turned on for you, please double check your aura settings in the Buffs & Debuffs section.
### New:
- Aeghis Profile (www.twitch.tv/aeghis)
- UnitFrame & RaidFrame texture swap
- Font settings
- New: UnitFrame Background Color (Misc)
- Skip GUI setting, on by default.
- Search functionality is now on Classic versions as well.
### Tweaks:
- Overshields setting updated to look identical to Retail for both Classic Era and Cataclysm
- Hide Level setting now hides the circle texture around the level when using ClassiFrames addon or on Classic version of the game.
- Fix OCD Tweaks settings for Classic Era and tweaked a few things on retail.
- Aura filter settings on Classic versions updated to the more optimized version thats been on retail awhile.
- Added missing Touch of Karma buff to the pvp whitelist.
- Filter toggle keybind/function now on classic versions as well.

## The War Within
### New stuff:
- Move Resource to Target setting now also has a setting to drag Resource/ComboPoints to wherever you want.
- Resource/ComboPoints Scale setting in Misc
- Moveable FPS Counter & Outline FPS Font (Misc)
- CompactPartyFrame Scale Setting
### Bugfix:
- Fix Shield Border on Uninteruptible casts for Classic Castbars settings not always wrapping around the castbar perfectly.
- Fix Format Number setting sometimes causing lua errors for certain classes with Alternate Power.
- Fix Alternative Frame Texture & Alternative ManaBar not being hidden with the Mini-Frame settings in Misc. Also slight adjustments due to new name settings.

## Classic Era
### New stuff:
- Added misc setting that is on by default: Makes it so Hunters popping feign death in raid does not show as dead. Less Hardcore Heart Attacks.
### Bugfix:
- All absorb settings fixed and updated.

### Note
- May have missed some other minor bugfixes in the patch notes, and may have introduced new ones. Please keep reporting bugs, however minor.






# BetterBlizzFrames 1.5.9b
## The War Within
### Tweak:
- Add AlternatePowerBar to Format Numbers
### Bugfix:
- Fix oopsie with "Hide Shadow" setting not hiding it on PlayerFrame after introducing the "Mirror TargetFrame" setting.
## Cataclysm
### Bugfix:
- Fix Buffs & Debuffs setting "Always show purge texture" not working.

# BetterBlizzFrames 1.5.9
## The War Within
### New stuff:
- Snupy profile (www.twitch.tv/snupy)
- PlayerFrame: Mirror TargetFrame (Makes PlayerFrame symmetrical and round like TargetFrame is) (Experimental)
- Classic Castbars setting
### Tweak:
- Overshields now supported for ClassicFrames addon.
- Few more auras in the blacklist preset.
- Hide Role Icon, Hide Names and Hide Realm Names (for Party) is now active in raid as well. (The name stuff still needs a rework when I get time)
### Note:
- I wanted to push a few more new features but it will have to wait until I have had more time developing and testing them.

# BetterBlizzFrames 1.5.8
## The War Within
### New stuff:
- General: "Hide shadow" setting that hides the dark texture behind names on Player, Target, Focus, ToT & Pet.
- Misc: Hide ActionBar Big Proc Glow
- Misc: Hide ActionBar Cast Animation
- Misc: UIWidgetPowerBarFrame scale setting (Dragonflying charges, also ahcievements etc I think? idk I just PvP)
### Tweak:
- Removed a few purgeable auras accidentally added to the pvp blacklist. Purgeable auras can be useful info so should not be hidden.
- Hide XP & Honor Bar setting now shows them when you opener character panel.
- Minor tweaks to evoker normal castbar setting (changed the spark texture as well to be like default)
- Purgeable Buff filter now also activates if "Always show purge texture" is enabled. Used to only follow Blizzard logic requiring a purge ability.
- Mini adjustment to Mini-Frame settings. Hopefully better now?
### Bugfix:
- Fix Darkmode setting missing some Dominos Actionbars.
## Cataclysm
### Tweak:
- Update to 4.4.1 Settings API Support
### Bugfix:
- Fix issue with a Blizzard update resetting the OCD settings new ActionButton HotKey Width.

# BetterBlizzFrames 1.5.7
## The War Within
### New stuff:
- Search feature! Top right SearchBox that normally searches Blizzard settings has now been hijacked and will search BetterBlizzFrames settings instead if you have the BBF settings open. (WIP)
- Hide Resource/Power setting now has individual class settings. Access them by rightclicking the checkbox.
- Misc: Hide Talking Heads setting.
- Misc: Hide XP & Honor Bar setting.
- Misc: Mini-TargetFrame setting.
- Misc: Mini-PlayerFrame setting.
### Tweak:
- The "Normal Evoker Empowered Castbar" setting now also makes sArena castbars normal.
- Nahj profile update
- Tweak Pandemic Timers to never go below base duration (Rot and Decay refresh caused wrong timings)
### Bugfix:
- Fix an issue with the red threat border overlapping auras with ClassicFrames addon.
- Fix issue with the new Misc settings for Queue Status Eye from last patch making the eye unclickable with the settings on.
- Fix/improve the Fade Out Micromenu setting being a bit wonky.
- Fix rare issue with QueueTimer displaying wrong accept timer for PvE.
- Fix issue with QueueTimer stopping updating on queue pop if also queued for PvP same time.

# BetterBlizzFrames 1.5.6
## The War Within
### New stuff:
- Misc: Move Queue Status Eye
- Misc: Fade out Micro Menu
- Misc: Hide BagsBar
### Tweak:
- Pandemic Glow for auras that have a pandemic effect is now properly glowing when 30% of their duration is left instead of a flat 5 sec like it was before. For non-pandemic auras the default timer is still 5sec. For UA and Agony if their refresh talents are picked the Pandemic Glow will first be orange when it enters that range and then turn red when it also enters the 30% window.

# BetterBlizzFrames 1.5.5b
## The War Within
### Bugfix:
- Fixed an issue with the function that checks whether aura lists are in the old format. This issue caused the system to mistakenly treat new lists as old ones, preventing them from importing correctly.

# BetterBlizzFrames 1.5.5
## The War Within
### New stuff:
- Hide Hit Indicator setting, hides inc dmg/healing numbers on PlayerFrame portrait.
### Tweak:
- "Full Profile" export strings can now be imported in the other import windows and will then only import that portion of the profile.
- Added a missing line texture on the left of ChatFrame to "Hide ChatFrame Buttons".
- Add a few more spell ids to blacklist preset.
- Updated Nahj profile.
### Bugfix:
- Improved Queue Timer for PvE queues. Should now stay accurate between reloads etc.
- Added a fake duration to Temp Enchants (Blizzard API is ass) to avoid errors when "Less than one min" filter is selected for Player.
- Fix FocusFrame Castbar Extra ToT Offset not being active on the frame.
- Fix some unintended changes to Overshields on PlayerFrame, TargetFrame & FocusFrame.
- Fix issue with Absorb Indicator not displaying on login/reload.
- Fixed Druid Blue ComboPoints not getting activated if Druid was not in catform during login/reload.

# BetterBlizzFrames 1.5.4b
## The War Within
### Tweak:
- Typing in aura lists input field now searches in the list as well.
- Added more auras to the pvp preset for aura blacklist and whitelist. (Remember this can be re-imported as it will merge your with your current settings and only add new auras)
- PSA: These presets can be found in the Import/Export section.
### Bugfix:
- Fix "Hide TotemFrame" setting.

# BetterBlizzFrames 1.5.4
## The War Within
### New stuff:
- You can now set a keybind to toggle all filters on/off to view all unfiltered auras momentarily. Or macro `/run BBF.ToggleFilterOverride()`
- Queue Timer: Display the amount of time you have to accept PvP and PvE queues ala SafeQueue.
- Misc: Minimize Objective Frame Better: Hides the objectives header as well when clicking the minimize button. (on by default)
- Misc: Surrender over Leave: Makes typing /afk in arena Surrender instead of Leaving so you don't lose honor/conquest gain.
- You can now "merge" aura list imports with your current list instead of chosing one or the other. Only new auras will be added doing this and you will not lose your settings on the current auras.
- Show Druid Overcharge charges on PlayerFrame combo points.
### Tweak:
- Nahj profile update
- Smokebomb timer on Player Debuffs now works without Player Debuff filtering on.
- Large restructure of aura lists that should both be cleaner and have better performance.
- Absorb Indicator now says millions instead of thousands. 7300k -> 7.3m
- General performance tweaks
### Bugfix:
- Fix default purge glow not scaling properly with enlarged/compacted auras
- Added missing smokebomb spell id to player debuffs for timer
- Fix issue with BBF Filter Icon potentially saving bad position data and causing lua error on next reload/login.
- Fix rare issue causing checkbox settings not to save for some people.
- Added some missing stop casting events to the Castbar Quick Hide setting.

# BetterBlizzFrames 1.5.3c
## The War Within
### Tweak:
- Adapt "Hide reputation color" and "Hide rest glow" settings to work with ClassicFrames addon.
- Pandemic timer for Agony and Unstable Affliction is now 10s and 8s instead of the regular 5s if the talents are learned.
### Bugfix:
- Added a missing second Smoke Bomb spell id for displaying Smoke Bomb CD.
- Pandemic Glow should now properly hide darkmode border during its activation

# BetterBlizzFrames 1.5.3b
## The War Within & Cataclysm
### New stuff:
- Buffs & Debuffs: Ctrl+Alt Rightclick to blacklist aura with "Show Mine" tag already added.
### Bugfix:
- Fixed new blacklist setting "allow mine" accidentally missing the castByPlayer check.

## The War Within
### New stuff:
- New setting "Quick Hide Castbars": Hide target/focus castbars immediately when cast is finished.
### Bugfix:
- Hide level 80 text now definitely hides level 80 text.
- Fixed Player Aura Filtering making player auras go downwards regardless of settings. Also fixed debuffs in the same go. I mustve been sleep deprived.
- Fixed Party Castbars showing self castbar despite not set to.

# BetterBlizzFrames 1.5.3
## The War Within & Cataclysm
### New stuff:
- Added cooldown timer to Smoke Bomb debuffs to show the duration of Smoke Bomb. Buffs & Debuffs settings need to be on for this to be active.
- Add "Show Mine" checkbox for blacklisted auras.
- Add "Mount" filter for auras. (Needs testing, if you use this and see a mount NOT show up please lmk)

## The War Within
### Bugfix:
- Fix darkmode causing some errors on evoker class.

### Known issue:
- Buff filtering + Collapsed BuffFrame is not supported and will cause issues with positioning of buffs etc. Added a message in chat to mention this and I am working on it.

# BetterBlizzFrames 1.5.2b
## The War Within & Cata
### New stuff:
- Buffs & Debuffs: The filtered buffs icon is now moveable with ctrl+leftclick and you can also change which direction the hidden auras grow.
- Buffs & Debuffs: New setting to hide the duration text on Buff/Debuff cooldown spiral.

## The War Within
### Bugfix:
- Fix player buff filter lua erroring with the 1 min filter due to an oopsie.
- Fix Target & Focus "Only Mine" filters conflicting with "Under 1 Min" filters and causing it to show auras longer than 1min.
- Fix issue with SUI + Masque causing Duration text on player auras to be hidden (again >.<)

# BetterBlizzFrames 1.5.2
## The War Within & Cataclysm
### New stuff:
- Buffs & Debufs: Add cooldown spiral to Player Auras settings.
- Slash Command: You can now also add auras to aura whitelist/blacklist by typing /bbf whitelist/blacklist spellId/spellname. For example /bbf blacklist 113 or /bbf whitelist agony. Can also be shortened to wl/bl.

## The War Within
### Tweak:
- Updated Nahj & Magnusz profiles.
- Hide level 70 text is now Hide level 80 text.
- Dark Mode: Added XP & Honor bar. Added some missing actionbar separators. Fixed soulshards not always being colored.
- Buffs & Debuffs: The duration of Player Auras are now correctly layered above the Important Glow making it more readable.
### Bugfix:
- Fix "Hide party frames" setting not hiding the border around the healthbars.
- Fix missing support for Player Auras stacking left to right and bottom to top with filtering on.
- Fix friendly npcs target of target frames having a white healthbar when used together with the ClassicFrames addon and "Class color frames" setting.

## Cataclysm
### New stuff:
- Class Portraits setting.

## Shoutout
- Shoutout to small-time streamer sodapoppin for trying out the addon.

# BetterBlizzFrames 1.5.1b
## The War Within
### New stuff:
- Recolor Temp Max HP Loss (Player, Target, Focus, Party) to transparent red. (Misc section)
### Tweak:
- Add Ace3 tooltips to DarkMode: Tooltip

# BetterBlizzFrames 1.5.1
## The War Within & Cata
### New stuff:
- Custom Code: Added a section for custom code that runs at login. Made for smaller custom scripts that don't really fit the addon.
- Buffs & Debuffs: "Same Size" setting that makes all auras on target/focus frame the same size. (By default yours are a little bigger)
- Buffs & Debuffs: "Aura Stack Size" setting that lets you re-size the stack text on auras.
### Bugfix:
- Fix SUI + Masque causing Player aura durations to be hidden due to SUI moving them up and Masque overlaying it.

## The War Within
### Tweak:
- Dark Mode Objectives: Add the objective header from the addon "World Quest Tracker".

# BetterBlizzFrames 1.5.0c
## The War Within
### New stuff:
- "Hide Dragon" setting for Target & FocusFrame.
- "Dark Mode: Vigor" setting is now optional, on by default.
### Bugfix:
- Fix Vigor sometimes not being colored due to the frame not existing yet.

## Cata
### Tweak:
- OCD Tweak: Increased Hotkey text width slightly to allow some longer keybind text like it used to be before Blizzard messed up.
- OCD Tweak: Re-apply hotkey text width after instancing because of resets.

# BetterBlizzFrames 1.5.0b
## The War Within
### Bugfix:
- Fixed Target/Focus Castbar Icon reposition tweak meant only for ClassicFrames users being active for all.
- Fix party castbars sometimes showing when no party frame is displayed due to shitty blizzard api.

# BetterBlizzFrames 1.5.0
## The War Within
### New stuff:
- Misc: Hide UI Error Frame setting (Red text: "Not enough mana" etc)
- Dark Mode: Added Dark Mode settings for Game Tooltip, Objective Frame & Vigor
### Bugfix:
- Fix some issues with Party Castbars.
- Fixed an issue on first install where it was not able to get Player Castbar Scale and resulting in an error and causing mischief.
### Tweak:
- Adjusted default position of Target/Focus Castbar Icon when ClassicFrames is enabled. If you are using ClassicFrames you might have to tweak the position because of this.
- Skip moving Target/Focus castbar text when ClassicFrames is enabled so they look like ClassicFrames intend.

## Cata
### Bugfix:
- Fixed an issue where the arena minimap hide setting could cause Lua errors in Cataclysm due to attempts to show or hide the minimap while in combat, specifically when entering or leaving the arena during combat.

# BetterBlizzFrames 1.4.9
## The War Within & Cata
### New:
- You can now choose to skip coloring the PlayerFrame healthbar with "Skip self" next to "Class Color Frames".

## The War Within
### New:
- Class coloring now works with Classic Frames.
- Reputation color also works with Classic Frames.
### Bugfix:
- Updated Interrupt icon function to TWW.

# BetterBlizzFrames 1.4.8e
## The War Within't (Prepatch)
### New:
- Added aura settings to enable enlarged auras depending on friendly/enemy target/focus for retail as well (was already on cata).
### Tweaks:
- Made it so if the addon Classic Frames is enabled the un-interruptible shield around castbars don't get moved.

# BetterBlizzFrames 1.4.8d
## The War Within't (Prepatch)
- Fix target/focus frame dark mode aura borders and re-enabled them.
- Fix the fix for ObjectiveFrame not hiding properly. Delay was not enough as Blizzard now calls to show this frame all the time. Put a hook on it so now it works.

# BetterBlizzFrames 1.4.8c
## The War Within't (Prepatch)
- Fix Interrupt Icon setting due to Blizzard function now returning true/false instead of 1/0
- Tweak default Interrupt Icon position and reset y offset due to this.
- Add a slight delay to fix hiding objective frame etc when entering arena.

# BetterBlizzFrames 1.4.8b
## The War Within't (Prepatch)
- Added "Normal Size Game Menu" setting in Misc section. We're old boomers but we're not that old jesus.
- Fix "Center Names" setting not displaying name due to naming mistake after blizzard switchup.

# BetterBlizzFrames 1.4.8
## The War Within
- Updated to support TWW. Might some things I've missed that needs a quick rename fix. Please report errors.

# BetterBlizzFrames 1.4.7b:
## Retail
### Bugfix:
- Fixed Masque support for Player Castbar not properly adjusting
- Fixed Player Castbar settings resetting on some loading screens.

## Cata
### Tweak:
- OCD Tweaks: Fixed a Blizzard issue where on smaller resolutions (1080p and below?) combined with a small UI Scale would truncate all hotkey text on actionbars even though it is not needed.
- Removed Pet Actionbar fix as it has been fixed by Blizzard.
### Bugfix:
- Fix Masque support timing issue causing it not to be detected on login.
- Fix "Hide Objective Tracker" setting using retail name for frame accidentally.

# BetterBlizzFrames 1.4.7:
## Retail & Cata
### New stuff:
- Added Masque support for castbar icons.
### Tweaks:
- Misc: The "hide during arena" settings are no longer tied to the minimap setting.
### Bugfixes:
- Fix Interrupt Icon Size, x offset & y offset sliders (i forgor :x)
- Fix castbar spell names not being capped at max castbar width.

## Cata
### Tweak:
- OCD Tweak: Made it toggleable and improved icon zoom. Icon zoom is now optional (on by default). Toggle icon zoom on/off with right click.

## Retail
### Bugfix:
- Fix some aura stuff not scaling properly with Masque enabled for them

# BetterBlizzFrames 1.4.6f:
## Cata
### New Stuff:
- Combat Indicator: `Assume Pala Combat` setting. (Combat status while Guardian is out is bugged, crude workaround)

# BetterBlizzFrames 1.4.6e
## Cata
### New stuff:
- Pet ActionBar fix setting (blizz bug) in Misc section.
### Tweaks:
- More mini adjustments to OCD Tweaks. Yes I have a problem.

# BetterBlizzFrames 1.4.6d
## Cata
### Tweaks:
- Added Reputation XP Bar to OCD Tweaks & Darkmode

# BetterBlizzFrames 1.4.6c
## Cata
### Tweaks:
- Castbar hide border setting now also hides the "flash" border at end of a cast.
- Made sure absorb bar setting doesnt try to change frame level in combat to avoid lua error

# BetterBlizzFrames 1.4.6b
## Cata
### New stuff:
- Castbar hide text & border settings.

# BetterBlizzFrames 1.4.6
## Retail & Cata
### New stuff:
- Castbar Interrupt Icon setting in Castbars section.
### Bugfixes:
- Fix some castbar positioning issues with the "Buffs on Top: Castbar Reverse Movement" setting.

## Cata
### New stuff:
- Party Castbars: Hide borders setting
### Bugfixes:
- Fix castbar reverse movement with buffs on top
- Fixed some default castbar movement issues (No buff filtering enabled)
- Fix aura positioning when stacking upwards with buffs on top
- Make OCD setting skip actionbar stuff if bartender is enabled to avoid error
- 1 pixel adjustment to actionbar art in "OCD Tweaks" setting, true to its name.



1.4.5b:
- Cata
- Remove ToT adjustment cuz errors, need more testing


### BetterBlizzFrames 1.4.5

#### Retail & Cata:
- **Masque**: Split the single Aura category into Buffs & Debuffs.

#### Cata:
**New Features:**
- Added the **OCD Tweaks** setting for Cata.
- Added **Hide MultiGroupFrame** setting for the PlayerFrame.
- Properly updated **dark mode** for default action bars in Cata.

**Bugfixes & Tweaks:**
- Updated **Overshields** with more updates for better accuracy on damage taken.
- Fixed an issue where the **name background** would reappear when the hide setting was on.
- Fixed an issue where the **player name** could move out of position.
- Fixed **Arena Names** to rely on Details for spec names, because of the absence of the Blizzard function in Cata.
- Adjusted **Party Castbar borders** to account for height changes.

#### Retail:
**Bugfixes & Tweaks:**
- **Castbars** will no longer reset to white after being re-colored if **ClassicFrames** is on, allowing the classic castbars to maintain their intended appearance.
- The **Masque border on auras** falling under the "Other auras" category now scales correctly if the scale has been adjusted.

1.4.4:
Retail & Cata:
New stuff:
- Masque support for Player, Target & Focus Auras.
- Buffs & Debuffs: Increase Frame Strata setting.

Cata:
Bugfixes:
- Fixed Player Debuff filtering
- Fixed "Hide pet statusbar text"

Retail:
Bugfixes & Tweaks:
- Target & Focus names shortened a little bit to make it not overlap frame
- Fix layering issue with "Combo Points on TargetFrame" settings.


1.4.3:
Cata:
New stuff:
- Added scale sliders for Player, Target and Focus frames.
- Added "Name inside" option for bigger healthbars setting.

Bugfixes & Tweaks:
- Changed default TargetToT and FocusToT positions to be identical to default Cataclysm values (had retail values). Had to reset values because of this.
- Fixed darkmode not applying to focus tot
- Fixed hide aggro highlight setting to work with the multiple types of raid/party frames.

Retail:
- Shortened ToT name so it does not go outside of the frame texture.

Cataclysm 1.4.1e:
- Fixed logic with target/focus auras messing up with eachother after port from retail to cata.
- Fixed Name Bg setting on Player to only be the actual size of the name bg so color behind hp/mana doesnt get changed
- Fixed Player name to be above Leatrix Plus' version of Name Bg.
