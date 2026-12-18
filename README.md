# Making game modes for DD2gether

With DD2gether you can build your own game modes for Dragon's Dogma 2: wave
fights, boss rushes, arenas, or something nobody has tried yet. You write the
rules, your friends join through the launcher, and everyone plays it together.

This guide takes you from an empty folder to a working mode. After that, each
page covers one thing you'll want next.

## What you need

- **DD2gether 0.40 or newer**, set up through its launcher
- **A text editor.** VS Code is a good pick, but anything works.
- **A little Lua.** You don't need much. If Lua is new to you,
  [Learn Lua in Y minutes](https://learnxinyminutes.com/docs/lua/) covers
  everything this guide uses.

## Start here

1. [Your first mode](1-first-mode.md): goblins attack in waves. About 15 minutes.
2. [How a mode works](2-how-it-works.md): the few ideas everything else builds on.

## Then pick what you need

- [Enemies](3-enemies.md): spawning, waves, bosses, loot, your own enemies
- [What players see](4-what-players-see.md): windows, quests, circles on the ground, objects in the world
- [Characters and rewards](5-characters.md): gold, items, skills, your own level rules
- [Sharing your mode](6-sharing.md): export, install, versions, trust
- [Downloads from GitHub](7-github-releases.md): one-click installs for game files and client scripts
- [Libraries](8-libraries.md): building on someone else's enemies, items, vocations and models
- [Client scripts](9-client-scripts.md): what every player's game shows and does, and talking to your rules
- [Forge Studio](https://docs.google.com/document/d/1Hw52dlra94rCfEGDffJ2l74J6DGXqZ7eLCc0OgBEwPI): making enemies, skills and vocations, in a guide
  of its own with pictures (Google Docs)
- [Your own models](10-custom-models.md): new bodies, weapons (for enemies and your own
  items) and pieces, yours or another modder's
- [Your own animations](11-custom-animations.md): movesets for your enemies, yours or
  another modder's
- [Your own core skills and augments](12-core-skills-and-augments.md): bought at the guild,
  in game modes and in the story; what they do is the vocation's own script
- [Skins with their own skeleton](13-skins-with-their-own-skeleton.md): a monster model in RE
  Engine format as your enemy's body, with its own animations, sounds and hitboxes

## Look things up

- [package.json](reference/package-json.md): every field
- [The api](reference/api.md): every function your rules can call
- [What the api hands you](reference/objects.md): the fields of a player, an enemy, a kill...
- [Game enemies](reference/enemies.md): every game enemy with its id and HP
- [Game items](reference/items.md): every weapon and armour piece with its id
- [Objects you can place](reference/placeable-objects.md): furniture, graves, bones... for `api.gimmicks`

## Examples

Each example is a complete mode you can install and play.

| Example | What it shows |
|---|---|
| [first_wave](examples/example/first_wave) | The first mode, finished: waves that grow, a countdown, a Forge enemy every third wave, starting over |
| [wolf_arena](examples/example/wolf_arena) | New characters at level 20 in a Fighter's starter set, a start circle, a boss with a journal quest, gold, its own items (one for everyone, one on the boss's body), settings in their own file |
| [demon_pack](examples/example/demon_pack) | A library: two Forge enemies (one summons the other), an item, a vocation with a core skill and an augment of its own (and the vocation's script that shows them), and a client script that offers modes a warning line and a bestiary (a window with tabs, on each player's own screen) |
| [demon_hunt](examples/example/demon_hunt) | A mode on demon_pack: its content by full name, its vocation for everyone with the core skill and the augment, and a client script with a ready vote (the mailbox) and a shared counter (state) |

The First Wave picture is that.darn.maria's and only licensed for the example,
so give your own mode a picture of its own.

To try them, copy the `examples/example` folder into your game's
`reframework/data/dd2gether-v2/packages/` folder, then start the launcher.
They show up on the Play tab under Forge. Demon Hunt needs its library inside
it first: open **Save Management**, **Packages**, and click **Update
libraries** on Demon Hunt.

## A word on trust

A mode's scripts are plain Lua with the same access as any REFramework script.
That's what makes modes powerful, and it's also why the launcher asks players
before they install one. Write scripts you'd be happy for someone to read, and
only install modes from people you trust.

## Getting help

Stuck, or found a bug in the framework? Ask on the
[DD2gether Discord](https://discord.com/invite/fnWZQZa933). It helps to bring:

- the red error line, if there is one;
- `re2_framework_log.txt` from your game's folder, which logs the full error;
- your mode's folder or zip, if you're happy to share it.
