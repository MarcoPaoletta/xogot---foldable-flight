# Ventilador central (Foldable Flight, Xogot Jam 5)

Modelo propio, hecho desde cero por codigo en Blender 5.2 (`build_fan.py`). Inspirado en el look del "pastel retro desk fan" de antoine1germ (Poly Pizza), pero sin reusar su malla: solo la jaula redonda, las aspas y el hub, sin cuello ni base.

## Archivos

| Archivo | Que es |
| :-- | :-- |
| `fan.glb` | El modelo para Godot (glTF binario). |
| `fan.blend` | Escena de Blender (incluye camara y luz de preview, que no van en el GLB). |
| `build_fan.py` | Script que genera todo: modelo, GLB, blend y previews. |
| `fan_front34.jpg`, `fan_side.jpg`, `fan_front.jpg` | Previews 1200 px. |
| `fan_preview.jpg` | Hoja con las tres vistas. |

## Partes (3 mallas, 3064 tris en total)

| Objeto | Tris | Material | Notas |
| :-- | :-- | :-- | :-- |
| `Cage` | 2344 | `Fan_Cage` (menta `#A6EBC9`) | Aro, rejilla frontal y trasera, carcasa chica del motor atras. Estatico. |
| `Blades` | 560 | `Fan_Blades` (crema `#FFF0C8`) | 5 aspas. Origen exacto en el centro de giro. |
| `Hub` | 160 | `Fan_Hub` (coral `#FF8E8E`) | Tapa central, hija de `Blades` (gira con ellas). |

Escala real: diametro 1,01 m, origen de todo en el centro del ventilador (0, 0, 0). Profundidad total 0,27 m.

## Ejes

* **El viento sale hacia +Z en Godot** (`Vector3.MODEL_FRONT`, la cara que mira a la camara por defecto de un modelo importado). En Blender es hacia -Y.
* **Las aspas giran sobre el eje Z local de `Blades`** en Godot (Y en Blender).
* Para que el ventilador sople hacia el avion: ubicalo detras y abajo y usa `look_at(avion.global_position, Vector3.UP, true)` (el `true` usa +Z como frente).

## Girar en Godot

Instancia `fan.glb` y en `_process`:

```gdscript
$Fan/Blades.rotate_z(spin_speed * delta)  # spin_speed en rad/s, ej. 25.0 prendido, 0 apagado
```

Para un arranque lindo, interpola `spin_speed` con un Tween de 0 a 25 en 0,4 s. Si el giro se ve al reves respecto del viento, invierte el signo.

## Cambiar colores o parametros

* **Colores en Godot sin tocar el modelo:** cada material tiene nombre (`Fan_Cage`, `Fan_Blades`, `Fan_Hub`), asi que se pueden pisar en el import (Advanced Import Settings, pestaña Materials) o con `set_surface_override_material(0, mat)` sobre `Cage`, `Blades` o `Hub`.
* **Regenerar el modelo:** edita el bloque `PARAMETROS` arriba de `build_fan.py` (colores, `BLADE_COUNT`, `FRONT_WIRES`, `BACK_WIRES`, `WIRE_THICKNESS`, `RIM_THICKNESS`, profundidad de los domos, inclinacion de las aspas) y corre:

```
"D:\Blender\blender.exe" -b -P build_fan.py
```

Rehace `fan.glb`, `fan.blend` y los tres previews. La hoja `fan_preview.jpg` se arma aparte con PIL juntando los tres JPG.

## Licencia

Modelo original hecho por nosotros (Letta Corporation), inspirado en la referencia. No requiere credito. El modelo de antoine1germ (CC-BY 3.0) no se usa ni se distribuye, asi que su linea de credito ya no hace falta por el ventilador.
