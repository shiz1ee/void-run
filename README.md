# VOID//RUN

> Not everything that guides you wants you to escape.

A first-person, narrative-driven sci-fi adventure built with Godot.

Explore the mysterious AETHER research facility,
restore its systems, solve environmental puzzles,
and uncover the truth behind the incident.

## Development Status

Currently in active development.
Indie game

#Tech Stack
- Godot 4.7
- GDScript
- Forward+ 
- Jolt Physics

## Optional third-party assets

Void//Run uses the Sci Fi Mobile Teleporter
by Sousinho Games, available on Fab.

The original licensed asset is not included in this repository.

The game uses the fallback geometry when the asset is unavailable

To install it locally:

1. Obtain the asset from its official Fab listing. [https://www.fab.com/listings/9bf985db-2555-4e80-87c7-47fba948afac?utm_source=chatgpt.com]
2. Extract the glTF files into
   assets/third_party/fab/teleporter/.
3. Import the model in Godot.
4. Create teleporter_visual.tscn in that folder.
5. Instance the model under a Node3D root named
   TeleporterVisual, using the tested movel transform.
6. Generate a physiscs collision fro the main platform mesh,
   excluding the decorative cables.
7. add the actual size 
