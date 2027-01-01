# Modular 3D Character Garments & Head Props (`.glb` Drop-In)

Place optional external `.glb` 3D models here (rigged to the 17-bone skeleton in `scripts/cast_rig.gd` for garments, or static meshes for head props mounted on `Head` bone `BoneAttachment3D` `bone_idx = 4`).

`scripts/modular_mesh_builder_v.gd` automatically detects and loads any `.glb` present in this folder, and falls back to procedural skinned meshes when a file is absent.

## Expected Filenames
- **Shirts (`BODY`):** `shirt_tee.glb`, `shirt_panjabi.glb`, `shirt_jacket.glb`, `shirt_coat.glb`
- **Pants (`PANTS`):** `pants_jeans.glb`, `pants_cargo.glb`, `pants_joggers.glb`
- **Shoes (`SHOES`):** `shoes_sneaker.glb`, `shoes_sandal.glb`, `shoes_boot.glb`
- **Caps (`CAP`):** `cap_baseball.glb`, `cap_hat.glb`, `cap_helmet.glb`
- **Glasses (`GLASSES`):** `glasses_shades.glb`, `glasses_goggles.glb`, `glasses_visor.glb`

## Optional playable RAN starter outfit

Use the following **separate** files in `res://assets/cast/modular/ran/`. This directory is private to the playable RAN profile, not the other cast or crowd.

| File | Binding |
|---|---|
| ran_body.glb | 17-bind body including hair, face and fitted opaque base layers |
| shirt_tee.glb | 17-bind top |
| pants_jeans.glb | 17-bind bottoms |
| shoes_sneaker.glb | 17-bind pair |
| cap_baseball.glb | Optional static mesh in Head-local space |

Each file must import as one ArrayMesh with identity transforms, triangle surfaces, normals, UV0 and embedded materials. Use metres, +Y up, -Z forward. Skin bind order must match JOINTS in cast_rig.gd, with the exact parent hierarchy, identity rest rotations, REST positions and corresponding inverse bind matrices. Supply four normalized weights per vertex. Do not export cameras, scripts, extra skeletons or animations.

The default near outfit activates only after all four skinned parts validate. If a required part fails, the original clothed character remains active. The optional cap can fail independently. Other kits, custom garment selections and more distant LODs use the existing look. An explicit headwear selection supersedes the starter cap. Restart after importing new art to clear the process cache. No external art is bundled here.

For shared headwear the builder accepts cap_baseball.glb and retains the older cap_cap.glb alias. The catalogue token remains cap.

Test after import with the default RAN kit. Check head and wrist attachments, walk, crouch, jump, driving and seated poses, then swap clothing, change characters and vary camera distance. Check for gaps, double layers and frame time on Android before release.
