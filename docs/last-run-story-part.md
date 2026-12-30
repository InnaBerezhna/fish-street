# The last run of the balance model

Rule set for the main tables: story. Seeds for each table: full.
## 1. The first minutes, and the rise from the first day to the last

Rule set: story. 600 seeds for each row. "First-time" is the bot that does the obvious thing and knows no weak point.

| Player | First terrier down at the first try | First fight won | First hound beaten | Months with no death | First death (median) | Mornings a month | Length of a month | Got out |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| first-time, skill 0.15 | 60% | 100% | 100% | 17% | minute 27 | 7.3 | 58 min | 71% |
| first-time, skill 0.3 | 66% | 100% | 100% | 20% | minute 25 | 6.8 | 57 min | 82% |
| first-time, skill 0.5 | 74% | 100% | 100% | 29% | minute 26 | 5.7 | 50 min | 89% |
| fighter, skill 0.6 | 100% | 100% | 100% | 91% | minute 27 | 4.1 | 44 min | 100% |
| fighter, skill 0.9 | 100% | 100% | 100% | 95% | minute 28 | 4.0 | 44 min | 100% |

The chance that one morning ends in a death, day by day, and the day of the first death:

| Player | Day 1 dies | Day 2 dies | Day 3 dies | Last day dies | First death on day 1 | on day 2 | on day 3 | on the last day |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| first-time, skill 0.15 | 36% | 70% | 48% | 44% | 32% | 37% | 11% | 3% |
| first-time, skill 0.3 | 32% | 65% | 36% | 34% | 31% | 40% | 7% | 2% |
| first-time, skill 0.5 | 21% | 45% | 25% | 33% | 21% | 37% | 8% | 5% |
| fighter, skill 0.6 | 2% | 6% | 3% | 0% | 2% | 6% | 2% | 0% |
| fighter, skill 0.9 | 1% | 2% | 1% | 0% | 1% | 2% | 1% | 0% |

Where the deaths of "first-time, skill 0.3" happen:

| Where | Share of its deaths | Deaths a month |
| --- | --- | --- |
| day 2 the way in | 17% | 0.53 |
| day 4 the road | 14% | 0.43 |
| day 2 the leader | 13% | 0.41 |
| day 2 the way home to G | 10% | 0.32 |
| day 2 a step of light | 10% | 0.30 |
| day 3 the way home to G | 10% | 0.30 |
| day 1 the leader | 7% | 0.23 |
| day 1 a step of light | 6% | 0.17 |

Where the deaths of "fighter, skill 0.6" happen:

| Where | Share of its deaths | Deaths a month |
| --- | --- | --- |
| day 2 a step of light | 59% | 0.06 |
| day 3 a step of light | 25% | 0.03 |
| day 1 a step of light | 16% | 0.02 |

