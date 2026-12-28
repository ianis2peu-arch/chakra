---
tags: [design, monetization]
---
# Virtual economy

Balance is the relation between **sources** (where currency enters) and **sinks** (where it leaves). When sources outrun sinks, nobody needs to earn or buy anything.

## Estimate with expected value

EV of one attempt = sum of (value × probability).

The docs use a fishing game: catfish 10G at 70%, trout 20G at 20%, salmon 30G at 10%.
EV = 7 + 4 + 3 = **14G per cast**. At 1,000 casts a day that is 14,000G.

Adding a 1,000G golden fish at 0.1% adds 1G per cast, which looks harmless. The real danger is that the event also makes people fish far more. Estimate both the new EV *and* the new number of attempts.

> The docs page writes the salmon line as "30 Gold x 30% = 3G". The table above it and the result both say 10%, so 30% is a typo there.

## Sinks

- Limited cosmetics
- Event steps that consume currency earned earlier
- An event shop with small temporary benefits
- **Safest of all: a separate event currency that only works in the event shop.** The main economy is never touched.

## Resets as a sink

Calamity sells a skill tree reset for ¥100,000 and a stat reset for ¥250,000 of game money. It is a strong sink, because players always want to try something new. Keep the first one cheap, or beginners pay for a mistake they could not see. See [character builds](character-builds.md).

## Track from day one

Who buys what, which actions create currency, earned against purchased amounts, what gets used and when. Roblox has economy events for this, see [analytics and KPIs](analytics-and-kpis.md).

## Exploit angle

Any remote that touches currency needs full validation. NaN, negative and huge numbers are the classic attacks. See [security](security.md).

## Sources

- [Calamity player videos](../sources/calamity-videos.md)
- [Balance virtual economies (docs)](https://create.roblox.com/docs/production/game-design/balance-virtual-economies)
