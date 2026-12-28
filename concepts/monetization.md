---
tags: [concept, business]
---
# Monetization

Money follows fun. Players pay in games they already want to come back to, so fix [retention](analytics-and-kpis.md) first.

## Which product to use
| Product | Use it for | Key call |
|---|---|---|
| **Pass** | bought once, kept forever (VIP, double coins) | `UserOwnsGamePassAsync`, `PromptGamePassPurchase` |
| **Developer product** | bought many times (coins, revives) | `PromptProductPurchase`, granted in `ProcessReceipt` |
| **Subscription** | a benefit every month | `GetUserSubscriptionStatusAsync` |
| **Private server** | playing with friends only | `PromptVIPServerPurchase` |
| **Rewarded video ad** | players who do not pay | ads eligibility needed |

You keep 70% of a normal sale. A subscription starts at 49 Robux (70% to you), or is priced in real money, where you get 70% the first month and 100% after it.

## Granting a developer product safely
```lua
-- one server script only, set once
MarketplaceService.ProcessReceipt = function(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- Roblox will ask again
	end
	local saved = grantAndSave(player, receipt.ProductId, receipt.PurchaseId)
	return saved and Enum.ProductPurchaseDecision.PurchaseGranted
		or Enum.ProductPurchaseDecision.NotProcessedYet
end
```
- `grantAndSave` must store the `PurchaseId` next to the player's data, so a repeated receipt is not granted twice. See [data stores](data-stores.md).
- Never grant from `PromptProductPurchaseFinished`. It only says a window closed.
- Never let the client say "I bought it". See [security](security.md).

## Prices
- **Never write a price in the UI by hand.** Read it with `GetProductInfoAsync` on the client. Regional pricing (30 to 100% of the default) and price tests show different prices to different players.
- Start several product lookups at once with `task.spawn`. The engine joins them into fewer requests.
- Price optimization needs about 60,000 transactions in 30 days. Small games do not get it.
- If items can be traded, use `GetUsersPriceLevelsAsync` to stop people from buying cheap in one region to resell in another.

## A shop people like
- Put offers where the need appears: a revive on death, a bigger bag when the bag is full.
- Have a cheap starter pack, a middle and a high price. The top 15% of payers bring about half of the income.
- One window at a time. Never stack popups.
- Sell time, looks and convenience before power.
- `RankProductsAsync` and `RecommendTopProductsAsync` can sort the shop per player. Load once at join, because the limit is strict.
- Roblox also shows its own Shop with your listed products. Hide it with `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.ExperienceShop, false)`.

## Random items (eggs, crates, wheels)
This also covers gems bought with Robux and then spent on a spin.
- Show **every** outcome and its real chance **before** purchase. The chances must add up to 100%.
- A detail button must have a word such as "Info". The icon alone is not enough.
- Luck boosts must show the new real chances while active.
- Call `PolicyService:GetPolicyInfoForPlayerAsync`. If `ArePaidRandomItemsRestricted` is true, that player needs a non-random or free way.

## Other income
- **Creator Rewards:** 5 Robux a day for each Active Spender ($9.99 or more in 60 days) who plays 10 or more minutes, when your game is one of the first three they open that day. Also 35% of the first $100 spent by new or returning users you brought.
- **Immersive ads:** public game, owner 13 or older with ID check and 2-factor login, approved questionnaire, 2,000 unique visitors a month.
- **DevEx:** 30,000 earned Robux minimum, age 13 or older, once a month, $0.0038 per Robux at the standard rate.

Rates change. Check the docs before you plan with them.

## Connects to
- [Virtual economy](virtual-economy.md), [Season pass](season-pass.md), [Analytics and KPIs](analytics-and-kpis.md), [Experiments and configs](experiments-and-configs.md), [LiveOps](liveops.md), [Data stores](data-stores.md)

## Sources
- [Roblox staff sessions](../sources/roblox-staff-sessions.md), [Developer stories](../sources/developer-stories.md), [Scripting videos](../sources/brawldev-advanced.md)
- [Developer products](https://create.roblox.com/docs/production/monetization/developer-products), [Paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items), [Managed pricing](https://create.roblox.com/docs/production/monetization/managed-pricing), [Creator Rewards](https://create.roblox.com/docs/creator-rewards)
