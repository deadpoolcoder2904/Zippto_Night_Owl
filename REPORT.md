# Zippto Night Owl: keep, change or stop?

## Recommendation: change it
1. Stop free night delivery and charge everyone ₹25.
2. Test 2 night stores (instead of 4) in Hyderabad and Gurugram, and 3 in Mumbai. Keep 4 in Bengaluru.
3. Review after 8 weeks. Stop night delivery in any city that still loses money.

## Why
- **The CFO is right about today.** A night order loses ₹21.52; a day order earns ₹97.17 (day has no store cost charged to it).
- **The loss comes from fixed store cost and free delivery.** Before the night store cost, a night order earns ₹62.0 with the ₹25 fee and ₹37.3 without it.
- **Free delivery fades.** The lift is 14.85% over 8 weeks, but it fell from about 36% in week 1 to about 0% in week 8.
- **Free delivery costs margin.** Night margin per assigned user, before store cost, is ₹27.82 with it and ₹40.30 without.
- **Growth has a point.** 85.72% of night customers ordered at night at least twice, and weekly day orders did not visibly fall after launch.

## Stores needed to break even
With paid delivery, a store needs about 37 night orders a night. Bengaluru has about 42, Mumbai 37, Hyderabad and Gurugram 22.

## Answers
| # | Question | Answer |
|---|---|---|
| 1 | Delivered orders, 16 weeks | 316,981 |
| 2 | Net GMV since launch (₹), ranked | Bengaluru 3,21,23,772; Mumbai 2,91,64,027; Gurugram 1,70,17,373; Hyderabad 1,68,15,853 |
| 3 | Night share of orders | 16.89% |
| 4 | AOV night / day | ₹475.08 / ₹575.30 |
| 5 | On-time night / day | 80.31% / 66.58% |
| 6 | Contribution margin per order night / day | -₹21.52 / ₹97.17 |
| 7 | Most negative night margin | Hyderabad (-₹52.14) |
| 8 | Night repeat rate | 85.72% |
| 9 | Refund rate night / day | 2.719% / 1.810% |
| 10 | Duplicate rows removed | 3,702 |
| 11 | Raw rows in UTC | 1,02,224 |
| 12 | Night orders per user, free / control, lift | 0.7467 / 0.6501, +14.85% (bootstrap 95% interval about 10% to 20%) |

Queries: [sql/02_answers.sql](sql/02_answers.sql), labelled Q1 to Q12.

## Cleaning rules
- Timestamps ending in Z (legacy POS) are UTC and were shifted by +5:30.
- One row kept per order_id; repeated rows matched after cleaning city and time.
- Test orders removed; city spellings mapped to four names.
- Only DELIVERED orders counted. Refunds are linked to the original order, so they follow its date and day/night label.

## Assumptions and limits
- Margin follows the cost sheet: 22% of (GMV - discount) + delivery fee, minus rider and packaging cost. Night store cost covers 16 stores for 56 nights.
- **Refunds are not deducted from margin.** If the full refund is deducted, margin is -₹34.44 (night) and ₹86.76 (day), and the paid-delivery plan may still lose money.
- The store reduction is untested. Hyderabad and Gurugram must keep roughly 87% of night orders with 2 stores to break even.
- The paid-delivery figures are estimates scaled from the control group.
- Night discounts (NIGHT15) were not tested separately and are worth an experiment.
