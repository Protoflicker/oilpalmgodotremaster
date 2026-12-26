# Plantation

![A foreman's house on a hill at night, with light on the lower veranda](gambar/rumah.jpg)

You are nineteen. Since 1998 your father has sent home a letter and some money on the first of each month, from an oil palm estate in Sumatra. This month's letter is written to somebody called Ratna. You take the evening bus to Sei Ranggas to ask him about it.

The estate closed years ago. An old foreman still lives there. At dusk he lights fourteen lamps in the empty barracks, then he cooks for fifteen. If he catches you he walks you back to the guard hut at the gate.

Plantation is a first-person game about getting into that house and finding out who writes the letters. It has six chapters, five days from other years that you play yourself, and three endings. All of it is in English and Indonesian.

| ![A long table with fourteen plates, seen through a window](gambar/makan.jpg) | ![Workers at a stage with a guitarist in the evening sun](gambar/pesta.jpg) |
|---|---|

## Play it

1. Get [Godot 4.6.3](https://godotengine.org/download/archive/4.6.3-stable/), the standard build.
2. Clone this repository and open `project.godot`. The first import takes a few minutes.
3. Press F5.

| Key | What it does |
|---|---|
| W A S D, mouse | Walk, look around |
| Shift, Ctrl, Space | Run, crouch, jump or climb |
| E | Use, take, open, hide |
| Q | Throw a pebble |
| 1 | Take out the slingshot, once you've found it |
| F | Torch |
| G | Put down what you're carrying |
| Tab | Bag: what you know, phone, papers, people, map |
| Esc | Pause |

You can change the keys in Settings. Gamepads have buttons assigned too, but nobody has tried the game with a real one yet.

## Work on it

- [RUMAH_MANDOR.md](RUMAH_MANDOR.md) has the whole story, the map, the foreman's evening, and where to find things in the code. It is in Indonesian and spoils everything.
- [ARAH_SENI.md](ARAH_SENI.md) has the rules for the art and explains how to make models. It is in Indonesian too.
- `art_src/` holds the Python scripts that make the models, fonts and sounds.

In an earlier version you harvested fruit against a clock in four levels. That version is in the git history, up to commit `bb26532`.

## Licences

The project includes two add-ons, both under the MIT licence: SimpleGrassTextured by IcterusGames and GLTF2MeshLib by Zincles. The `LICENSE` file in this folder is the one for GLTF2MeshLib. The Colorfiction fonts in `FONT/` have their own licence file.
