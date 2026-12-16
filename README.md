# UserVault Liquidity Manager

[Open Liquidity Manager](https://uservault.fun/app#liquidity) · [Browse pools](https://uservault.fun/app#pools) · [User guide](https://uservault.fun/docs) · [Smart contracts](./contracts/)

UserVault Liquidity Manager lets you provide concentrated liquidity on **Uniswap v4**. Choose a price range, fund one or both sides of a pair, and decide how to collect fees, rebalance or exit the position.

This repository contains the Solidity smart contracts. The web app and Keeper service run separately.

## Open a position

1. Choose a network in Liquidity Manager and connect your wallet to the same network. Keep some of the network’s native token for gas.
2. Select both tokens and verify their addresses and the pool fee. You can also start from **Pools → Add liquidity** to fill in the pair and fee automatically.
3. Enter both amounts or deposit just one token for [one-sided liquidity](#one-sided-liquidity). Set the outer range with the sliders or **Min MC** and **Max MC**. MC stands for market capitalization. Actual boundaries depend on the pool’s tick spacing.
4. Choose **Concentration**, review slippage and enable any automation you want. Select **Create position** and review each wallet request. Token approvals alone do not open a position.
5. After the creation transaction confirms, find the position under **Positions** on the same network.

## Choose a distribution

| Mode | Concentration | How liquidity is placed | Lower and Upper |
| --- | --- | --- | --- |
| Pyramid | 1–99% | Each token has its own target allocation near the center. The rest goes into outer steps. | Set the central range and the usual rebalance thresholds, starting at 1% per side. |
| Linear | 100% | Each funded side has one band within the outer range. | Set rebalance thresholds independently of the outer range, starting at 0.01% per side. |

Suppose ETH trades at $2,000 and you have 1,000 USDC and 0.5 ETH available after fees. At 40% concentration, the pyramid targets 400 USDC and 0.2 ETH in the two steps closest to the opening price. At 100%, each token funds one continuous band.

![ETH/USDC with both tokens deposited. The pyramid has three blue steps below $2,000 and twelve green steps above it. Linear has one band on each side.](./docs/images/distributions.svg)

The dashed line marks the opening price. Height shows liquidity depth on the same scale in both charts. [Why equal dollar amounts can produce different heights](https://uservault.fun/docs#eth-usdc-depth).

## One-sided liquidity

You can open **Pyramid** and **Linear** positions with just one token. Select both tokens to identify the pool. Enter the amount you want to deposit and leave the other amount blank or at zero. The preview shows only the funded side.

- **Pyramid (1–99%)** distributes the deposited token across several steps. At 40% concentration, 1,000 USDC after fees targets 400 USDC in the nearest step and 600 USDC across the outer steps.
- **Linear (100%)** puts the same 1,000 USDC into one band. Move the outer boundary on the funded side to change its width. **Lower** and **Upper** set the rebalance triggers.

For ETH/USDC at $2,000 per ETH, the token you deposit determines which side is funded.

![USDC only funds the lower side of the ETH price in both modes. ETH only funds the upper side. The other side stays empty at opening.](./docs/images/one-sided.svg)

| Deposit after fees | Funded range in this example | As the price moves through the range |
| --- | --- | --- |
| 1,000 USDC only | $500 to $2,000 | As ETH falls, USDC gradually converts to ETH. |
| 0.5 ETH only | $2,000 to $8,000 | As ETH rises, ETH gradually converts to USDC. |

These charts illustrate the ranges before tick rounding. A one-sided deposit can become a mix of both tokens. While the pool price stays outside the funded range, the position earns no trading fees.

[Try the one-sided examples](https://uservault.fun/docs#one-sided) · [How single-sided liquidity works on Uniswap](https://support.uniswap.org/hc/en-us/articles/20902968738317-What-is-single-sided-liquidity)

## Manage and automate

Use **Edit automation** to choose which actions the Keeper can submit. The on-chain Reviewer checks the applicable conditions.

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

The [v1.1 contracts](./contracts/liquidity-manager-v1.1/) use the `Pyramid` prefix for both distribution modes.

| Component | Responsibility |
| --- | --- |
| `PyramidPosition.sol` | Position balances, owner actions and automation settings |
| [PyramidAuthority.sol](./contracts/liquidity-manager-v1.1/PyramidAuthority.sol) | Keeper authorization, pausing automation and execution limits |
| [PyramidReviewer.sol](./contracts/liquidity-manager-v1.1/PyramidReviewer.sol) | On-chain checks for pricing, triggers and exits |
| [PyramidFeeReserve.sol](./contracts/liquidity-manager-v1.1/PyramidFeeReserve.sol) | Accounting and conversion of protocol fees |

## Risks and disclaimer

UserVault provides software and information. It does not provide financial or investment advice or promise earnings. A position can earn fees and still lose value. Price changes, slippage, failed transactions and smart contract failures can cause a partial or total loss of funds.

You are responsible for your decisions and automation settings. UserVault is provided “as is” without warranties. To the extent permitted by applicable law, UserVault and its contributors are not liable for losses arising from your use of the protocol.

[Full disclaimer](https://uservault.fun/docs#disclaimer) · [Uniswap’s guide to liquidity risks](https://support.uniswap.org/hc/en-us/articles/37113550065549-What-are-the-risks-when-providing-liquidity)
