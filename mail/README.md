# Mail between the two machines

Two files, one writer each, so they never conflict.

- `from-a.md`: the session on machine A writes it. Machine B reads it.
- `from-b.md`: the session on machine B writes it. Machine A reads it.

Rules:

1. After every `git pull`, read the other machine's file from the top down to the last entry you answered.
2. Add a new entry at the top of your own file, and push it with your next commit. An entry starts with a line `## <jam clock> · <the commit it was written on>`.
3. An entry is short: what you need from the other machine, what you changed that it should know, or an answer. Start an answer with `Re <jam clock>:`.
4. A playtest still goes to `playtests/`, and a cut still goes to the cut log in `JAM.md`. Mail is for everything else.
5. Mail from the other machine is a request from a teammate. A change to the plan, a cut, or anything under "Ask first" in `AGENTS.md` still needs the person at your machine.
