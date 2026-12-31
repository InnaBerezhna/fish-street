# Balance: what to change and why

This model knows the whole month but not the fight of 2026-12-31: no free running, no kept moves, no dodge, no guard, no leap and no howl, and no hams or gates of 12 and 22. For one fight with today's rules, `game/rules/budget.gd` works out the leader from the most a party can do in a round, `game/rules/players.gd` plays it on paper as a careless, a new and a practised player, and `game/rules/selftest.gd` holds the bounds.

**In the jam, do this.** Play the default rules (`story`) and count three things in the first playtests: how often a new player's day 1 morning ends in a death (the model says 32% on its own street and 21 to 41% with the town's ways, see "The model and the deal"; the target is 10 to 25%), how many months a skilled player finishes without dying (the model says about 68% to 87%, the target is half or less), and whether the last player to fail did so at a leader or on the way. If a skilled player never dies, try change 2 first (finds worth 1, 3 and 5, marked wall 10, shutter 8): added to `story` alone it moved skilled months with no death from 68% to 61% and from 87% to 80%, and deaths at a leader from 49% to 69%. It costs a little for a player who reads the mark (94% get out before, 87% after), and it changes numbers the story names, so the owner decides. If instead new players die too often on day 1, try change 3 (fewer dogs on the first day): day 1 deaths go from 32% to 21%. The deal counts dogs by place and not by street, so in the town this means moving one of the home dogs off the quick way. Neither one makes a skilled player die often.

For the person building the jam game. Every number here comes from a model that plays whole months with scripted players. No person has played any of it. The scripted players choose better than a person does, so every "gets out" figure is a ceiling. The model cannot say whether a jump or a fight is fun.

## Rulings, 30 December

| Rule set | What it is | Status |
|---|---|---|
| `story` | The notes plus change 1 below: a jump from the street is worth 1 plus Hit and knocks nothing over. [ASSUMPTION] "A hit is the height you fell from." | The default. The town's deal uses its numbers. |
| `tuned` | `notes` plus all four changes below. | A named alternative to play at the jam. |
| `lab` | The fight test build's rules. | For comparison. |

Changes 2 (finds worth 1, 3, 5) and 4 (the road leader at 30 or 44) are not in the default: the story names those numbers itself, and a model nobody has played does not overrule it. Change 3 (dogs on each day's street) stays in `tuned`, to be compared at the jam with the deal's gentle first valley and its added dog a day, which this model does not have.

**Watch at the jam:** with change 1 alone, the first day is harder for a new player: 32% of day 1 mornings end in a death against a target of 25% at most.

## The dogs' ramp, after the first playtest

`day_scale` is now [1.0, 1.15, 1.3, 1.45] in `notes`, `story` and `tuned`, the same as in the town's deal. The common dogs' numbers are multiplied by it on day 1, 2, 3 and the last day and rounded:

| Kind | Day 1 | Day 2 | Day 3 | Last day |
|---|---|---|---|---|
| Terrier | 4 | 5 | 5 | 6 |
| Whippet | does not come | 6 | 6 | 6 |
| Hound | 8 | 9 | 10 | 12 |
| Bulldog | does not come | does not come | 13 | 15 |

The whippet stays a 6 (`steady`), because the story's whippet on the third day is a 6. Leaders do not grow by it. `lab` stays flat: it had no ramp.

The model has streets and no gates. In the town a gate opens one part of the town a day, and a ham costs a step of light that the model does not spend.

**What the ramp does in the model.** Under `story` a new player's day 2 mornings end in a death 69% of the time, against 65% before and a target of 65% at most. Day 3 goes from 36% to 39%. Skilled players barely notice: months with no death go from 68% to 66% and from 87% to 86%. Only the table under "Targets" was run again with the ramp. Every other figure on this page is from before it.

## What the story's own rules already answer

None of the four open problems below. Two story rules were missing from the model and are now in every rule set: the grey cat takes Tux over the gap to the kitten's hole without a fight, and a death you choose teaches nothing. They left the `notes` and `tuned` targets as they were. The rest was already there: two nights for a cat's gift, the tomcat's weight of 6 on a gate, both cats beside Tux on the road, only the cat with two nights walking out, a loud fight moving the sun and a blank death greying a heart. The loud fight costs a fighter nothing because fights end before the third round. The first fight still cannot be lost, a fighter still rarely dies, reading the mark is still worth little, and the cats still do not decide who gets out. One reading was not modelled: if "you lift the shutter with him" means the tomcat's weight adds to Tux's Push on the last day, that would be a change, since the end note says only Tux's own Push counts there.

## The model and the deal

The model does not walk the town. It plays the gentle start as a set piece (two terriers and a hound), then one street a day with 2, 3 and 4 dogs on the way in (`tuned`: 1, 3 and 5), and its bot meets all of them. The town's deal (`levels/deal.gd`; the town note's ruling 11 sets the counts) puts 2, 3 and 4 dogs and 1, 2 and 3 roof troubles in each of the four places on the three played days (5 dogs and 4 troubles on the last day; the home place keeps its three gentle dogs on day 1), and lets the cat choose a way. Leader numbers and the size of the pack are the same in both.

The town note's ruling 11 (two dogs a valley on day 1) exists because the deal before it, with 3, 4 and 5 dogs in a place, put 3.3, 4.8 and 5.6 dogs on the quickest ground way, and a model with 3, 5 and 6 dogs on its street killed a new player on 41% of day 1 mornings against a target of 10 to 25%. With that ruling the figures over 100 seeds, from the deal with two dogs a valley on day 1, are 3.0, 4.2 and 5.3 (the deal's own page measures 2.9, 4.3 and 5.3 over 500 seeds). The model was run again with 3, 4 and 5 dogs (600 seeds):

| New player, unless said | `story` as modelled | `story`, deal's ways | `tuned` as modelled | `tuned`, deal's ways |
|---|---|---|---|---|
| Day 1 mornings that end in death | 32% | 41% | 21% | 41% |
| Day 2 | 65% | 74% | 62% | 74% |
| Day 3 | 36% | 46% | 47% | 45% |
| Minutes for a month | 57 | 63 | 57 | 63 |
| Skill 0.9, months with no death | 87% | 88% | 75% | 77% |

**The ruling did not do what it was meant to do in this run.** Day 1 is still 41%, because the quickest way still meets three dogs. Days 2 and 3 came down only a little from the 79% and 51% of the deal before it. Nothing about skilled players moved by more than two points from the model as it was: they still rarely die.

**The 41% is probably too high, and was before.** Two of the three dogs on the day 1 way are fixed gentle dogs at home, a walking terrier and a sleeping hound, and the model has already dealt with them in its gentle start, so it counts them twice. With 1 dog on the day 1 street day 1 is 21%, inside the target. With 2 (the home dogs met again, the sleeping hound passed without a fight) it is 32%, and with all 3 fought it is 41%. Which of these a new player does is the thing to watch in the first playtests. Days 2 and 3 use the full count. "On the way" means within 3 tiles of a dog's round, not that the dog sees the cat. From day 2 one dog also watches the quick way home, which the model does not have.

Change 3 cannot be passed to the deal as it is, because the deal counts dogs per place and not per street. Change 4 can (`last_leader`, `last_leader_marked`).

## The five findings

1. **As the notes are written, a skilled player almost never dies.** 73% of months at skill 0.6 and 91% at skill 0.9 have no death. Only 3% of their deaths are at a leader. Everyone gets out.
2. **The cause is the jump from the street.** It counts 3, plus Hit. With a Hit of 1 it puts common dogs on their backs from the ground, and a dog on its back loses its turn.
3. **Four changes make most deaths a matter of fit.** 76% of a skilled player's deaths are then at a leader, and builds differ from seed to seed.
4. **A player who fights everything still hardly ever dies** (87% to 95% of months without a death), under every number tried short of one heart. This needs a rule, and it is not solved.
5. **The cats do not change who gets out.** Almost no seed lets one cat's plan through and stops the others. This also needs a rule.

## The changes (change 1 is in `story`; all four are in `tuned`)

Ranked by how much the targets move when each one is taken out of the set again.

| # | Change, as one sentence | Before | After | What it moves | What the player does differently |
|---|---|---|---|---|---|
| 1 | A jump that starts in the street is worth 1, plus Hit, and never knocks a dog over. | 3, and it knocks over | 1, and it does not | Deaths at a leader 35% to 76%. Unread mark 97% to 80%. No death at skill 0.9: 88% to 75%. | Climbs before attacking. On the ground uses Claw, Bat or Yowl for the weak point. |
| 2 | Finds are worth 1, 3 and 5, so the wall and the shutter need a whole row of three. | 1, 4, 7. Marked wall 11, shutter 9 | 1, 3, 5. Marked wall 10, shutter 8 | Deaths at a leader 57% to 76%. Unread mark 91% to 80%. No death at skill 0.9: 84% to 75%. | Commits to one mark and pays three steps of light for it. |
| 3 | The first day's street has one dog and the third day's has five. | 2, 3, 4 dogs | 1, 3, 5 dogs | New player: day 1 deaths 32% to 21%, day 3 39% to 47%. Both now pass. | Learns on one dog. The third day asks for a plan. |
| 4 | The leader on the road wears 30, or 44 when the road is marked. | 20, or 24 | 30, or 44 | Deaths at a leader 69% to 76%. Unread mark 86% to 80%. No target changes from fail to pass. | Cannot count on the road without Hit. Builds Hit, or builds for another way. |

The notes to update if these are taken: the fight (a Pounce from the street), the build (rules 9, 17, 18 and 20) and the dogs (the last leader, and the dogs on each day's street).

Change 2 has a price. Without it, reading the mark passes its target (92%) and the set passes 9 of 16, but the skilled and unread targets move well back (84%, 91%). Change 4 is the smallest and can be dropped. Without it new players get out in 81% of months rather than 74%. A leader of 44, or 60 marked, was tried: it moved the targets about 4 points further and cut new players to 60%.

## Targets, before and after (600 seeds, with the dogs' ramp)

The targets are proposals for the owner. "New" is skill 0.3, "skilled" is skill 0.6 and 0.9. "Lab" is the fight test build's rules.

| Target | Want | Notes | Story | Lab | Tuned |
|---|---|---|---|---|---|
| New: first terrier flat in one jump | 60% or more | 66 pass | 66 pass | 66 pass | 66 pass |
| New: first fight won | 85 to 95% | 100 fail | 100 fail | 100 fail | 100 fail |
| New: a day 1 morning ends in death | 10 to 25% | 22 pass | 32 fail | 66 fail | 21 pass |
| New: a day 2 morning ends in death | 40 to 65% | 64 pass | 69 fail | 87 fail | 67 fail |
| New: a day 3 morning ends in death | 40 to 65% | 45 pass | 39 fail | 63 pass | 47 pass |
| New: minutes for a month | 35 to 60 | 55 pass | 58 pass | 74 fail | 58 pass |
| Skill 0.6: months with no death | 35% or less | 73 fail | 66 fail | 62 fail | 57 fail |
| Skill 0.9: months with no death | 50% or less | 91 fail | 86 fail | 86 fail | 74 fail |
| Skilled deaths at a leader | 50% or more | 4 fail | 51 pass | 47 fail | 75 pass |
| Beats that leader when next met | 80% or more | 89 pass | 100 pass | 97 pass | 100 pass |
| Gets out without reading the mark | 45 to 65% | 100 fail | 94 fail | 94 fail | 82 fail |
| Gets out after reading the mark | 90% or more | 100 pass | 94 pass | 94 pass | 84 fail |
| Best single plan over the others | 15 points or less | 0 pass | 3 pass | 4 pass | 9 pass |
| Tomcat's plan alone gets out | 15% of seeds or more | 0 fail | 0 fail | 1 fail | 1 fail |
| Grey cat's plan alone gets out | 15% of seeds or more | 0 fail | 0 fail | 0 fail | 0 fail |
| Kitten's plan alone gets out | 15% of seeds or more | 0 fail | 0 fail | 0 fail | 0 fail |

Notes, story, lab and tuned pass 8, 6, 5 and 7 of 16. The count hides the difference: the tuned failures are much closer, apart from reading the mark, which gets worse.

"Beats that leader" assumes a player who, after dying to a day's leader, takes the fish with bait the next time. The road is left out, since nothing can be gained on the last day.

## What still fails, and the rule that would have to change

These are the owner's to decide. None of the suggestions has been tried in the model.

- **The first fight cannot be lost.** The gentle start is dealt so that it cannot. Either drop this target or let the second terrier bite.
- **Skilled players still go many months without a death.** The fighter drops from the roofs and most fights end before the dogs act. Numbers did not move this, and neither did letting every dog that reaches a cat take a heart. Something would have to make a fight cost even when it is won.
- **Reading the mark barely matters.** Across the sets tried, reading it was never worth more than about 10 points, because it only makes one way in three harder. The two targets (65% or less unread, 90% or more read) need a mark that does more, for example one that shuts its way.
- **The cats do not decide who gets out.** A second night would have to change which way opens, for example by adding to Hit, Leap or Push.

## The other questions (tuned, against the notes)

| Question | Notes | Tuned |
|---|---|---|
| Is one cat always the best dusk? (No cat should be best on over half the seeds.) | Yes, all of them: fail | Still yes, 78% to 99%: fail |
| Two nights with one cat or one night with three? | Two nights always: fail | The same: fail |
| Does a build fit some seeds and not others? | No, all ten get out 99% or more: fail | Yes, from 53% to 100%: pass |
| Is there a month that fighting cannot win? | Almost never: fail | Still rare, the road is won in 95%: fail |
| Is one way of playing best? (Share of seeds.) | Fighter 41%, sneak 41% | Fighter 65%, roofs 18%, sneak 17%: worse |
| Is there a fight with no risk? | A lone leader of 20 is beaten every time | The same: fail |
| Can each way out be reached? | Yes | Yes, but 6% of seeds offer neither the wall nor the shutter |

Two warnings. New players get out less often, 74% of months against 92%, and 8% of them give up. And fighting is now clearly the strongest way to play, while a sneaking player of skill 0.6 gets out in 56% of months against 100%. Play these two first at the jam. If new players feel shut out, drop change 4.

`run.gd` (below) writes the full tables to `docs/last-run-<rules>.md`.

## Tried and left out

A dog that gets up and still makes its move, no chain from one dog onto the next, no dodge, the tomcat not taking the first bite, a leader that only its weak point can knock over, fewer hearts and a larger pack each moved little or broke the new player's days.

## Numbers the model had to invent

The notes are silent on these. All are marked [A] in `balance/rules.gd` or the code.

- How skill becomes a chance to land a jump, pass unseen or bite.
- Which dogs stand on each street and on the road, and the minutes each thing takes.
- A jump from the street is modelled for Tux only. The grey cat and the tomcat keep their own numbers.
- After the print is read, a player whose way is marked moves to another mark unless it already holds two finds of its own.
- The twelve finds: four each of Hit, Leap and Push. One Hit find counts only while no cat fights beside Tux, one Leap find only on a wet day, one only on a dry day, and one Push find only while a cat fights beside him. The rest always count. A month shows nine.

## Running it

From the repository root, with Godot 4.8:

- `godot --headless --path . --script res://balance/tune.gd -- --rules tuned --seeds 200` prints the targets in a few seconds. Add `--set '{"last_leader":30}'` to try a number.
- `godot --headless --path . --script res://balance/run.gd -- --rules tuned` writes every table, in about three minutes.
- `godot --headless --path . --script res://balance/story.gd -- --seed 7 --bot roofs --rules tuned` tells one month in lines.
- `godot --headless --path . --script res://balance/selftest.gd` checks the model. It should end with `RESULT failed=0`.

Godot's exit code does not show script errors, so read the output for `SCRIPT ERROR`. Every number is in `balance/rules.gd`, in the sets `notes`, `story` (the default), `lab` and `tuned`.
