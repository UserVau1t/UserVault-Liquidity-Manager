# UserVault Liquidity Manager

[Open Liquidity Manager](https://uservault.fun/app#liquidity) · [Browse pools](https://uservault.fun/app#pools) · [User guide](https://uservault.fun/docs) · [Smart contracts](./contracts/)

UserVault Liquidity Manager lets you provide concentrated liquidity on **Uniswap v4**. Choose a price range, fund one or both sides of a pair, and decide how to collect fees, rebalance or exit the position.

This repository contains the Solidity smart contracts. The web app and Keeper service run separately.

## Open a position

1. Choose a network in Liquidity Manager and connect your wallet to the same network. Keep some of the network’s native token for gas.
2. Select both tokens or start from [Pools](#pools). Verify both token addresses and use [Review pools](#review-pools) to check the pair and fee.
3. Enter both amounts or deposit just one token for [one-sided liquidity](#one-sided-liquidity). Under **Strategy**, choose **Dynamic Curve** or **Dynamic Spot**.
4. Set the outer range with the round handles or **Min MC** and **Max MC**. MC stands for market capitalization. Drag the vertical markers to set the inner thresholds. With **Dynamic Curve**, also set **Concentration**.
5. Check the chart, slippage and automation settings. Select **Create position** and review each wallet request. Token approvals alone do not open a position.
6. After the creation transaction confirms, find the position under **Positions** on the same network.

## Pools

Open [Pools](https://uservault.fun/app#pools) on your network and search by token, pair or address. You can buy a token and add liquidity from the same row.

- **Swap** opens with both tokens selected. Check that **Buy** shows the token you want. Use the arrow to reverse the pair if needed, enter the amount and review the quote before confirming in your wallet. The app compares available routes, so the swap may use a different pool.
- **Add liquidity** opens the position form with the pair and, when available, the fixed fee filled in. If you already hold the tokens, you can skip the swap. Check the fee, enter your deposit, choose a strategy and range, then select **Create position**.

If your pair and fee match an existing pool, you open a new **position** in that pool. Liquidity Manager creates a **new pool** only for a new pair or a fee that is new to that pair.

For example, suppose ETH/USDG has a 0.30% pool. Keeping 0.30% opens a position there. Changing the fee to 0.31% creates a pool only if ETH/USDG has no 0.31% pool yet.

## Review pools

**Pools** shows a selection of pools. If a pair is missing, open [Liquidity Manager](https://uservault.fun/app#liquidity) and select any supported token by name or contract address.

1. Choose the **Second token** and click **Review pools**. The list includes Uniswap v2, v3 and v4 pools containing that token on your network, sorted by 24-hour trading volume. Scroll to see more.
2. Look for both tokens in either order. Check the **v4** label and the **fee (%)** under the pair name, then compare **TVL** (total value locked) and volume. A ⚡ marks a dynamic fee that can change.
3. The list is for reference only. Enter your chosen fee in **Pool fee (%)**. For a new pool, the preview says **“The pool will be initialized with this position.”** [Check the starting price](https://uservault.fun/docs#pool-price-check) before signing.

[Using the Pools tab](https://uservault.fun/docs#pools) · [Checking a pair and fee](https://uservault.fun/docs#check-pool-fee)

## Choose a distribution

**Dynamic Curve** lets you decide how much of each token to place near the opening price. **Dynamic Spot** puts each funded side in one continuous band. [Compare the two strategies on the same chart](https://uservault.fun/docs#liquidity-manager).

| Setting | Dynamic Curve | Dynamic Spot |
| --- | --- | --- |
| Liquidity depth | Changes from step to step. | Stays constant within each band. The two sides can have different depths. |
| Concentration | Set a target of 1–99% for the nearest step of each token. The rest goes into outer steps. | No concentration field. Each side has one band with no outer steps. |
| Inner markers | Set the central zone and the inner rebalance thresholds. Each marker must be at least 1% from the center and inside the outer range. | Set only the inner rebalance thresholds, starting at 0.01% per side. Moving them leaves the funded range unchanged. |

### Same deposit, two strategies

Suppose ETH trades at $2,000. You choose a range from $500 to $8,000 and have 1,000 USDC and 0.5 ETH available after fees.

- **Dynamic Curve** with 40% concentration and inner markers at −25% and +25% targets 400 USDC from $1,500 to $2,000 and 0.2 ETH from $2,000 to $2,500. The remaining 600 USDC and 0.3 ETH fund the outer steps.
- **Dynamic Spot** places 1,000 USDC across the band from $500 to $2,000 and 0.5 ETH across the band from $2,000 to $8,000.

![ETH/USDC at $2,000. Dynamic Curve has three blue steps below the opening price and twelve green steps above it. Dynamic Spot has one band on each side.](./docs/images/distributions.svg)

The dashed line marks the opening price. Bar height shows liquidity depth on the same scale in both charts. The pool’s tick spacing can shift the actual boundaries. [Why equal dollar amounts can produce different heights](https://uservault.fun/docs#eth-usdc-depth).

## One-sided liquidity

Both strategies support a deposit of just one token. Select both tokens to identify the pool, then enter one amount and leave the other blank or at zero. The preview shows only the funded side.

- **Dynamic Curve** at 40% concentration targets 400 USDC of a 1,000 USDC deposit in the nearest step and spreads the remaining 600 USDC across outer steps.
- **Dynamic Spot** puts the same 1,000 USDC into one band. Move the outer boundary on the funded side to change its width.

For ETH/USDC at $2,000 per ETH, the token you deposit determines which side is funded.

![USDC only funds the lower side of the ETH price in both modes. ETH only funds the upper side. The other side stays empty at opening.](./docs/images/one-sided.svg)

| Deposit after fees | Funded range in this example | As the price moves through the range |
| --- | --- | --- |
| 1,000 USDC only | $500 to $2,000 | As ETH falls, USDC gradually converts to ETH. |
| 0.5 ETH only | $2,000 to $8,000 | As ETH rises, ETH gradually converts to USDC. |

These charts illustrate the ranges before tick rounding. A one-sided deposit can become a mix of both tokens. While the pool price stays outside the funded range, the position earns no trading fees.

[Try the one-sided examples](https://uservault.fun/docs#one-sided) · [How single-sided liquidity works on Uniswap](https://support.uniswap.org/hc/en-us/articles/20902968738317-What-is-single-sided-liquidity)

## Manage and automate

Both strategies support automation. Use **Edit automation** to choose which actions the Keeper can submit. The on-chain Reviewer checks the applicable conditions.

- **Auto-claim and Auto-reinvest** let you split earned fees between your wallet and the position. Reinvestment keeps the same center and returns any unused portion to your wallet. The minimum [fee threshold](https://uservault.fun/docs#automation) is $10 after gas and service fees.
- **Auto-rebalance** rebuilds the range using the available token balances. It does not force a swap to equalize the two sides. Paying fees or gas can still require a conversion.
- **Stop Loss and Take Profit** use the position’s USD value, including accrued fees. The Keeper [checks again](https://uservault.fun/docs#protection) at least 30 seconds after detecting a trigger. If the condition still holds, it can submit a full withdrawal. Execution and the final payout are not guaranteed.

You can add liquidity, claim fees or withdraw from **Positions**. A partial withdrawal also pays out **all unclaimed trading fees**. Choose **100%** to close the position. The owner can withdraw directly through the position contract even when automation is paused.

## Protocol fees

| Action | Fee |
| --- | ---: |
| Open a position | $0.20 |
| Add liquidity to an existing position | None |
| Claim manually | 1% of trading fees claimed |
| Auto-claim or Auto-reinvest | 1% of each share, charged once |
| Rebalance within the same pool | $0.30 |
| Withdraw partially or fully, including automated exits | $0.20 + 1% of unclaimed trading fees |
| Change the pool fee tier by closing and reopening | $0.40 + 1% of unclaimed trading fees at closing |

The 1% fee applies only to trading fees earned. It excludes deposits and gains from token price changes. Fixed fees are collected in the selected network’s designated stablecoin.

Network gas and swap costs are separate. Keeper gas reimbursement for rebalances and protective exits can come from position funds if earned fees fall short. Earlier positions retain their original contract terms. [Fee details and examples](https://uservault.fun/docs#fees).

## Contract guide

The [v1.1 contracts](./contracts/liquidity-manager-v1.1/) use the `Pyramid` prefix for both strategies. In the contract’s range settings, `nearPct` values from 1 to 99 select Dynamic Curve. A value of 100 selects Dynamic Spot.

| Component | Responsibility |
| --- | --- |
| `PyramidPosition.sol` | Position balances, owner actions and automation settings |
| [PyramidAuthority.sol](./contracts/liquidity-manager-v1.1/PyramidAuthority.sol) | Keeper authorization, pausing automation and execution limits |
| [PyramidReviewer.sol](./contracts/liquidity-manager-v1.1/PyramidReviewer.sol) | On-chain checks for pricing, triggers and exits |
| [PyramidFeeReserve.sol](./contracts/liquidity-manager-v1.1/PyramidFeeReserve.sol) | Accounting and conversion of protocol fees |

## Risks and disclaimer

UserVault is neither a financial platform nor a financial intermediary. It does not provide financial services.

UserVault provides software and information. It does not provide financial or investment advice or promise earnings. A position can earn fees and still lose value. Price changes, slippage, failed transactions and smart contract failures can cause a partial or total loss of funds.

You are responsible for your decisions and automation settings. UserVault is provided “as is” without warranties. To the extent permitted by applicable law, UserVault and its contributors are not liable for losses arising from your use of the protocol.

[Full disclaimer](https://uservault.fun/docs#disclaimer) · [Uniswap’s guide to liquidity risks](https://support.uniswap.org/hc/en-us/articles/37113550065549-What-are-the-risks-when-providing-liquidity)
