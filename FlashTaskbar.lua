local frame = CreateFrame("Frame")
frame:RegisterEvent("UNIT_SPELLCAST_START")
frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
frame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
frame:RegisterEvent("UNIT_SPELLCAST_FAILED")

local isCrafting = false
local finishTimer = nil

local function DoFlash()
    FlashClientIcon()
    isCrafting = false
    finishTimer = nil
end

frame:SetScript("OnEvent", function(self, event, unit, castGUID, spellID)
    if unit ~= "player" then return end

    if event == "UNIT_SPELLCAST_START" then
        -- New cast started. Cancel any pending flash.
        if finishTimer then
            finishTimer:Cancel()
            finishTimer = nil
        end
        
        -- Determine if this cast is a trade skill operation.
        -- We check if the Profession windows are open.
        -- TradeSkillFrame is for most professions (Blacksmithing, Alchemy, etc.)
        -- CraftFrame is for Enchanting and some versions of Create functionality.
        local isTradeOpen = (TradeSkillFrame and TradeSkillFrame:IsVisible()) 
                         or (CraftFrame and CraftFrame:IsVisible())
        
        if isTradeOpen then
            isCrafting = true
        else
            -- If we start casting something else (like Hearthstone/Mount) while the window is closed,
            -- we are not in a crafting session.
            isCrafting = false
        end

    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if isCrafting then
            -- A crafting action succeeded.
            -- Wait a moment to see if another one starts (queue processing).
            if finishTimer then finishTimer:Cancel() end
            -- 2 seconds should be enough to cover the gap between crafts in a queue.
            finishTimer = C_Timer.NewTimer(2.0, DoFlash)
        end

    elseif event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_FAILED" then
        if isCrafting then
            -- Logic: If a craft fails, the queue usually stops. 
            -- So we probably want to notify.
            if finishTimer then finishTimer:Cancel() end
            finishTimer = C_Timer.NewTimer(1.0, DoFlash)
        end
    end
end)
