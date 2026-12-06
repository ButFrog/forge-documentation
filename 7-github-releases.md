# Downloads from GitHub

Most modes need no setup to be shared: guests get everything over the lobby.
This page is for packages with a `client/` part, meaning game files (models,
textures) or client scripts. Those never travel over the lobby, so every
player has to install them.

With a GitHub release, that's one click for your players. A guest who is
missing your package gets a **Download from GitHub** button, and the launcher
does the rest.

## What you need

- A **public** GitHub repository for your mode. The launcher downloads
  without signing in, so it can't see a private one.
- Its link as `repo` in your `package.json`, exactly in this form:

```json
"repo": "https://github.com/frog/wolf-arena"
```

That's `https://github.com/<owner>/<name>` and nothing after it.

## Make a release

Do this for every version you hand out:

1. **Export your package.** In **Forge Studio** or **Save Management**,
   **Packages**, click **Export…**. The launcher suggests the next version and
   writes it into your `package.json`. You get a zip like
   `frog-wolf_arena-1.0.1.zip`.
2. **Start a release on GitHub.** Open your repository, go to **Releases** and
   click **Draft a new release**.
3. **Tag it with the version**, with a `v` in front: `v1.0.1`. Plain `1.0.1`
   works too.
4. **Attach the exported zip.** Exactly one `.zip` per release. The "Source
   code" downloads GitHub adds on its own don't count.
5. **Publish it.**

Then host with that same version. The launcher checks that the release has
the host's game files and client scripts, so leave `client/` alone between
exporting and hosting. If you change something there, export and release a
new version.

## What your players see

When a guest picks your lobby in **Lobbies**, or is already in it, the
launcher lists the packages they're missing. Next to yours there's a
**Download from GitHub** button:

1. The launcher asks GitHub for the host's version and downloads it.
2. It shows the usual install question: who made it, where it comes from, the
   scripts it brings.
3. Once they agree, it's installed and they can join.

DD2 has to be closed for the install.

Players who have your package with other game files or client scripts than
the host's see the same button. It gets them the host's copy.

## When something goes wrong

The guest sees the reason under the button:

| Message | What to do |
|---|---|
| `frog/wolf-arena has no release 1.0.1 (tag v1.0.1).` | There's no release with that tag, or the repository is private. Make the release, or make the repository public |
| `frog/wolf-arena's release v1.0.1 has 2 .zip files; a package release has exactly one.` | Remove the extra zip from the release |
| `The author's release 1.0.1 differs from the host's copy of frog/wolf_arena.` | The host's `client/` changed after the release. Export a new version and release it |
| `GitHub could not be reached: ...` | The guest's internet, or GitHub itself. Try again later |
| `The package names no download; ask the host for its zip.` | The package has no `repo` (or not a GitHub one) and no `nexus`. Send them the zip |

## Nexus Mods instead (or as well)

If your mode lives on Nexus Mods, add its page:

```json
"nexus": "https://www.nexusmods.com/dragonsdogma2/mods/1234"
```

Guests then get an **Open on Nexus Mods** button. The page opens in their
browser, and they download the zip and drop it onto the launcher themselves.
With both `repo` and `nexus`, they get both buttons.

## Not only for modes

The same happens for every package a session needs, not just game modes:

- the packages your mode lists in `requires`
- the packages behind story enemies and custom vocations in a story session

Give each of them its own repository and releases the same way.
