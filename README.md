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

*Teleporter model configs*

> I thought y'all might need ts.
- Original main model dimensions: 5.787 x 2.392 x 4.149 m (XYZ)
- Original dimensions including cables: 7.817 x 2.406 x 4.693 m (XYZ)
- Visual position: (0.222, 0.064, -0.059)
- Visual rotation: (0, 0, 0)
- Visual scale: (0.70, 0.70, 0.70) [scaled it down cuz it was too big in my case]
- Collision: Static Trimesh on the main platform mesh
- Don't add collisions on the Decorative Cables
