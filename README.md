# Driving Game

A 3D iPad driving simulator game with game controller support, similar to City Car Driving.

## Features
- 3D driving simulation with realistic physics using SceneKit.
- Manual transmission with 5 gears, shifted using right stick (up to shift up, down to shift down).
- Left stick for steering.
- Left trigger for throttle (acceleration).
- Right trigger for brake.
- HUD overlay showing current gear and speed.
- Traffic cars and pedestrians with 3D models.
- Buildings and road markings for immersive environment.
- Collision detection.
- Camera follows the player's car.
- Goal: Reach the green sphere to win.
- Reset game with A button on controller.

## Controls
- Left Stick: Steer left/right.
- Right Stick: Shift gears (up/down).
- Left Trigger: Accelerate.
- Right Trigger: Brake.
- A Button: Reset game.

## Requirements
- iPad running iOS 15 or later.
- Compatible game controller (MFi or Bluetooth).

## How to Run
1. Open Xcode on macOS.
2. Create a new SwiftUI project.
3. Replace the default files with the ones in this folder.
4. Add SceneKit and GameController frameworks if not included.
5. Build and run on iPad.

Note: This implementation uses procedural 3D models. For a full game like City Car Driving, import detailed 3D models (.dae or .usdz files) for cars, environments, etc. Add sound effects, multiple levels, and advanced AI for a complete experience.