# Skins with their own skeleton

A monster model in RE Engine format, with its own skeleton and animations, can
be the body of one of your enemies. Unlike a [skin on the base's
skeleton](10-custom-models.md#a-skin-a-new-body), it moves with its own
animations. The base enemy stays underneath, invisible: its AI decides what to
do, and the skin shows it with its own animations. You pick which animation
shows for what.

This page takes you from the model's files to a monster that fights.

## What you need

- **A monster model in RE Engine format**: its model, material, textures and
  animations, and its sound files if you want its own sounds (the table
  below).
- **A model you may share.** Everyone who installs your package gets the
  files. See [Licenses](1-first-mode.md#licenses).

No Blender needed: the launcher converts the files.

## 1. Put the files in

All of the monster's files go into your package's `client/pak/`, together:

| What | Its files end in | |
|---|---|---|
| Model | `.mesh.<number>` | needed |
| Material | `.mdf2.<number>` | needed |
| Textures | `.tex.<number>` | needed |
| Animations | `.motlist.<number>` and `.mot.<number>` | needed |
| Sound banks | `.bnk.<number>.x64` or `.sbnk.<number>.x64`, and its `_media` banks if it has them | for its own sounds |
| Sound lists: which animation plays which sound | `.wel.<number>` or `soundtriggerinfolistdata.user.<number>` | for its own sounds |

Keep the folders as they are: the material names its textures by their paths.
An extracted `natives` folder can go in as it is:

```
<author>/<name>/
    package.json
    client/
        pak/
            natives/
                stm/
                    ...the monster's folders: model, animations, sounds
```

## 2. Convert

1. In the launcher, on the **Forge Studio** tab, click **Models…** on the
   **Models** card. The window lists what it found, for example "a model of
   another RE Engine game with its own skeleton: Convert makes it this game's
   with its 8 motion files".
2. Click **Convert**. It makes the model, its material and textures work in
   this game. It merges the motion files into one motion list beside the model,
   with the moments each animation hits. Its sounds become a sound bank of your
   package. Then it removes the files it no longer needs.

After that, the model's row says **Own skeleton and animations**.

**Sounds come in with the same Convert.** Which animation plays which sound is
written in the animation files, and Convert removes those once it has merged
them. So put the sound files in with the rest before you click Convert. If you
already converted without them, put all of the monster's files from the table
in again, the sound files with them, and click **Convert** once more.

**A model already made for Dragon's Dogma 2** works too, if it comes with
animations for its own skeleton: a creature someone made for the game, or a
monster another modder ported. It needs no Convert. Put the model and its
animation files into `client/pak/` and click **Use its own skeleton** under the
model in the same window. Without that click it stays a skin on the base's
skeleton, as on [Your own models](10-custom-models.md#a-skin-a-new-body).

## 3. Pick the enemies it fits

Under the model, pick an enemy from the list and click **Add enemy**. This
makes, for that enemy, what players touch:

- the **climbing surface**, from the skin's model;
- the **body** that pushes players, and the **hitboxes** they hit, from the
  skin's shape;
- which of the enemy's **body parts** each hitbox counts as.

Pick an enemy whose size and fighting suit your monster: its AI and the way it
moves stay the base's. One model can fit several enemies; **Remove** takes one
away again.

## 4. Put it on in Forge Studio

Start the game from the launcher again, so it loads the new files. Then:

1. In Forge Studio, open your enemy (its base is the enemy you added), or make
   a new one.
2. Go to **Look**, **Shape**. Under **Skin**, the list **Models of this package
   with their own skeleton and animations** has yours. "fits" means you did Add
   enemy for this enemy; "no hitboxes yet" means you didn't.
3. Click it. A new test body comes, wearing the skin.

## 5. The Skin menu

Click **Skin** in the top bar. It says what the skin shows while the base does
its own things:

- **Standing and moving**: **Standing**, then a row each for **Walking**,
  **Running**, **Dashing**, **Backward** and **Sideways**. The base's own pace
  picks the row, and its **Speed** sets how fast the body moves with that
  animation, so the feet match the ground.
- **Reactions**: when the base is hit, knocked down, gets up or dies. A group's
  animation plays for all its reactions; open the group to set one of its
  reactions on its own. A **Filler** says what shows when your animation is
  shorter than the base's reaction.
- **Body parts**: for each of the skin's hitboxes, which of the base's parts it
  counts as: whose HP it takes, its weak spot, its reactions. "automatic" is
  the nearest part. Point at a row to see that hitbox on the test body.

  For example, a skin on a Drake: its hitbox **Head to Neck4** (it runs between
  the skin's bones Head and Neck4) shows "(automatic: neck, belly)", because
  the Drake's neck and belly are nearest. Pick **head**, and hits there count
  as hits on the Drake's head: they take its head's HP, hit its weak spot
  there, and the Drake reacts as when hit on the head. The choice holds in
  every state, also while it breathes fire or lies on the ground.

**Let it fight** makes the test body fight you with these settings, so you see
them in action.

## 6. Its attacks

Under a skin, the base's own attacks don't hit anything. Its attacks are your
moves:

1. Pick a step of one of the enemy's moves.
2. Under **Clip of this step**, click **Change clip**, then the **Skin** tab.
3. Pick an animation. The step gets its hits as hitboxes and its sounds. Change
   or remove each.

The step's **Skin clip start**, **Skin speed**, **Skin blend in** and **Repeat
while the step lasts** shape how the animation plays.

## Sounds

- **The skin's own sounds** play with its animations, at the bone they come
  from: a roar at the jaw, a step at the foot that lands.
- **The base is silent** under the skin.
- In the Skin menu, **Its sounds** under an animation's row lists that
  animation's sounds. A sound's dropdown sets the bone it plays at, wherever it
  plays.
- The sound bank shows on the launcher's **Sounds** card, named after the
  model.

## When it doesn't show

| What you see | Usually |
|---|---|
| The window doesn't offer Convert for it | Its model or motion files aren't recognized, or aren't in `client/pak/` |
| The model's row has no **Add enemy** | It wasn't converted yet: click **Convert** |
| The skin isn't in the Look menu's list | The game was started before the conversion: start it again from the launcher |
| "no hitboxes yet" | Do **Add enemy** for this enemy |
| Body parts says "Add enemy ... once more" | The hitboxes were made with an older launcher: do **Add enemy** again |
| No animations under the **Skin** tab | The test body doesn't wear the skin yet: wait for it, or click **New test body** |
| Its animations have no sounds | The sound files weren't there at Convert: put all its files in again with them, and click **Convert** |

## Moving it to another package

A converted skin can move: put its files into the other package's
`client/pak/`, in the same folders, and click **Convert** there. It points the
skin's material, hitboxes and sounds at that package's copies. The paths in your
enemies' files you change yourself, as for [any model](10-custom-models.md#how-you-name-a-file-in-the-game).

## Sharing

As with all models: every player needs your package installed, and a GitHub
release makes that one click. See [Sharing models](10-custom-models.md#sharing-models).
