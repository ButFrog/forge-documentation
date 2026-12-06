# Your own animations

An enemy of yours can play animations from your package: a moveset another
modder made for Dragon's Dogma 2, or your own. This page shows which files
work, where they go and how a move plays them in Forge Studio.

Making the animations themselves happens outside the game. This page covers
what DD2gether needs.

<!-- Owner: name the tools you use to make or edit DD2 motion lists. -->

## What works

The animations have to be made for the skeleton of the enemy's base:

- **A human base** (a bandit, a mercenary) takes animations made for the
  game's human skeleton. Every human enemy has that skeleton, so a human
  moveset fits all of them.
- **A monster base** takes animations made for its own skeleton: a Cyclops'
  for a Cyclops.

The Wolf Knight in Otherworld Trials is one: its own animations on a
mercenary's body.

Animations come as a **motion list**, one file with many animations in it.
Use the version the game uses today:

| File | Ends with |
|---|---|
| Motion list | `.motlist.1057` |

Not yet:

- A motion list from before the game's update ends in `.motlist.751`. It
  doesn't play yet.
- Animations from other games (Mixamo, Unity, Unreal) need converting to the
  game's skeleton first. The launcher can't do that yet.

## Where the files go

Into your package's `client/pak/`, as models do. Folders inside are fine:

```
<author>/<name>/
    package.json
    client/
        pak/
            knight/
                knight_moves.motlist.1057
```

**Another modder's moveset:** ask its author first and credit them in your
package (see [Licenses](1-first-mode.md#licenses)). Put its `.pak` or its
extracted folder into `client/pak/` and click **Convert** on the launcher's
Models card, as for [another modder's model](10-custom-models.md#another-modders-model).

The launcher lists your package's motion lists when it starts Forge Studio.
After adding one, start Forge Studio again.

## Using them in a move

1. In Forge Studio, open your enemy and pick a step of one of its moves.
2. Under **Clip of this step**, click **Change clip**, or **New step** for a
   new step after it. The animation browser opens on the right.
3. Click **Add animations from...** and pick **This package: knight_moves**
   (your file's name).
4. Its animations are in the browser now. Pick one: the test body plays it,
   so you see it before you use it.

The enemy's file remembers the motion list, so you do this once per list.
Every move of the enemy can use its animations.

## When it doesn't show

| What you see | Usually |
|---|---|
| "This package: ..." isn't offered | The file isn't in `client/pak/`, or Forge Studio was started before it was there: start it again |
| Offered, but no animations in it | It's an older motion list (`.motlist.751`) |
| The body twists, stretches or freezes | The animations were made for another skeleton than the base's |
