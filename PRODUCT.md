# Fish Street

Fish Street is a small, story-driven roguelike about a cat in an empty seaside town. Tux learns by dying, drops on dogs from the roofs, and chooses each night which cat to keep, to get a kitten out of town.

## User

An older kid or an adult who wants a few deep mechanics to come back to. The game is not made easy for children.

[ASSUMPTION] They sit down with a controller for one run and start the next one to try a different build on a new seed.

## Problem

The kits are ready and there is no game yet. Two people on two machines have four hours, on 30 December 2026, to finish one.

## Job

1. When I play, I want to drop on dogs from the roofs and give each dusk to one cat, so that I get the kitten out of town and want to try the next seed.
2. When the jam starts, we want one whole day of the game playable from start to end before anything else, so that the four hours end with a ready game.

## Success

- At 3:45 into the jam the newest commit that plays from a cold start is tagged `jam-final`.
- A first-time player moves within 10 seconds, flattens a terrier within one minute and wins a fight within five minutes, with a controller alone.
- A person who has never seen the game starts it, plays it to an ending without help, and can start it again.
- [ASSUMPTION] Until someone new plays, both builders' playtest notes stand in for that person, and the line above stays marked unverified.

## First version

Ship 1 is one whole day. `JAM.md` has the clock and the order of building.

1. The game opens on the last day at noon, on the laundromat roof, with the kitten following. Within about a minute the dogs kill Tux, and the player chooses how.
2. The cut-scene "A month back" runs the same town backwards to the same roof a month earlier. Tux wakes with a scar from that death.
3. The player crosses the lower town over roofs, ledges and lanes. A drop from high enough flattens a dog and nothing stops. A lesser hit freezes the street, and the cats and dogs take turns where they stand.
4. The day has three steps of light. The player spends them on a find, on a cat's act or on the old cat's round, then takes the big fish from the leader, gets past the pack and carries the fish to a sleeping place.
5. A death returns Tux to that morning and writes a receipt.
6. The dusk frame shows who got the fish. The end card shows the dusk picture and the receipt strip, and a restart deals a fresh opening and first day.

### All of this is in it

- Build Fish Street, a small game about a cat in an empty seaside town.
- Finish a ready game in four hours on 30 December 2026.
- Use two people on two machines.
- Machine A does the deep work with Claude Code.
- Machine B uses a smaller local model, tunes level data and plays every build.
- Build the game from scratch here from the prepared kits and notes.
- Change a kit only when play asks for it.
- Play as Tux and drop on dogs from roofs to get a kitten out of town.
- Keep one cat each night at the cost of the others.
- Blend platforming, stealth and turn-based fights in one sandbox town.
- Use fall height as the hit. Flatten a dog without stopping on a high enough drop.
- Freeze the street into turns where the cats and dogs stand on a lesser hit.
- Return to that morning on death and keep what was learned.
- Check every design, file and review against the five foundations.
- Make a story-focused roguelike people replay for its craft, interest, fun and performance.
- Make regression central to both play and story. Corner the player into dying to come back stronger.
- Keep play fun while serious relationships and emotions hit hard every run.
- Let regression open up all the game across runs.
- Make each round and build sacrifice a bond or power, even at the cost of losing.
- Let route choices lead to ambushes or bad ends.
- Build the cat and pack to fit the deal. Change the fit with the next seed.
- Set fun, level and game design as the floor and Game of the Year 2027 as the ceiling.
- Put gameplay first in every design, location, visual and placement. Say what the player does with each addition first.
- Challenge older kids and adults.
- Keep Balatro's small size and replayability with a few deep, polished mechanics.
- Use only Godot 4.8 and GDScript for game, tests and tools. The notes checker in .claude/skills is the one exception: it checks documents, not the game.
- Execute story.md and design.md in full. Story wins over code, scripts and cut-scenes.
- Make the flat look polished and luxurious, especially the cats and dogs.
- Keep the interface useful and minimal with prompts for the active controller or keyboard.
- Give fights and ambushes the flow and finish of a J-RPG studio, inspired by Persona 5 Royal.
- Give each fighting cat its own version of all four moves on the same four buttons.
- Keep the layout fixed and seed each day's dogs, numbers, traps and roof troubles.
- Make random deals reward skill and stay enjoyable even when hard.
- Start gently and get harder day by day.
- Mark AI ideas [ASSUMPTION] for owner approval or change.
- Work on main in frequent small commits. Run git pull --rebase before every push.
- Give each folder one owner machine. Only that machine edits it.
- Scan every Godot log for SCRIPT ERROR, ERROR and Parse Error regardless of exit code.
- Use JAM.md preloads for kit names, not class_name. Sound and Music are autoloads.
- Build Ship 1 first as a complete day with an ending and restart.
- Protect the hit, weak point, on its back, again, morning return and written receipt from cuts.
- Protect the three single-cat dusks, between-day scenes, three routes and stay from cuts.
- Leave the existing design.md exactly as it is.
- A new player starts, reaches an ending unaided and can restart.
- Use the animal kit on bodies. Build Tux's controller and the dogs' minds.
- Set each animal's landing ray and tune springs, soft bodies and look-ahead by eye.
- Use stacked crates, pots, barrels and tin. Strap fixed objects twice and let loose ones be pushed or batted.
- Dress the town from level data and use its existing solid ground.
- Use the month deal and apply the day's stage. Write death facts into the month.
- Feed game numbers to the street, fight and card UI kit.
- Trigger ground marks, land, hit, hurt, pick and splash effects and animal outlines behind walls.
- Use the existing director for A month back after the opening death.
- Write world.gd to give the director the game's cats, marks and camera.
- Pass beat data and month facts to the director, then return control on finished.
- Use the director's bars, lines, days left, pause and skip without doubling the UI layer.
- Use balance model findings to choose first playtest numbers.
- Write movement fresh from the movement note.
- Build dog sight, hearing, patrol rounds and pack behaviour.
- Ship 1 includes Tux and the big tomcat against terrier, hound and leader.
- Give Ship 1 three steps of light, one find, the old cat's round and the big tomcat's act.
- Take the big fish from the leader, evade the pack and carry it to a sleeping place.
- Include title, dusk frame, end card and restart.
- Give Ship 1 small and medium feedback tiers.
- Follow JAM.md's clock. Build the toy and one check command in hour one.
- Both people play a fight. Build nothing else until both find it fun.
- Make the lower-town day winnable and losable in hour two while B tunes dogs, finds and hazards.
- From 2:00 to 2:45 finish Ship 1, including one-line sound hooks where possible, then only fixes.
- Play Ship 1 end to end on both machines, twice cold on B, and tag ship-1.
- Freeze features at 3:12. Fix only crashes, dead ends and unfair deaths. No renaming or restructuring.
- Tag the jam's result jam-final at 3:45. Keep ship-final for a finished Ship 3.
- Keep main cold-startable after each commit. Fix a broken start first.
- At block end check, cold-play from title, fix blockers, sync notes, commit, push and tag completed ships.
- When late, ask before cutting in JAM.md order and log each cut and why.
- Cut rank 3 then rank 2 beats first. Keep every rank 1 beat.
- Show escape chance on return unless cut. Keep receipts.
- A proposes the layout and records real ownership folders in JAM.md before code.
- A owns game code, scenes, interface, look and sound playback.
- B owns level data, data tables, playtest notes and music files.
- Stop on a conflict outside your ownership and tell the file owner.
- Put one command in README.md to run every headless test and fail on errors.
- Run the check before every push. Fix a broken check first.
- Tag the ships ship-1, ship-2 and ship-final.
- Work in 20 to 30 minute beats. A builds and pushes one slice at a time.
- B pulls and plays for five to ten minutes per beat and writes one new playtests/ file per session.
- Record build, seed, minutes, input, attempts, confusing deaths, bad and great moments, one number change and replay interest.
- A pulls, reads the newest note first, ranks harms, fixes the top two and explains deferrals.
- Only the two people judge feel, sound and fun.
- A's strongest Claude main session handles skeleton, movement, fight flow, camera, integration, merges and reviews itself.
- Give isolated tested logic to Opus, one agent per folder with a written brief and check.
- Use Sonnet in parallel for narrow mechanical work.
- [ASSUMPTION] Test one implementation on both machines first.
- Limit concurrent code-writing sub-agents to three in separate folders.
- Brief each agent on goal, notes, owned and forbidden files, and proof command. Protect project.godot.
- Require a headless test that fails on a broken main rule.
- Keep delegated tasks under half an hour with named stops and reports under 200 words covering tests, gaps and guesses.
- Main session checks and plays delegated work before merging.
- Review B and agent changes against notes, regressions and play. Give one-line approval or up to three file-specific fixes.
- Start by reading README.md, JAM.md, design.md, story.md and the movement, fight, dogs and cats notes.
- Before code give a ten-line plan and playable result.
- Take numbers from feature notes. Stop and ask on gaps or conflicts.
- Before pushing, play the change through Godot MCP and inspect a screenshot.
- Sync feature note numbers to code after each feature and run the notes checker.
- Report in five lines what changed, controls, unchecked work and next cut.
- Give B's local model one file, one goal and one check. Stop after two failed tries and report in three lines.
- Place dogs so the first fight can be won from a box and the second needs a weak point.
- Give one short hint per first encounter.
- Verify Godot 4.8 opens the project and both clones can push before hour one.
- Plug in a controller on the play machine.
- Run gallery, showroom and town walk on both machines before starting.
- If an external build is wanted, verify export templates and launch a trial export.
- Use the eight existing loops. Start the local music tool only for a wanted new tune.
- Set or deliberately leave open jam start, delivery format and unresolved decisions.
- Use Jolt physics.
- Judge the unplayed kits by eye, ear and hand in hour one.
- Make an unseen fish return cost at least a third more than the quick route.
- Check the open square's long dog-ground run and easy Fish Market perches.
- Test skilled-player death frequency and how cat routes differ across seeds.
- Load router first for game development and follow its skill choice.
- Use game-loop to build, play and improve playable slices.
- Use game-feel, game-ui-ux, game-visuals, level-design, platformer and game-docs for their respective tasks.
- Test [ASSUMPTION] lines first.
- Run godot --headless --path . --import once per machine.
- Use the registered Godot AI MCP plugin with the editor open and uvx on the path.
- Play every screen and action with a controller alone and with a keyboard.
- Make the same seed always give the same month.
- Use a raised 3D diorama camera with the sea behind the viewer. Follow without manual steering.
- Teach platforming through play.
- Make the town open, with no set start or end, turns, roomy views, alternate routes and a main seaside square.
- Build three layers of lanes, steps and roofs. Make everything a surface or tool.
- Run, jump, sneak and catch ledges on a strict 1 m grid.
- Use Pounce, Claw, Bat and Yowl.
- Include weak points, knockdowns, again, tag and pile-on.
- Show each dog's number, weak point and next move across five kinds.
- Keep leaders beyond a one-drop win by limiting perches.
- Tell the story through habits, moves and sleeping places, without people, stated feelings or explanations for the empty town.
- Use ink and marigold, two flat tones, ink lines and coral only for danger.
- Use procedural character animation and sprite stacking.
- Give immediate proportional feedback for hits, rewards and failures from one place. Shake, hit-stop and pops never block input.
- Put four fight chips, daylight and the receipt strip on the town itself.
- Let players reduce shake, flashing and camera motion separately.
- Never rely on colour alone. Use large gameplay text.
- Get a first-timer moving within 10 seconds and flattening a terrier within one minute without words.
- A new player wins a fight within five minutes on controller alone.
- Win day one each of three ways and lose in a way that teaches.
- Players can say what each death taught or cost.
- Hold 60 frames a second on a mid-range laptop.
- Check whether players choose dogs over bypassing them and still want a tenth month.
- Judge the look at game size at noon and dusk.
- Open on the last day at noon on the laundromat roof, with the kitten following and the old cat's hollow empty.
- Let a ringing tin lure the collared terrier and noise bring the pack.
- Teach a 4 terrier with two drops from height 2. Dogs on their backs take double.
- Show three impossible opening exits: road leader 20, sea wall 9 above a 4.5 awning, shutter 7 against Push 2.
- Let the player choose how to die in the one-minute opening. Leave the kitten waiting alone.
- Rewind the same town without cutting away, reversing shadows, tin, dogs and kitten to the same roof a month earlier.
- Give a scar based on the opening death: torn ear adds 1 to Pounce and Claw, wall limp adds 1 tile to awnings.
- Show the kitten noticing the scar, the old cat alive and Tux avoiding the death lane.
- Keep faded 20, 9 and 7 at town's edge from the first morning.
- Only the opening death rewinds a month. Later deaths preserve earlier days and reopen only today.
- Keep running, climbing, looking, drops and quick fights free.
- Spend light on a find, a cat's act, one round stop or a loud third fight round. Third step brings dusk.
- Give the old cat one stop per light step. Walking slowly past dogs is safe.
- Show gate weight with a double tap and reveal dog rounds and weak points from the wall.
- Have the old cat leave a terrier on its back for the kitten.
- Let a small fish distract the leader into dropping the big fish. Taking it brings the pack.
- Show the whole town at dusk. Only the chosen cat purrs.
- Give Tux three hearts. Let cover stop a drop and write specific leader and hound dangers on death.
- Let terriers drop small fish. Feed the big tomcat to recruit him until sleep.
- Have the tomcat take the first nearby bite, shove dogs into walls to topple them and push gates at 6 against Tux's 2.
- Keep the tomcat out of the kitten's hole and off routes he cannot walk down.
- Make young Tux the only adult still meowing and use the shared white paw as a family detail.
- Have the kitten follow, cry when left behind and be ignored by dogs unless in their way.
- Let deliberate death undo today at the cost of a blank receipt and one greyed heart.
- Create the actual game scene in the existing project during the jam.
- Keep game logic outside the kits.
- Use look/ for everything on screen.
- Let body motion drive running, jumping and landing.
- Use feel.state for sneaking, feel.act for clawing and crouch on jump press.
- Load the four places and hill wall from the existing town loader.
- Use the showroom to verify the kits work together.
- Use look/ui/cutscene.gd only outside director-run screens.
- Have the owner fill jam blanks and everyone record cuts at the bottom.
- If Ship 1 remains untagged, spend the day-two block finishing it.
- During the last two blocks B reports only ending blockers.
- Choose the smallest next slice and explain why when none is named.
- Keep fight rules testable as plain code without a screen.
- Review the assigned folder's changes since the given commit or tag.
- Use project-local Claude Code skills.
- Check the deal across 500 seeds with all twelve checks.
- Give the five foundations precedence over conflicting notes.
- Remove any rule the game can do without.
- Match Super Mario Bros. Wonder's platforming quality.
- Match Mario + Rabbids and Super Mario RPG for blending platforming and turns.
- Make players want to challenge dogs.
- Playtest the dodge and fight numbers with a person.
- Tell a sunny but sad story about the cost of care with almost no words.
- Make each cat suggest a familiar family member through habits alone.
- Start Tux weak at everything.
- Have the kitten land wherever Tux lands.
- Show the kitten asking the terrier to play with a sideways hop.
- Make the number above a dog the hit needed to flatten it.
- Have the kitten sniff the torn ear twice and Tux circle the living old cat.
- Have the old cat teach once by example rather than saying kind things.
- Have the old cat wash and look away while the kitten hesitates before its first pounce.
- Let a loud fight make the player miss the old cat's last stop.
- Show the old cat finally letting the kitten sleep on his belly.
- Show the tomcat's reluctance to eat alone.
- Swing a pushed gate shut behind the cats to block pursuit.
- Leave receipts blank whenever death teaches nothing.

## Screens

- **The street**: the town seen from a raised camera with the sea behind the viewer. On the town itself: the number above each dog, Tux's hearts, the steps of light and the receipt strip. Main action: jump, then drop on a dog. The game opens here, on the roof, with the kitten already following.
- **The fight**: the same street, frozen, with no separate battle screen. Four chips for Pounce, Claw, Bat and Yowl, and each dog's number, weak point and next move. Main action: choose a move.
- **The cut-scene**: the game's own cats and camera in the game's own town, with bars, spoken lines and the days-left words. Main action: watch, tap to pause, hold to skip.
- **The morning-again card**: the new receipt, the chance reading and "again". Main action: start the morning again.
- **The dusk frame**: the whole town at dusk, and only the chosen cat purrs. It takes no input. It shows after Tux lies down with the fish at one cat's sleeping place.
- **The end card**: the dusk picture, the receipt strip and one prompt to start again.
- **The title**: the game's name and one prompt to start, drawn for the controller or the keyboard, whichever is in use.
- **Pause**: the three feel switches for shake, flashing and camera motion, the volume and the controls.

[ASSUMPTION] The moment people remember: the first drop from a roof that flattens a dog while the game keeps running.

## Not now

Out of this version. A line that says no or never is a rule and holds as it stands.

- Do not remake kit parts or bring in prototype code.
- No separate battle screen.
- No low-fidelity shapes.
- No halftone dots in shade or shadows.
- No one-button helpers.
- Borrow mechanics only. Copy no existing game, names, characters, art, levels, words or interface shapes.
- No downloads or installs without owner approval, including add-ons, fonts and export templates.
- Keep names, ages, email addresses and machine paths out of the repo. Use machine A and machine B.
- Do not write DESIGN.md.
- Do not use video files as cut-scenes.
- Do not grow the showroom into the game.
- Ship no picture files or AI target pictures. The look is made in code.
- No life limit or unreadable danger.
- No narrator in play. Make every cut-scene readable without one.
- No voice acting.

## Later

Direction, not a task list.

- Tell the story between days through cut-scenes.
- Start Ship 2 only after tagging Ship 1 with time left.
- Finish with Ship 3 after the month. Each ship is a whole game.
- Turn scripts 02 to 06 into scene data and add the missing director actions from cutscene/README.md.
- Ship 2 adds three days ten days apart, three dusks, nights and their gifts, then the last day.
- Add all five cats, the rest of town, finds, three numbers and kitten lessons in Ship 2.
- End stay on its card alone until Ship 3.
- Ship 3 adds full sound and music, one call per event judged by ear.
- Add large feedback, final visual polish and tuning from play.
- Add the month's mark and leader traits.
- Play The day without you after stay in Ship 3.
- At 2:45 to 3:12 try day two, one dusk and night only after ship-1. Remove the slice if it breaks the ending.
- Use conditional finds unless cut, then always count finds.
- Keep Under cover and Never alone when cutting leader traits.
- Include live wire and wet roof unless cut.
- Include bulldog and whippet unless cut in that order.
- If the tap is cut, show every dog's marks for the month after the old cat's night.
- Keep morning and fight when cutting music states.
- Keep exit numbers if the month's mark is cut.
- Keep the grey cat's walk, gap and departure even if her fight turn is cut.
- Cut upper town last and keep the month playable in lower town.
- Define twelve finds with name, Hit, Leap or Push mark and locations; four have conditions.
- Place three daily finds high, behind dogs and behind a gate to test different skills.
- Test complete months cold on three seeds and reach three endings in a row unaided.
- Make between-day scenes 30 to 60 seconds long.
- Pair sunny visuals with uneasy sound, code-made effects and one tune in several states.
- Players can name the sacrifice at every dusk.
- Every seed admits a winning build but no build wins every seed.
- Verify the same month twice and reach the last day with two different builds.
- A newcomer finishes a month unaided and can say who they lost and why.
- Apply Leap only to cloth, not dog bounces.
- Reveal the month's deceptive exit at the sand only if the player keeps up.
- The old cat goes on the first night regardless of choice. Show the kitten repeating his round and stopping its calls.
- Give the old cat's double tap after his night to learn without dying.
- Show ten days passing through dwindling food, thinner dogs, bottle caps and the growing kitten.
- Teach the kitten only by finishing dogs adults leave. Let it pass learned kinds alone.
- After two kitten nights let it go ahead and finish immediately.
- Recruit the grey cat by sitting nearby with back turned. Let her cross gaps hounds cannot.
- Have the grey cat leave on dusk three unless given two dusks or that night's place.
- Lock each dusk choice. Distinguish lent, one night and two nights. Never end with everyone.
- Make finds loud and draw dogs. Stack three same-mark finds for bonuses 1, 4 and 7.
- Deal new leaders, find locations and a different hard exit on restart.
- Return to the opening roof on the last day with the grown kitten, empty tin and the month's build.
- Offer again or irreversible hold-to-stay after last-day deaths. Stay ends Tux's returns.
- In The day without you, let the kitten take Tux's most-used route and rely on what it learned.
- Show the kitten's cap, double tap, learned pounce and final unanswered nose touch.
- Give distinct ending pictures for Hit on the road, Leap over the wall and Push under the shutter.
- Leave the tomcat behind at the wall and the grey cat outside the one-door shop.
- On the road only the cat with two dusks walks out with Tux. Split all three and nobody follows.
- Add cats lying against each other, head turns and swinging gates to the director.
- B tunes each sound recipe by listening after each change.
- After each final playthrough rank blockers and confusion by harm and fix in that order.
- Keep the same five cats across deals.
- Use a three-find row where neighbouring finds matter.
- At the sand show a paw print and light the deceptive exit's faded number.
- Give the kitten routes under fences and through yards.
- Let the grey cat signal interest with one ear and turn it away when ignored.
- Make the grey cat jump furthest.
- Have her check Tux's place last and fade her bell as she leaves.
- Give the kitten one bottle cap per day and a nose touch at bedtime.
- Let Tux jump out of reach and end a turn to leave a weakened dog for the kitten.
- Bring the pack back on the last day even if Tux avoids the tin.
- Keep the kitten waiting at the corner while Tux is there.
- Echo the kitten's opening play invitation with a final pounce timed like Tux's.
- Let the grey cat cross the wall first and touch both cats' noses on landing.
- Allow both cats to fight beside Tux on the open road even if only one follows.

## Sources

Open these before designing or building what they are about.

- story.md: the story
- design.md: the design on one page
- JAM.md: the jam plan
- README.md: the commands that check them
- Godot 4.8: for the game, its tests and its tools
- GDScript: for the game, its tests and its tools
- Claude Code: the deep work
- Balatro: size and for a seeded build that fits one deal and fails the next
- Persona 5 Royal: the flow of a turn-based fight and the ambush

## Words

- **Return**: a death that sends Tux back to a morning with something learned. The story calls the whole of it regression. Avoid "respawn" and "retry".
- **Receipt**: the one line a return writes on the strip. A return that bought nothing writes a blank one.
- **Ship**: one of the three versions of done in `JAM.md`. The milestones M1 to M4 in `design.md` are parts of the ships.
- **Kit**: a finished folder the game is built from: `look/`, `levels/`, `cutscene/`, `sound/`, `balance/`, `sampler/`. Avoid "prototype".
- **Find**: a thing Tux takes into his row of three. Avoid "item" and "loot".
- **Number**: the figure above a dog. It is the hit needed to flatten it.
- **Step of light**: one of the three things a day can be spent on. The third brings dusk.
- **design.md**: the game's design on one page. It is not a visual style file.

## Open questions

- Open question: at what time does the jam start? The end is four hours later.
- Open question: is a build that other people can start wanted? It needs Godot's export templates, and they are not installed.
- Open question: is the grey cat's perch open as a sleeping place in Ship 1? `features/town/design.md` opens three places on the first day and hers is one of them. `JAM.md` names Tux, the kitten, the old cat and the big tomcat for Ship 1. [ASSUMPTION] Until the owner says otherwise, her perch stays shut in Ship 1, and the fish goes to the kitten, the old cat or the big tomcat.
- Open question: does Ship 1 save anything to disk? `features/regression-and-seed/design.md` says a closed game resumes at the start of that morning.
