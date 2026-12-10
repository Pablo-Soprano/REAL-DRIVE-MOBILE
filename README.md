# REAL DRIVE MOBILE v4.0

A Godot 4.4 Android-oriented 3D driving simulator prototype.

## Included in this source project
- 3D road environment, trees, buildings and directional lighting
- Realistic generic sedan GLB asset downloaded during GitHub Actions build (CC0 1.0)
- Four VehicleWheel3D physics wheel nodes (the source GLB is a static mesh; wheel animation/rigging is not included)
- Chase and cockpit camera switching
- Touch controls for steering, throttle, brake and handbrake
- Speed, gear, RPM and damage HUD
- Simple traffic vehicles
- Basic rain toggle and headlight toggle
- Basic garage selection and vehicle color changes
- VehicleBody3D handling parameters and a basic damage value hook
- Android export preset and GitHub Actions workflow

## Important limitations
This is a playable prototype foundation, not a BeamNG.drive equivalent.
The included build workflow downloads one generic realistic sedan GLB from Mint under CC0 1.0. It has 19,326 triangles and 3 embedded textures. It is NOT an official BMW/Mercedes/Audi model, and must not be marketed as one. The GLB is a static single-mesh asset; its wheels are not separately rigged or animated.
There is no true soft-body node deformation, full open-world map, professional audio library,
or validated real-world vehicle simulation in this version. VehicleBody3D is a simplified
vehicle physics system. Add only models whose license explicitly permits game redistribution.
Do not use trademarked manufacturer badges/logos without permission.

## Add licensed 3D vehicles
Put `.glb` or `.gltf` files you have permission to redistribute into `assets/cars/`.
Keep the original license text and attribution in `assets/cars/LICENSES.md`.
The current placeholder vehicle remains active until a model is explicitly instanced in a scene.

## Run in Godot
1. Open this folder in Godot 4.4.x.
2. Open `scenes/Main.tscn`.
3. Press Play.
4. For Android export, install Android build template and configure Android SDK/JDK in Editor Settings.

## GitHub
Push the whole project to a repository. The workflow in `.github/workflows/android-apk.yml`
is configured to install Godot and run an Android export. GitHub Actions may require repository
configuration for Android SDK / export templates depending on runner image and Godot release.
Check the Actions log if export fails.

## Mobile performance
Use Compatibility renderer, reduce shadow quality, and lower resolution scale on mid-range phones.
The project targets mobile-friendly visuals rather than Ultra PC rendering.
