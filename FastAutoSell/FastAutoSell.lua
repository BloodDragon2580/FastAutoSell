local L = LibStub("AceLocale-3.0"):GetLocale("FastAutoSell", false)

local function SellGrayItems()
    local totalPrice = 0

    -- MERCHANT_SHOW fires when a merchant is opened.
    -- Only sell poor-quality (gray) items that have a vendor value.
    for bag = 0, NUM_BAG_SLOTS do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local item = C_Container.GetContainerItemInfo(bag, slot)

            if item and item.quality == 0 and not item.isLocked and not item.hasNoValue then
                local itemReference = item.hyperlink or item.itemID
                if itemReference then
                    -- GetItemInfo was removed in retail 12.1.5; use the C_Item API.
                    -- Item details can be unavailable until cached; skip those safely.
                    local _, _, _, _, _, _, _, _, _, _, sellPrice = C_Item.GetItemInfo(itemReference)

                    if sellPrice and sellPrice > 0 then
                        C_Container.UseContainerItem(bag, slot)
                        totalPrice = totalPrice + sellPrice * (item.stackCount or 1)
                    end
                end
            end
        end
    end

    if totalPrice > 0 then
        -- GetCoinTextureString was removed in retail 12.1.5.
        DEFAULT_CHAT_FRAME:AddMessage(
            L["FastAutoSell"] .. C_CurrencyInfo.GetCoinTextureString(totalPrice) .. "|r"
        )
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("MERCHANT_SHOW")
frame:SetScript("OnEvent", SellGrayItems)
