# Main room plugin

The bundled [manifest](../../../assets/manifests/default_manifest.json) selects the [scene elements](../scene_element.dart) in drawing order. Each furnishing draws at a local origin using the shared [pixel primitives](../scene_art.dart).

The [renderer](main_room_scene_renderer.dart) draws a windowless overhead room with a bed, cristal and workstation. The [layout](main_room_layout.dart) aligns the curled sprite with the mattress and routes travel clear of the hinged bottom door. [UpperSky](../../core/sprite_engine/upper_sky.dart) paints the shared city sky above the room on tall screens. See the [room design](../../../../../Documentation/Design/03-kaiju-dithered-sprite-engine.md#overhead-room-and-travel) for positions and timings.
