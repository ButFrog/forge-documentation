# Game enemies

The game's enemies by family, with the id `api.enemies.spawn` takes, the
game's name, and their HP on normal difficulty. A species can have several
variants (`_00`, `_01`, `_10`...): the same enemy with another look, other
equipment or more strength, as its HP shows. A Forge enemy's `base` takes the
same ids.

```lua
api.enemies.spawn("ch220001_00", spot, { tag = "wave" })   -- a Hobgoblin
```

Skeletons and human enemies (bandits, soldiers) take their stats from the game's
human enemy templates, which DD2gether reads while a mode runs, so their HP isn't
here: `api.enemies.stats(id)` tells you. If an id doesn't spawn, `spawn` returns
`nil` and the reason. Forge Studio's **New enemy** list shows what the game can
spawn right now, searchable by name or id.

Built by `tools/mode_guide/build_enemy_list.py` for game build 4.0.0.0-25290080.

## Goblin family

| Id | Name | HP |
|---|---|---|
| `ch220000_00` | Goblin | 650 |
| `ch220000_01` | Goblin | 650 |
| `ch220000_02` | Goblin | 650 |
| `ch220000_03` | Goblin | 650 |
| `ch220000_04` | Goblin | 1000 |
| `ch220000_10` | Goblin | 1400 |
| `ch220000_11` | Goblin | 1400 |
| `ch220000_12` | Goblin | 1400 |
| `ch220000_13` | Goblin | 1400 |
| `ch220000_14` | Goblin | 2300 |
| `ch220001_00` | Hobgoblin | 3500 |
| `ch220001_01` | Hobgoblin | 3500 |
| `ch220001_02` | Hobgoblin | 3500 |
| `ch220001_03` | Hobgoblin | 5500 |
| `ch220001_10` | Hobgoblin | 5500 |
| `ch220001_11` | Hobgoblin | 5500 |
| `ch220001_12` | Hobgoblin | 5500 |
| `ch220001_13` | Hobgoblin | 9000 |
| `ch220001_20` | Hobgoblin | 2000 |
| `ch220001_21` | Hobgoblin | 2000 |
| `ch220001_22` | Hobgoblin | 2000 |
| `ch220001_23` | Hobgoblin | 3000 |
| `ch220001_40` | Hobgoblin | 11000 |
| `ch220001_41` | Hobgoblin | 11000 |
| `ch220001_42` | Hobgoblin | 18000 |
| `ch220001_50` | Hobgoblin | 11000 |
| `ch220001_51` | Hobgoblin | 11000 |
| `ch220001_52` | Hobgoblin | 18000 |
| `ch220001_53` | Hobgoblin | 31000 |
| `ch220001_61` | Hobgoblin | 18000 |
| `ch220001_62` | Hobgoblin | 15000 |
| `ch220001_63` | Hobgoblin | 22000 |
| `ch220002_00` | Chopper | 2500 |
| `ch220002_01` | Chopper | 2500 |
| `ch220002_02` | Chopper | 3000 |
| `ch220002_03` | Chopper | 3500 |
| `ch220003_00` | Knacker | 3700 |
| `ch220003_03` | Knacker | 5700 |
| `ch220005_00` | Bugaboo | 18000 |
| `ch220005_01` | Bugaboo | 18000 |

## Saurian family

| Id | Name | HP |
|---|---|---|
| `ch221000_00` | Saurian | 7600 |
| `ch221001_00` | Asp | 15000 |
| `ch221001_50` | Asp | 20000 |
| `ch221001_60` | Asp | 30000 |
| `ch221002_00` | Rattler | 15000 |
| `ch221002_20` | Rattler | 4000 |
| `ch221002_50` | Rattler | 30000 |
| `ch221003_00` | Magma Scale | 18000 |
| `ch221003_50` | Magma Scale | 15000 |
| `ch221004_00` | Serpent | 21000 |
| `ch221004_10` | Serpent | 21000 |
| `ch221004_50` | Serpent | 45000 |
| `ch221004_60` | Serpent | 23000 |
| `ch221006` | Nokken | 25000 |

## Harpy family

| Id | Name | HP |
|---|---|---|
| `ch222000_00` | Harpy | 970 |
| `ch222001_00` | Venin Harpy | 3000 |
| `ch222001_50` | Venin Harpy | 8000 |
| `ch222001_60` | Venin Harpy | 14000 |
| `ch222002_00` | Gore Harpy | 8000 |
| `ch222002_50` | Gore Harpy | 15000 |
| `ch222003_00` | Succubus | 6500 |
| `ch222003_20` | Succubus | 2000 |
| `ch222003_50` | Succubus | 16000 |
| `ch222003_60` | Succubus | 13000 |
| `ch222005_00` | Aethon | 22000 |
| `ch222006_00` | Draug | 150000 |

## Wolf family

| Id | Name | HP |
|---|---|---|
| `ch223000_00` | Wolf | 1600 |
| `ch223001_00` | Redwolf | 4000 |
| `ch223001_01` | Redwolf | 5500 |
| `ch223002_00` | Blackdog | 1000 |
| `ch223003_00` | Direwolf | 15000 |
| `ch223003_90` | Direwolf | 15000 |
| `ch223004_00` | Blackdog | 150000 |

## Slime family

| Id | Name | HP |
|---|---|---|
| `ch224000_00` | Slime | 2500 |
| `ch224001_00` | Ooze | 3000 |
| `ch224002_00` | Sludge | 3700 |
| `ch224002_10` | Sludge | 3700 |
| `ch224003_00` | Blob | 17000 |

## Phantom family

| Id | Name | HP |
|---|---|---|
| `ch225000_00` | Phantom | 1000 |
| `ch225001_00` | Phantasm | 1800 |
| `ch225001_60` | Phantasm | 10000 |
| `ch225002_00` | Specter | 8500 |
| `ch225003_00` | Wisp | 15000 |
| `ch225003_10` | Wisp | 15000 |

## Skeleton family

| Id | Name | HP |
|---|---|---|
| `ch226000_00` | Skeleton |  |
| `ch226000_01` | Skeleton |  |
| `ch226001_01` | Skeleton |  |
| `ch226001_03` | Skeleton |  |
| `ch226001_05` | Skeleton |  |
| `ch226001_06` | Skeleton |  |
| `ch226001_51` | Skeleton |  |
| `ch226001_53` | Skeleton |  |
| `ch226001_55` | Skeleton |  |
| `ch226001_56` | Skeleton |  |
| `ch226002_01` | Skeleton |  |
| `ch226002_03` | Skeleton |  |
| `ch226002_05` | Skeleton |  |
| `ch226002_06` | Skeleton |  |
| `ch226002_51` | Skeleton |  |
| `ch226002_53` | Skeleton |  |
| `ch226002_55` | Skeleton |  |
| `ch226002_56` | Skeleton |  |
| `ch226002_61` | Skeleton |  |
| `ch226002_63` | Skeleton |  |
| `ch226002_65` | Skeleton |  |
| `ch226002_66` | Skeleton |  |
| `ch226003_00` | Skeleton Lord |  |
| `ch226003_50` | Skeleton Lord |  |
| `ch226003_60` | Skeleton Lord |  |

## Lich family

| Id | Name | HP |
|---|---|---|
| `ch227000_00` | Lich | 48000 |
| `ch227000_10` | Lich | 48000 |
| `ch227001_00` | Wight | 76500 |
| `ch227001_50` | Wight | 140000 |
| `ch227002_00` | Barbatos | 150000 |
| `ch227002_10` | Barbatos | 276000 |
| `ch227002_20` | Barbatos | 9000 |
| `ch227003_00` | Death | 666666 |
| `ch227003_10` | Death | 666666 |

## Undead family

| Id | Name | HP |
|---|---|---|
| `ch228000_00` | Undead | 1500 |
| `ch228000_01` | Undead | 1800 |
| `ch228000_50` | Undead | 16000 |
| `ch228000_51` | Undead | 16000 |
| `ch228001_00` | Undead | 1500 |
| `ch228001_01` | Undead | 1800 |
| `ch228001_50` | Undead | 16000 |
| `ch228001_51` | Undead | 16000 |
| `ch228002_00` | Stout Undead | 2500 |
| `ch228002_50` | Stout Undead | 30000 |
| `ch228002_60` | Stout Undead | 15000 |

## Dullahan family

| Id | Name | HP |
|---|---|---|
| `ch229000_00` | Dullahan | 120000 |
| `ch229000_50` | Dullahan | 360000 |
| `ch229000_60` | Dullahan | 200000 |

## Humans

| Id | Name | HP |
|---|---|---|
| `ch230000_01` | Rogue |  |
| `ch230000_02` | Rogue |  |
| `ch230000_03` | Rogue |  |
| `ch230000_04` | Rogue |  |
| `ch230001_01` | Lost Mercenary |  |
| `ch230001_02` | Lost Mercenary |  |
| `ch230001_03` | Lost Mercenary |  |
| `ch230001_04` | Lost Mercenary |  |
| `ch230001_05` | Lost Mercenary |  |
| `ch230001_06` | Lost Mercenary |  |
| `ch230002_01` | Lost Mercenary |  |
| `ch230002_02` | Lost Mercenary |  |
| `ch230002_03` | Lost Mercenary |  |
| `ch230002_04` | Lost Mercenary |  |
| `ch230002_05` | Lost Mercenary |  |
| `ch230002_06` | Lost Mercenary |  |
| `ch230004_01` | Beorcan |  |
| `ch230004_02` | Beorcan |  |
| `ch230004_04` | Beorcan |  |
| `ch230004_05` | Beorcan |  |
| `ch230004_06` | Beorcan |  |
| `ch230004_07` | Beorcan |  |
| `ch230005_01` | Straggler |  |
| `ch230005_05` | Straggler |  |
| `ch230006_01` | (no game name) |  |
| `ch230012_02` | Coral Snake |  |
| `ch230012_04` | Coral Snake |  |
| `ch230100_04` | Scavenger |  |

## Ghoul family

| Id | Name | HP |
|---|---|---|
| `ch231000_00` | Ghoul | 10000 |

## Cyclops family

| Id | Name | HP |
|---|---|---|
| `ch250000_00` | Cyclops | 40000 |
| `ch250000_01` | Cyclops | 40000 |
| `ch250000_02` | Cyclops | 78000 |
| `ch250000_10` | Cyclops | 40000 |
| `ch250000_11` | Cyclops | 40000 |
| `ch250000_12` | Cyclops | 40000 |
| `ch250000_20` | Cyclops | 78000 |
| `ch250000_21` | Cyclops | 78000 |
| `ch250000_22` | Cyclops | 78000 |
| `ch250000_32` | Cyclops | 78000 |
| `ch250000_51` | Cyclops | 120000 |
| `ch250000_52` | Cyclops | 120000 |
| `ch250001_00` | Norgan Giant | 240000 |
| `ch250001_01` | Norgan Giant | 240000 |
| `ch250002_00` | Blemmyae | 300000 |
| `ch250002_01` | Blemmyae | 300000 |

## Ogre family

| Id | Name | HP |
|---|---|---|
| `ch251000_00` | Ogre | 75000 |
| `ch251000_50` | Ogre | 120000 |
| `ch251001_00` | Grim Ogre | 120000 |
| `ch251001_50` | Grim Ogre | 200000 |
| `ch251002_00` | Snowfoot | 240000 |

## Golem family

| Id | Name | HP |
|---|---|---|
| `ch252000_00` | Golem | 22000 |
| `ch252000_01` | Golem | 30000 |
| `ch252000_02` | Golem | 38000 |
| `ch252000_03` | Golem | 59800 |
| `ch252000_13` | Golem | 59800 |

## Griffin family

| Id | Name | HP |
|---|---|---|
| `ch253000_00` | Griffin | 105000 |
| `ch253000_50` | Griffin | 140000 |
| `ch253000_60` | Griffin | 300000 |
| `ch253001_00` | Sphinx | 130000 |
| `ch253001_50` | Sphinx | 130000 |
| `ch253001_60` | Sphinx | 130000 |
| `ch253010_00` | Vermund Purgener | 96000 |
| `ch253011_00` | Island Encampment Purgener | 64000 |
| `ch253012_00` | Gagana | 250000 |

## Chimera family

| Id | Name | HP |
|---|---|---|
| `ch254000_00` | Chimera | 80000 |
| `ch254000_40` | Chimera | 200000 |
| `ch254000_50` | Chimera | 200000 |
| `ch254001_00` | Gorechimera | 120000 |
| `ch254001_50` | Gorechimera | 180000 |
| `ch254001_60` | Gorechimera | 180000 |

## Medusa family

| Id | Name | HP |
|---|---|---|
| `ch255000_00` | Medusa | 30000 |
| `ch255000_01` | Medusa | 100000 |
| `ch255000_11` | Medusa | 200000 |
| `ch255000_90` | Medusa | 100000 |
| `ch255010_00` | Sacred Arbor Purgener | 96000 |
| `ch255011_00` | Volcanic Island Purgener | 70000 |

## Minotaur family

| Id | Name | HP |
|---|---|---|
| `ch256000_00` | Minotaur | 55000 |
| `ch256000_10` | Minotaur | 55000 |
| `ch256000_50` | Minotaur | 100000 |
| `ch256001_00` | Goreminotaur | 55000 |
| `ch256001_50` | Goreminotaur | 192000 |
| `ch256001_60` | Goreminotaur | 240000 |

## Drake family

| Id | Name | HP |
|---|---|---|
| `ch257000_00` | Drake | 100000 |
| `ch257000_50` | Drake | 270000 |
| `ch257001_00` | Lesser Dragon | 100000 |
| `ch257001_50` | Lesser Dragon | 240000 |
| `ch257003_00` | Fimbl | 240000 |
| `ch257003_10` | Fimbl | 240000 |

## Dragon family

| Id | Name | HP |
|---|---|---|
| `ch258000_00` | Dragon | 189000 |
| `ch258000_10` | Dragon | 189000 |
| `ch258000_20` | Dragon | 189000 |
| `ch258000_30` | Dragon | 189000 |
| `ch258001_00` | Nex | 1000 |
| `ch258002_00` | Fallen Dragon | 500000 |
| `ch258002_10` | Fallen Dragon | 500000 |
| `ch258002_20` | Fallen Dragon | 500000 |
| `ch258002_30` | Fallen Dragon | 400000 |

## Talos family

| Id | Name | HP |
|---|---|---|
| `ch259000_00` | Talos | 256000 |
| `ch259000_90` | Talos | 256000 |
| `ch259000_91` | Talos | 256000 |

## Garm family

| Id | Name | HP |
|---|---|---|
| `ch260000_00` | Garm | 50000 |
| `ch260000_10` | Garm | 50000 |
| `ch260000_50` | Garm | 120000 |
| `ch260001_00` | Warg | 35000 |
| `ch260001_60` | Warg | 20000 |

## Lesser Demon family

| Id | Name | HP |
|---|---|---|
| `ch261000_00` | Lesser Demon | 260000 |
| `ch261000_01` | Lesser Demon | 240000 |
| `ch261000_02` | Lesser Demon | 300000 |
| `ch261001_00` | Satanachia | 427330 |
| `ch261001_10` | Satanachia | 619000 |

## Evil Eye family

| Id | Name | HP |
|---|---|---|
| `ch270000_00` | Evil Eye | 500000 |
| `ch270011_00` | (no game name) | 37500 |
| `ch270012_00` | (no game name) | 37500 |
| `ch270013_00` | (no game name) | 37500 |
| `ch270014_00` | (no game name) | 37500 |
| `ch270021_00` | (no game name) | 15000 |
| `ch270022_00` | (no game name) | 15000 |
| `ch270023_00` | (no game name) | 15000 |
| `ch270024_00` | (no game name) | 15000 |
| `ch270025_00` | (no game name) | 15000 |
| `ch270026_00` | (no game name) | 15000 |
| `ch270027_00` | (no game name) | 15000 |
| `ch270028_00` | (no game name) | 15000 |
| `ch270029_00` | (no game name) | 15000 |
| `ch270030_00` | (no game name) | 15000 |
| `ch270031_00` | (no game name) | 15000 |
| `ch270032_00` | (no game name) | 15000 |

## Vile Eye family

| Id | Name | HP |
|---|---|---|
| `ch271000_00` | Vile Eye | 8000 |

## ch272 family

| Id | Name | HP |
|---|---|---|
| `ch272000_00` | (no game name) | 13000 |
| `ch272001_00` | (no game name) | 8000 |
| `ch272002_00` | (no game name) | 8000 |

## Animals

| Id | Name | HP |
|---|---|---|
| `ch299003_A_00` | Ox | 700 |
| `ch299003_A_10` | Ox | 700 |
| `ch299003_A_11` | Ox | 700 |
| `ch299003_A_12` | Ox | 700 |
| `ch299003_A_13` | Ox | 700 |
| `ch299003_A_14` | Ox | 700 |
| `ch299003_A_15` | Ox | 700 |
| `ch299003_A_20` | Ox | 700 |
| `ch299003_A_21` | Ox | 700 |
| `ch299003_A_22` | Ox | 700 |
| `ch299003_A_30` | Ox | 700 |
| `ch299003_A_31` | Ox | 700 |
| `ch299003_A_32` | Ox | 700 |
| `ch299003_A_40` | Ox | 700 |
| `ch299003_A_50` | Ox | 700 |
| `ch299003_A_51` | Ox | 700 |
| `ch299003_A_52` | Ox | 700 |
| `ch299003_A_60` | Ox | 700 |
| `ch299003_A_61` | Ox | 700 |
| `ch299003_A_62` | Ox | 700 |
| `ch299003_B_00` | Ox | 700 |
| `ch299010_A_00` | Stag | 250 |
| `ch299011_A_00` | Doe | 250 |
| `ch299020_A_00` | Goat | 250 |
| `ch299020_B_00` | Goat | 250 |
| `ch299030_A_00` | Pig | 490 |
| `ch299031_A_00` | Wild Boar | 490 |
| `ch299031_B_00` | Wild Boar | 490 |
| `ch299200_A_00` | Rabbit | 1 |
| `ch299200_A_10` | Rabbit | 1 |
| `ch299200_B_00` | Rabbit | 1 |
| `ch299210_A_00` | Rat | 1 |
| `ch299220_A_00` | Rooster | 1 |
| `ch299221_A_00` | Chicken | 1 |
| `ch299230_A_00` | Leapworm | 1 |
| `ch299240_A_00` | Spider | 1 |
| `ch299400_A_00` | Bat | 1 |
| `ch299410_A_00` | Crow | 1 |
| `ch299420_A_00` | Seabird | 1 |
| `ch299430_A_00` | Bird | 1 |
