# UDITO: Software del Grupo de Investigación ROBITA-LAB para el control de Robots Sociales y Agentes Interactivos.

## Implementación de una arquitectura de control para Robots Sociales para Interacción Humano-Robot

Este repositorio contiene la programación pertinente para implementar una Arquitectura de Control que permita a los Robots Sociales interactuar con el ser humano de igual a igual.

Esta implementación software está integrada en [ROS2](https://docs.ros.org/en/humble/), y funciona, de forma general, para diversas máquinas que configuran robots y agentes virtuales.

## ROBOTS
### KINARA Robot Social (antiguo UDITO) 
Robot Social móvil que cuenta con la siguiente arquitectura Hardware:
- Base: con dos ruedas y motores brushless + driver + arduino
- Sonido: tarjeta ReSpeaker version 
- Controlador: miniPC
- Cabeza: cuello de 3GDL (servos) + ojos mediante matrices LED-RBG-indexables + Arduino
- Sistema de alimentación: Batería 36-40V + Sistema de Carga + Reguladores 19V (para miniPC) 5V (para cabeza)

Posibles nombres:
 - KINARA: guia
 - IMAINI: confianza
 - TUMAINI: esperanza

## HARDWARE. Dispositivos de control
Para cada dispositivo se define un valor de la variable de entorno `DEVIDE_ID`. Esta variable se implementa tanto en el servicio UDITO (ver más adelante), como en el ficheo `.bashrc`

| Dispositivo | DEVICE_ID | DEVICE_PATH |  Características | ROBOT |
|-------------|-----------|-----------------|-------|
| **Mini PC** | MINI_PC | `/home/udito/src/cognitive-robotics-core/03_ADAPTERS/kinara-social-robot/devices/MiniPC`| Lenovo 4Gb-RAM Ubuntu G3220T @ 2.60GHz | KINARA |
| **Jetson Nano Orin** | JETSON | ... | KINARA |

...

## Arquitectura híbrida - UDITO

![Arquitectura híbrida - UDITO](docs/Arquitectura_hibrida_UDITO_v2.png)

Es la evolución del modelo **3T** (*Three-Tier*: deliberativa, ejecutiva y reactiva) acordada en el
documento de consenso del equipo (`docs/ARQUITECTURA_CONSENSO.md`, rama `feature/architecture-consensus`, D14).
Conserva la idea de capas y añade lo que al 3T le faltaba: comportamiento interrumpible y concurrente,
seguridad impuesta por construcción, modos de funcionamiento y trazas para evaluar.

**Cuatro capas** (las órdenes bajan, los datos suben):

| Capa | En UDITO | Pregunta | Analogía de empresa |
|------|----------|----------|---------------------|
| **3 · Deliberativa** | `cognitive`: enrutador, RAG local (Jetson) y RAG + LLM grande (servidor), memoria de conversación | **¿QUÉ** digo o propongo? | Dirección |
| **2 · Ejecutiva** | Behavior Tree con `py_trees_ros` en el MiniPC. Hoy: C.C. `udito_cc` | **¿CÓMO** y **CUÁNDO**? | Jefe de proyecto |
| **1 · Habilidades** | Voz (STT + TTS), rostro, percepción, mirar y gestos, navegar | Saben hacer **una** cosa | Especialistas |
| **0 · Plataforma** | Arduinos, lidar, ReSpeaker, pantalla | Hardware y firmware | Instalaciones |

**Cuatro planos transversales** (funcionan aunque falle el comportamiento, `cognitive` o la red):
**A** seguridad (`twist_mux`, `collision_monitor`, seta de emergencia) · **B** modelo del mundo (ROS4HRI) ·
**C** modos y salud (COMPLETO / LOCAL / DEGRADADO / SEGURO) · **D** observabilidad (trazas, rosbag2).

**Reglas:** una sola fuente de órdenes por actuador · la seguridad no depende del comportamiento ·
el deliberativo propone y el ejecutivo dispone · contratos tipados en `robita_interfaces` · todo lo nuestro en Python. 

---

## Estructura del repositorio

La estructura del proyecto es como sigue:
```
├── 01_SERVICES/          # Servicios que ofrece el robot/agente. Ejm: wakeword, STT, TTS, RAG (librerías locales)
│   └── llm-engine/       # LLM conversacional (HTTP, opcional — ROBITA_LLM_URL)
├── 03_ADAPTERS/   # Software específico de un robot o computador. Ejm: udito_standalone.py, robot_common.py
├── 04_KNOWLEDGE_CORE/    # textos + PDFs RAG
├── 05_ROS2/              # Implementación de packetes en ROS2, dentro del ros_ws
│   └── launch/       # donde residen los ``launchers`` o ficheros principales de ejecución.
│   └── log/       # Carpeta donde automáticamente se guardan todos los logs del sistema.
│   └── ros_ws/       # WorkSpace del sistema. Implementación por paquetes
├── docs              # Documentación sobre la arquitectura
├── scripts           # Atajos de instalación y lanzamiento (el robot también arranca sin ellos) 
├── data           # Datos del sistema, como datos del RAG, y también datos temporales.

```

La ruta a la copia local del repositorio se guarda en la variable de entorno `ROBITA_ROOT`, por ejemplo `ROBITA_ROOT = /home/udito/src/cognitive-robotics-core`

## Normas de estilo

- Documentación en castellano o inglés.
- Nombre de carpetas y archivo siempre en inglés.
- Carpetas principales en mayúsculas. Ejm: *01_SERVICE, 03_ADAPTERS*
- Carpetas secundarias en minúsculas y con palabras separadas por guión "-". Ejm: *tts-engine*
- Carpetas en *05_ROS2*: en minúsculas, con palabras separadas por guión bajo "_"
- Ficheros: siempre en minúsculas y palabras separadas por guión bajo "_". Ejm: *body_example_node.py*

## Integración con ROS2 - humble

Seguir las instrucciones para [instalar](https://docs.ros.org/en/humble/) humble en el sistema. Hacer los [tutoriales](https://docs.ros.org/en/humble/Tutorials.html).

La ruta donde se instala ROS2 será por defecto `/opt/ros/humble`

| Concepto ROS 2 | Qué es | Analogía |
|----------------|--------|----------|
| **Nodo** | Programa con una sola responsabilidad | Un empleado con un puesto |
| **Topic** | Canal de mensajes con nombre | Un canal de Teams |
| **Acción** | Encargo largo que informa de su avance y se puede cancelar | Un pedido con seguimiento |
| **Lanzador** (`ros2 launch`) | Arranca varios nodos con sus opciones | El turno de apertura |


---

## Inicio y configuración inicial del sistema
### Creación de un entorno virtual *.venv*

Ejecuta sctips/setup/venv.sh, esto genera una carpeta en el directorio raíz de la copia local: `$(UDITO_ROOT)`

### Añadir variables de entorno en `-bashrc`

```bash
export DEVICE_ID=MINI_PC
export UDITO_ROOT=/home/udito/src/cognitive-robotics-core
export DEVICE_PATH=$UDITO_ROOT/03_ADAPTERS/kinara-social-robot/devices/MiniPC
export _colcon_cd_root=/opt/ros/humble/

source $UDITO_ROOT/.venv/bin/activate
source /usr/share/colcon_cd/function/colcon_cd.sh
source /opt/ros/humble/setup.bash
source $UDITO_ROOT/$05_ROS2/ros2_ws/install/local_setup.bash
source $UDITO_ROOT/$05_ROS2/ros2_ws/install/setup.bash

```

### Configuración del sistema como un servicio Linux:

Cada *device* debe corresponer con una subcarpeta dentro de `UDITO_ROOT/03_ADAPTERS/...` Dentro de esta subcarpeta debe existir un ficher *.env* donde se definen variables de entorno necesarias para ese *device*.

En cada *device* implementar un servicio, que incluya:
- La variable **DEVICE_PATH=[RUTA_A_03_ADAPTERS_DEVICE]**, por ejemplo '''/home/udito/src/cognitive-robotics-core/03_ADAPTERS/UDITO_ROBOT_SOCIAL/'''
- Ruta al launch principal **udito.launch**

Sirva de ejemplo [udito.service.example](./udito.service.example)

```
sudo nano /etc/systemd/system/udito.service

[Unit]
Descripton = ROS 2 launch del sistema robótico
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=UDITO
Group=UDITO
Environment="DEVICE_PATH=/home/udito/src/cognitive-robotics-core/03_ADAPTERS/UDITO_ROBOT_SOCIAL/Devices/MiniPC"
EnvironmentFile= [DEVICE_PATH]/.env
ExecStart=/bin/bash -c 'source /opt/humble/setup.bash && source /home/udito/src/coginitive-robotics-core/05_ROS2/ros2_ws/install/setup.bash && & ros2 launch udito.launch.py'
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```
Esto permite el acceso al fichero *.env* donde están todas las variables de entorno del dispositivo o *device*

### 2.- El servicio lanza el arranque del sistema
Esto está configurado en el campo *ExecStart* del servidio configurado, y apunta al fichero *launch* principal: [**udito.launch**](./05_ROS2/ros2_ws/src/udito_main/launch/udito.launch.py) que es parte del proyecto ROS2 **udito_main**

Esto es equivalente a hacer en un terminal:

```bash
ros2 launch udit.launch
```

Entre otras cosas, este fichero *launcher* lee las varialbes de arranque definidas en el ficher *.env* del dispositivo.

---

## 3. Instalación en la Jetson

Paso a paso en [`03_ADAPTERS/UDITO_ROBOT_SOCIAL/Dispositivos/Jetson_Orin_Nano/README.md`](03_ADAPTERS/UDITO_ROBOT_SOCIAL/Dispositivos/Jetson_Orin_Nano/README.md).
Ruta del repo: **`UDITO_ROOT = /opt/cognitive-robotics-core`**.

Los ajustes de hardware (frecuencias al máximo, ReSpeaker reservado para el robot, snap en pausa) se aplican
**solos al iniciar Ubuntu**; no hace falta ejecutarlos antes de arrancar el robot.


---


## Red y acceso remoto

| Interfaz | IP fija | Uso |
|----------|---------|-----|
| LAN (`eno1`) | `10.8.0.132/24`, GW `10.8.0.254` | Laboratorio OFC 309 y servidor del Cognitive |
| Wifi (`wlP1p1s0`) | `10.8.34.5/23`, GW `10.8.35.254` | Robot sin cables (requiere MAC registrada por TI) |

```powershell
ssh udito@10.8.0.132        # desde un PC del mismo segmento (10.8.0.x)
```

NoMachine: puerto `4000`. La red de la universidad bloquea el tráfico entre segmentos distintos.

WiFi del Laboratorio de ROBITA :
SSID: `ROBITA-LAB`
Passwd: (ver parte inferior del módem)

Solamente las máquinas con MACs registradas pueden conectarse.

---

## Flujo de trabajo Git

Ver [`GIT-FLOW.md`](GIT-FLOW.md). Trabajo en `feature/ros2-voice-orchestrator` → Pull Request a `develop` tras aprobación.

