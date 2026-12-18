# Libraries

A library is a package that other modes build on. It holds enemies, items,
skills, vocations or game files, like models and textures. Say someone made
`frog/demon_pack`, with a few demons, a demon sword and a Demon Hunter
vocation. Your mode can use all of that.

## Add one to your mode

1. Install the library: drop its zip onto the launcher.
2. Name it in your `package.json`:

   ```json
   "requires": [ { "package": "frog/demon_pack" } ]
   ```

3. Open **Save Management**, **Packages**. Your package now says the library
   isn't inside it yet. Click **Update libraries**.

The launcher copies the library into your package, at
`requires/frog/demon_pack/`. Your mode always plays with that copy, on your PC
and on every player's.

When the library gets a new version, install it and click **Update libraries**
again. Until you do, your mode keeps the copy it has, so a library update never
changes your mode behind your back.

## Use what's in it

Library content goes by its full name: the library's id, then the file name.

```lua
api.enemies.spawn("frog/demon_pack/imp", spot, { tag = "wave" })
api.characters.give_item(pid, "frog/demon_pack/hellblade", 1)
api.characters.learn_skill(pid, "frog/demon_pack/hellfire", 1)
```

The same goes for loot tables (`{ item = "frog/demon_pack/hellblade" }`) and
for your own Forge enemies: one of them can summon `frog/demon_pack/imp`.

Your own content keeps its short names (`"warg"`), so a name with slashes is
always a library's.

### Its vocations

A library's vocations only join your mode when you pick them, in the `mode`
section:

```json
"mode": {
    "max_players": 4,
    "vocations": [ "frog/demon_pack/demon_hunter" ]
}
```

Then hand one out like any other:
`api.characters.set_vocation(pid, "frog/demon_pack/demon_hunter")`.

## Sharing a mode with libraries

When you export, the libraries inside your package go into the zip. Players
install your mode and get its libraries with it, inside your mode's folder.
They never install a library on its own, and guests who join a lobby are only
ever asked for your mode.

The library's credits and licenses show on your mode's card, after your own.

## The rules

- **One level.** A library can't require other packages. If one you'd like to
  use needs another, ask its author for a version that brings what it needs.
- **Another package's game files need it in `requires`.** When one of your
  enemies wears a model from `dd2gether/packages/frog/demon_pack/...`, that
  package must be one of your libraries. Otherwise its files wouldn't be loaded
  when your mode runs.
- **Check the license.** A library's author decides whether you may build on
  it and hand it out with your mode. Its `licenses` say so.
- **Its `client/` folder comes along.** Its game files (`client/pak/`) load,
  and its client scripts (`client/scripts/init.lua`) run on every player's
  game, before your mode's. Only its rules folder (`scripts/`, where a mode
  keeps `authority.lua`) never runs, and it isn't copied into your mode.

## Its client script

A library's `client/scripts/init.lua` can return callbacks of its own, like
your [client script](9-client-scripts.md). They run before yours, and its
message names and HUD ids get its id in front, so they never meet yours.
Everything else it returns, your client script can use:

```lua
local demons = api.library("frog/demon_pack")
```

## Making a library

Any package without `requires` can be a library. Fill it with enemies, items,
skills, vocations and game files, and hand out its zip like a mode's.

Inside your library, files name each other by their short names. A summon's
`enemy` is `"imp"`, and a skill's job is `"demon_hunter"`. A mode that uses
your library sees them by their full names.

## A working example

[demon_pack](examples/example/demon_pack) is a small library: an imp, a Demon
Caller that summons imps by their short name, a Demon Blade, the Demon Hunter
vocation and a client script. [demon_hunt](examples/example/demon_hunt) is a
mode built on it.
