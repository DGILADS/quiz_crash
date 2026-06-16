# Sprite Migration Plan

Replace all Canvas-drawn primitives with sprite assets from `assets/images/`.

## TODOs

- [x] `background_component.dart`: Replace Canvas rect with SpriteComponent using `background_stars.png` + `background_nebula.png`
- [x] `earth_component.dart`: Replace Canvas rect with SpriteComponent using `meteor_earth.png`
- [x] `meteor_component.dart`: Replace Canvas circle with Sprite using `meteor_small.png`/`meteor_large.png` + phase tinting
- [x] `explosion_component.dart`: Replace Canvas circles with SpriteAnimation using `explosion_spritesheet.png`
- [x] `particle_component.dart`: Replace Canvas circles with small sprite

## Asset Map

| File | Dimensions | Usage |
|---|---|---|
| `background_stars.png` | 800×600 | Background layer 1 |
| `background_nebula.png` | 800×600 | Background layer 2 (overlay) |
| `meteor_earth.png` | 64×64 | Earth/receiver at bottom |
| `meteor_small.png` | 32×32 | Meteor in early phases (1-3) |
| `meteor_large.png` | 96×96 | Meteor in late phases (4-5) |
| `explosion_spritesheet.png` | 512×512 | 4-frame explosion animation (128×128 each frame) |
| `meteor_explosion.png` | 512×512 | Alt explosion spritesheet |

## Success Criteria

- [x] `flutter analyze` passes with zero errors
- [x] `flutter test` passes with all 85 tests
- [x] Background renders with starfield + nebula layers
- [x] Earth renders as rock sprite instead of green rect
- [x] Meteors render as rock sprites with phase-colored tint
- [x] Explosion animates with spritesheet frames instead of circles
- [x] Game renders without visual regressions

## Final Verification Wave

- [x] F1: `flutter analyze` - zero errors
- [x] F2: `flutter test` - all 85 tests pass
