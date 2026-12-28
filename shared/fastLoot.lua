local fastLootFrame
local lastLoot = 0

local function OnLootReady(_, _, autoLoot)
    if not autoLoot then return end
    local now = GetTime()
    if now - lastLoot < 0.25 then return end
    lastLoot = now
    for i = GetNumLootItems(), 1, -1 do
        LootSlot(i)
    end
end

function BBF.FastLoot()
    if BetterBlizzFramesDB.fastLoot then
        if not fastLootFrame then
            fastLootFrame = CreateFrame("Frame")
            fastLootFrame:SetScript("OnEvent", OnLootReady)
        end
        fastLootFrame:RegisterEvent("LOOT_READY")
    elseif fastLootFrame then
        fastLootFrame:UnregisterAllEvents()
    end
end
