# The camera's see-through house

A house or awning between the camera and a cat turns pale, and solid again when it hides nobody.

    const Veil := preload("res://game/camera/veil.gd")
    var veil := Veil.new()
    add_child(veil)                       # once, in _ready
    veil.watch(cam, cat, dressed)         # once for each town: in day(), after cam, cat and dressed are made
    veil.also = [bodies]                  # other cats that must stay seen in a fight; [] when it ends

    veil.look_from(camera, [bodies])      # a film: through its own camera, at its own cats, until the next watch()

`watch` empties `also`. Call it once for each dressed town: a second call on the same one finds no houses. A hidden or freed body is left out. `day()` removes and frees every node it made, so
add `veil` in `_ready` (before `day`), not inside `day`.

`watch` changes the dressed town: it cuts each house's walls and roof out of the two shared meshes into
meshes of its own, with the same material. Ghost silhouettes are not touched.

Test: `godot --headless --fixed-fps 60 --path . --script res://game/camera/selftest.gd`
