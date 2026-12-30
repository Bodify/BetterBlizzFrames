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