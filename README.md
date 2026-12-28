# AETHERIA

A mobile-first, anime-inspired 3D fantasy RPG prototype built with Godot 4.

## Playable foundation
- Low-poly grassland, village square, trees and houses
- Third-person player with keyboard and mobile touch movement
- NPC Mira and starter quest dialogue
- Slime enemies with proximity AI and attack/defeat loop
- XP, levels and gold reward counters
- Daylight cycle and on-screen HUD
- Android export preset and GitHub Actions workflow

## Controls
- PC: WASD to move, Shift to run, Space to jump
- Mobile: on-screen directional buttons, ATTACK and TALK / USE

Open this repository with Godot 4.3 or newer. The main scene is Main.tscn.

## Build verification
The Android workflow is configured to export a debug APK and upload it as a GitHub Actions artifact. The APK is not considered ready until the workflow succeeds and the artifact is confirmed.

## Next development milestones
1. Replace placeholder capsules with optimized character models and animations
2. Add enemy attacks, player damage, healing and boss encounter
3. Complete quest progression, inventory, equipment and save slots
4. Expand the world with regions, dungeons, NPC schedules and audio
5. Profile on Android and tune graphics presets for low-memory phones
