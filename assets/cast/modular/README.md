# Modular 3D Character Garments & Head Props (`.glb` Drop-In)

Place optional external `.glb` 3D models here (rigged to the 17-bone skeleton in `scripts/cast_rig.gd` for garments, or static meshes for head props mounted on `Head` bone `BoneAttachment3D` `bone_idx = 4`).

`scripts/modular_mesh_builder_v.gd` automatically detects and loads any `.glb` present in this folder, and falls back to procedural skinned meshes when a file is absent.

## Expected Filenames
- **Shirts (`BODY`):** `shirt_tee.glb`, `shirt_panjabi.glb`, `shirt_jacket.glb`, `shirt_coat.glb`
- **Pants (`PANTS`):** `pants_jeans.glb`, `pants_cargo.glb`, `pants_joggers.glb`
- **Shoes (`SHOES`):** `shoes_sneaker.glb`, `shoes_sandal.glb`, `shoes_boot.glb`
- **Caps (`CAP`):** `cap_baseball.glb`, `cap_hat.glb`, `cap_helmet.glb`
- **Glasses (`GLASSES`):** `glasses_shades.glb`, `glasses_goggles.glb`, `glasses_visor.glb`
