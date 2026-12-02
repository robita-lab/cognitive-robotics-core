# Arquitectura híbrida - UDITO · Proyecto `voice_skills` (oído y voz)

> **Arquitectura híbrida** = evolución del 3T (consenso UDITO-lab, D14): 4 capas + 4 planos transversales.
> Diagrama: [`docs/Arquitectura_hibrida_UDITO_v2.png`](../../../../docs/Arquitectura_hibrida_UDITO_v2.png)

**Capa 1 · Habilidades.** Saben escuchar y hablar; no deciden nada: obedecen al C.C. ([`central_control`](../central_control/)).

| Nodo (ejecutable) | Archivo | Hace |
|-------------------|---------|------|
| `udito_stt` (`stt_node`) | `voice_skills/stt_node.py` | Micrófono → Whisper → texto (`/udito/stt/text`). Modo «mantén para hablar» o escucha continua |
| `udito_tts` (`tts_node`) | `voice_skills/tts_node.py` | Recibe `/udito/tts/say`, habla con Piper, envía a la cara el volumen del audio (boca sincronizada) y avisa en `/udito/tts/done` |

## De qué depende

| Pieza | Dónde |
|-------|-------|
| Whisper (oído) | `01_SERVICES/stt-engine/` |
| Piper (voz) y su configuración | `01_SERVICES/tts-engine/` · `config/tts_config.json` |
| Voz con emociones, volumen y reproducción | `01_SERVICES/voice-face-engine/` |
| Nombres de topics, vocabulario de órdenes y rutas | `central_control` (`topics.py`, `intents.py`, `paths.py`) — pasarán a `UDITO_interfaces` en F1 |

## Arrancar

Se arranca junto con el C.C.: `ros2 launch central_control udito_voice.launch.py` (o `robot`).
En la fase F1 el oído y la voz se unirán en una sola habilidad de voz en un único proceso (consenso, condición 4).

## Cómo usar

### 1.- Configurar el audio (una vez)

```bash
cd $(UDITO_ROOT) && ./scripts/udito/audio.sh
```

### 2.- Arrancar el robot

Si no se ha activado el servicio:

```bash
ros2 launch central_control udito_voice.launch.py      # nativo ROS 2
robot                                           # atajo: cierra instancias anteriores y compila si hace falta
```

En la **Consola UDITO**: pulsa **ENCENDER**, mantén **MANTÉN PARA HABLAR** (o la barra espaciadora), di la orden y suelta.
También puedes hacer clic en una orden o escribir en **«Haz que diga»** con expresiones: `[feliz] ¡Hola! [sorpresa] ¿En serio?`.

Opciones del lanzador y variables de entorno: [README de `central_control`](05_ROS2/ros2_ws/src/central_control/README.md).

### 3.- Probar sin voz

```bash
ros2 topic pub --once /udito/stt/text std_msgs/String "{data: sigueme}"
ros2 topic echo /udito/intent
```

---

### 4.- Órdenes disponibles

| # | Orden | Hace | Cuerpo |
|---|-------|------|--------|
| 1 | hola | Saluda | |
| 2 | cómo te llamas | Se presenta | |
| 3 | cuéntame un chiste | Chiste + risa | |
| 4 | ríete | Risa | |
| 5 | sonríe | Cara feliz | |
| 6 | ponte triste | Cara triste | |
| 7 | sorpréndete | Cara de sorpresa | |
| 8 | guiña un ojo | Guiño | |
| 9 | mueve los ojos | Ciclo de expresiones | |
| 10 | duérmete | Cara dormida | |
| 11 | mira a la izquierda | Gira el cuello | `look` |
| 12 | mira a la derecha | Gira el cuello | `look` |
| 13 | asiente | Gesto «sí» | `head_gesture` |
| 14 | niega | Gesto «no» | `head_gesture` |
| 15 | sígueme | Seguimiento | `follow` |
| 16 | para / quieto | Se detiene | `stop` |
| 17 | ven aquí | Se acerca | `go_to` |
| 18 | da una vuelta | Gira 360° | `rotate` |
| 19 | qué hora es | Dice la hora | |
| 20 | dato curioso | Dato curioso | |

### Añadir una orden

1. Añade un bloque en `05_ROS2/ros2_ws/src/central_control/config/intents.yaml` (`id`, `label`, `phrases`, `say`, `face` y, si mueve el cuerpo, `body`).
2. Si tiene `body`, añade su `name` al orquestador del cuerpo.
3. Reinicia con ``robot --build``. No hace falta tocar código.

---


## 5. Voz del robot

Archivo: `01_SERVICES/tts-engine/config/tts_config.json`

| Parámetro | Valor actual | Para qué sirve |
|-----------|--------------|----------------|
| `voice_model` | `es_ES-davefx-medium.onnx` | La voz (archivos en `tts-engine/piper/voices/`) |
| `length_scale` | `1.0` | Velocidad (menor = más rápido) |
| `noise_scale` | `0.667` | Expresividad de la entonación |
| `noise_w` | `0.8` | Variación del ritmo |
| `sentence_silence` | `0.3` | Pausa entre frases (segundos) |


## Problemas frecuentes

| Síntoma | Causa | Solución |
|---------|-------|----------|
| STT muy lento (>10 s) | El servicio de arranque no está activo | `systemctl is-active udito-jetson-arranque.service` (ver `Jetson_Orin_Nano/arranque`) |
| Sin sonido, «Device or resource busy» | PulseAudio tiene el ReSpeaker | Regla udev de `Jetson_Orin_Nano/arranque` instalada y reinicio |
| `ros2: command not found` | Entorno ROS 2 no instalado para todos | `Jetson_Orin_Nano/entorno_ros2` |
| `Package 'central_control' not found` | Paquete sin compilar | `cd 05_ROS2/ros2_ws && colcon build --packages-select central_control voice_skills --symlink-install` |
| `Exec format error` en Piper | Binario de PC en vez de ARM | `./scripts/setup/piper-jetson.sh` |
| Respuestas duplicadas | Dos instancias corriendo | Arrancar con `robot`, que cierra las anteriores |

---