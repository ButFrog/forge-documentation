# Sharing your mode

## Playing together

The easy way needs nothing at all: host your mode, and friends who join get it
downloaded by the launcher. That's how most people will play it.

## Handing it out

To let others host your mode, or to put it on Nexus Mods or GitHub, export it
as a zip:

1. Find your package in **Forge Studio** or **Save Management**, **Packages**.
2. Click **Export…**
3. Check the version (the launcher suggests the next one) and save.

You get a file like `frog-first_wave-1.0.1.zip`.

## Installing one

Players drop the zip onto the launcher window, or click **Install package…**
in **Save Management**, **Packages**. Before anything is installed, the
launcher shows what's inside: who made it, where it comes from, and which
scripts it brings. It also reminds them to install only packages from authors
they trust.

## Make it look good

A few fields in `package.json` make your mode's card on the Play tab:

```json
"description": { "en": "Three waves of wolves, then the pack leader." },
"thumbnail": "thumbnail.png",
"authors": [ "frog" ],
"credits": [ { "name": "Mia", "for": "testing" } ],
"licenses": [ { "for": "the howls", "license": "CC BY 4.0", "author": "Some Musician" } ],
"repo": "https://github.com/frog/wolf-arena"
```

The thumbnail is a PNG or JPG inside your package. Square works best. You
have to name it in `thumbnail`: a file alone isn't picked up. The
[first mode](1-first-mode.md#4-give-it-a-card) walks through the picture,
credits and licenses.

## Versions

Bump `version` every time you hand out a new zip (the export does it for you).
When a guest has another version than the host, the launcher downloads the
host's copy for that session, so nobody plays mismatched rules.

## Open or closed

By default a package is **closed**: guests who join get your enemies and
settings, but not your scripts. Only people who installed your zip can host
it.

Set `"distribution": "open"` to let guests keep your mode and host it
themselves. The scripts travel with it then.

## Building on other packages

Your mode can build on someone else's package, for example a library of
models your enemies wear. It goes inside your package and into your zip, so
players get everything in one download. See [Libraries](8-libraries.md).

## Game files and client scripts

Some modes need more than rules: new models, textures, or a script that runs on
every player's game. Those go into a `client/` folder in your package:

```
client/
    pak/          game files (models, textures...)
    scripts/
        init.lua  runs on every player's game during your mode
```

What a client script can do is on [Client scripts](9-client-scripts.md);
models and their files are on [Your own models](10-custom-models.md).

Players need these installed themselves: they aren't sent over the lobby. If
your `repo` is a GitHub repository with a release for each version, guests
who are missing them get a **Download from GitHub** button. Setting that up
takes a few minutes: see [Downloads from GitHub](7-github-releases.md).

### Your mode runs without other mods

While a game mode runs, the launcher switches off every player's other mods:
other paks, loose files, REFramework scripts and plugins. It asks them first
and puts everything back when the game closes. That way everyone plays your
mode as you made it.

So your mode can't rely on another mod being there. Whatever it needs goes into
your package's `client/` folder, or into a package it requires.

