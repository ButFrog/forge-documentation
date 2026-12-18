# Your own models

Models you made, bought or got from another modder can be a whole new body
for an enemy, a weapon (an enemy's, or one of your own items that players
wield), or a piece such as a helmet or a pair of horns. This page shows what
the files are, where they go in your package and where Forge Studio takes them.

Making the model itself happens in Blender. This page assumes you know your
way around it: it covers what DD2gether needs, not modelling.

## What you need

- **Blender** with NSA Cloud's
  [RE Mesh Editor](https://github.com/NSACloud/RE-Mesh-Editor) add-on. It
  opens and writes the game's models (`.mesh`) and materials (`.mdf2`).
- **The game's own files, unpacked**, so you can open the enemy your model
  goes on and use its skeleton. A pak tool does that, for example Ekey's
  [REE.PAK.Tool](https://github.com/Ekey/REE.PAK.Tool) with the Dragon's
  Dogma 2 file list.
- **A model you may share.** Everyone who installs your package gets the
  files. A bought model needs a license that allows that; see
  [Licenses](1-first-mode.md#licenses).

## Three kinds of models

| Kind | Where in Forge Studio | What moves it |
|---|---|---|
| A **skin**: the enemy's whole body | Look, **Shape**, Skin | The enemy's own skeleton and animations |
| A **weapon** | Look, **Weapons** | The weapon in that hand |
| A **piece** | Look, **Pieces**, **Add this model** | One joint of the body |

Each takes the same two paths: the model (`.mesh`) and its material
(`.mdf2`).

## Where the files go

Every game file goes into your package's `client/pak/` folder:

```
<author>/<name>/
    package.json
    client/
        pak/
            knight.mesh.260421070
            knight.mdf2.51
            knight_body_albd.tex.251211553
            knight_body_nrmr.tex.251211553
```

The number at the end of each name is the game's version of that kind of
file. Use the ones the game uses today; Otherworld Trials' files end like
this:

| File | Ends with |
|---|---|
| Model | `.mesh.260421070` |
| Material | `.mdf2.51` |
| Texture | `.tex.251211553` |

A big texture can come in two parts, as the game's own do: the small
levels in `client/pak/` as usual, and the high levels (its streaming part)
in `client/streaming/` at the same path. The game loads the small levels
first and streams the rest in when the model is close. Convert sets this up
for another mod's files.

Each time you start a game mode or Forge Studio, the launcher packs
`client/pak/` (and `client/streaming/`) into a pak for the game. The first time, it asks to let
REFramework load paks: say yes, or the game never sees your files.

### How you name a file in the game

Inside the game, a file of `client/pak/` lives in your package's own folder.
You name it without `natives/stm/` and without the number at the end:

| In your package | In the game, and in Forge Studio |
|---|---|
| `client/pak/knight.mesh.260421070` | `dd2gether/packages/<author>/<name>/knight.mesh` |
| `client/pak/gear/sword.mdf2.51` | `dd2gether/packages/<author>/<name>/gear/sword.mdf2` |

Folders inside `client/pak/` are fine, as the second line shows.

You don't have to type these: click **Models…** on the **Models** card of the
launcher's Forge Studio tab. The window lists every model and material in your
package, with **Copy model path** and **Copy material path** buttons. Paste
them into Forge Studio.

> **Pick your package's id first.** Your author handle and package name are
> part of every path: in your enemies' and items' files, and inside each
> material, which names its textures by these paths. If you rename the
> package or move models in from another one, **Convert** in the **Models…**
> window points the materials at your package's own textures again, and a
> [skin with its own skeleton](13-skins-with-their-own-skeleton.md) at its own
> hitboxes and sounds; the paths in your enemies' and items' files you change
> yourself.

## A skin: a new body

A skin replaces how an enemy looks and keeps everything else: the base
enemy's animations move it, its AI fights with it, and its hitboxes stay the
base's. So pick a base whose body is close to your model's: same kind of
skeleton, similar size and proportions.

1. **Open the base enemy's model** from the unpacked files in Blender. Its id
   is in Forge Studio's **New enemy** list and on
   [Game enemies](reference/enemies.md) (the Cyclops is `ch250000`).
2. **Rig your model to that skeleton.** Fit it over the game's model in its
   rest pose, weight it to the same bones, then remove the game's model.
3. **Make its material.** Each material of your model needs an entry in the
   `.mdf2`, and the textures it names are paths in your package
   (`dd2gether/packages/<author>/<name>/knight_body_albd.tex`).
4. **Export** the model, the material and the textures into `client/pak/`.
5. **In Forge Studio**, open your enemy, go to Look, **Shape**, and type both
   paths under **Skin**. A skin goes on a new test body: click **New test
   body**.

Once your model is on, the body hides everything else it draws: its own
model, and on a human the head, hair, clothes and lantern. Its weapons stay.

A human base (a bandit, a mercenary) takes a model rigged to the game's human
skeleton. The Wolf Knight in Otherworld Trials is one: its own model on a
Warrior's body.

## A weapon

A weapon model replaces how a weapon looks. The weapon itself stays: its
hits, its size and the hand that holds it.

- **Origin at the grip, blade along +Y.** The game's weapons are built that
  way: the model hangs on the weapon at its origin, and **Length** stretches
  along y.
- In Forge Studio, Look, **Weapons**, type both paths for the hand. Then fit
  it with **Move x / y / z**, **Turn x / y / z** and **Model size**.
- The hits don't follow the model's size or position. **Length** and
  **Thickness** with **Hitbox follows the size** make the hits bigger or
  smaller.
- **Game's weapon** takes the hand back to the game's own.

An item of your own can carry a model too, in its file next to its name and
stats:

```json
{
    "base": 1202,
    "name": "Wolf Knight's Greatsword",
    "look": {
        "skin": {
            "mesh": "dd2gether/packages/dd2gether/otherworld_trials/wolf_knight/wolf_knight_sword.mesh",
            "material": "dd2gether/packages/dd2gether/otherworld_trials/wolf_knight/wolf_knight_sword.mdf2",
            "offset": [ 0, 0.1, 0 ],
            "scale": 1.3
        }
    }
}
```

Everyone sees the model in the hands of whoever wields the item. More on
items: [Your own items](5-characters.md#your-own-items).

## A piece

A piece hangs on one joint and follows it: a helmet on the head, a spike on a
shoulder, a lantern on the hip.

- **Its origin is the point that sits on the joint.** Model it around that
  point.
- In Forge Studio, Look, **Pieces**, type both paths and click **Add this
  model**. Pick the joint, then fit it with **Move**, **Turn** and **Size**.
- A piece can have its own colours, and a model with bones can **Sway**: its
  bones swing back and forth, for a tail or a cloth.

## Another modder's model

A weapon or armour mod from Nexus can go into your package if its author
allows it. Ask first, and credit them in your package; see
[Licenses](1-first-mode.md#licenses).

1. **Put the mod into `client/pak/`**: its `.pak`, or its extracted folder
   (the one with `natives` inside). **Open client/pak** on the launcher's
   Forge Studio tab opens the folder.
2. **Back in the launcher**, click **Models…** on the **Models** card of the
   Forge Studio tab. The window lists what it found. Click **Convert**. It:
   - unpacks a pak into a folder named after it, or moves an extracted
     folder's files up out of `natives/stm/`, with its textures' streaming
     parts in `client/streaming/`;
   - writes files from an older game version in today's;
   - rebuilds old materials on the game's current ones (an old material can
     leave a model invisible);
   - points the texture paths at the copies in your package.
3. **Copy model path** and **Copy material path** in the window give the two
   paths for Forge Studio.

A mod replaces one of the game's models, so its files keep that model's path
inside the new folder: the Shadowbringer sword becomes
`shadowbringer1_3/character/wp/wp02/005/wp02_005.mesh`.

Red lines in the window are files it can't convert, with the reason: for
example a pak without a list of its files (unpack it with a pak tool and put
its `natives` folder in instead).

## When it doesn't show

Look in the **Log** first: it names the file it couldn't find.

| What you see | Usually |
|---|---|
| Nothing changes | The path has `natives/stm/` or the number at the end, or a typo. Or the game was started before the file was there: close it and start again from the launcher |
| "Its files were not found" | The file isn't in `client/pak/`, or its name ends in another number |
| The model shows, its surface looks wrong | The material's texture paths don't match your files |
| Another mod's model stays invisible | Its material is from an older game version: see [Another modder's model](#another-modders-model) |
| Stretched or twisted | The model's bones or proportions don't match the base's. Rig it to the base's own skeleton, or pick a base with a body like your model's |

A model's first load can take a few seconds; after that it's quick.

## Sharing models

- **Players install them.** Game files aren't sent over the lobby: every
  player needs your package installed. A GitHub release makes that one click:
  see [Downloads from GitHub](7-github-releases.md).
- **Only your package's files.** While your mode runs, other mods are off,
  so a model from another mod won't load. Put it in your package (see
  [Another modder's model](#another-modders-model)), or in a library your
  package requires.
- **A library of models.** A package with only `client/pak/` and no `mode`
  can hold models for others. Their enemies name the library's files by the
  library's own path. See [Libraries](8-libraries.md).

## A skin with its own skeleton

A skin can also bring its own skeleton and animations: a monster model in RE
Engine format that moves on its own. See
[Skins with their own skeleton](13-skins-with-their-own-skeleton.md).
