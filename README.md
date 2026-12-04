# WIM 3.6.18 + RuEn Translator (ruen2)

Módulo para **WIM (WoW Instant Messenger) 3.6.18** en **World of Warcraft 5.4.8** (Mists of Pandaria, `Interface 50400`) que lo integra con [RuEn Translator](https://github.com/supermoko/RuENTranslator) y con ElvUI.

**Módulo:** warrinton — Discord: @warrinton

![Ventana de WIM con los botones RU / EN e historial](docs/captura-juego.png)

*Ventana de susurros de WIM con los botones RU, EN y el de historial junto a la caja de texto.*

## Descargas

| | Qué es | Descarga directa | Cómo se instala |
|---|---|---|---|
| **1** | **WIM 3.6.18-ruen2** — WIM completo con el módulo ya instalado. Lo más fácil. | [WIM-3.6.18-ruen2.zip](descargas/WIM-3.6.18-ruen2.zip?raw=1) | [Ir a la instalación ↓](#instalar-wim) |
| **2** | **Solo el módulo** — para añadirlo a tu propio WIM 3.6.18. | [wim3618ruen2_mod-main.zip](https://github.com/supermoko/wim3618ruen2_mod/archive/refs/heads/main.zip) | [Ir a la instalación ↓](#instalar-modulo) |
| **3** | **RuEn Translator** — *adicional*, para los botones RU / EN y los susurros traducidos. | [RuENTranslator-main.zip](https://github.com/supermoko/RuENTranslator/archive/refs/heads/main.zip) | [Ir a la instalación ↓](#instalar-ruen) |
| **4** | **Fuente Universal para ElvUI** — *opcional*, para ver ruso, chino, etc. **Solo funciona con ElvUI 2.76 instalado**, y la fuente hay que elegirla a mano después. | [ElvUI-FuenteUniversal-main.zip](https://github.com/supermoko/ElvUI-FuenteUniversal/archive/refs/heads/main.zip) | [Ir a la instalación ↓](#instalar-fuente) |

Usa la **opción 1 o la 2**, no las dos.

## Índice

- **WIM + módulo**
  - [Qué añade](#que-anade)
  - [Requisitos](#requisitos)
  - [Instalación fácil: WIM ya preparado](#instalar-wim)
  - [Instalación manual: solo el módulo](#instalar-modulo)
- **Instalaciones adicionales**
  - [RuEn Translator](#instalar-ruen)
  - [Fuente Universal para ElvUI](#instalar-fuente)
- [Créditos](#creditos)

---

# Parte 1 · WIM + módulo RuEn Translator

<a id="que-anade"></a>
## Qué añade

- **Botones RU / EN** en cada ventana de susurros, como en el chat normal: clic izquierdo traduce tu texto para revisarlo, clic derecho traduce y envía, y Mayús + clic deshace. Qué botones se ven se decide en RuEn Translator (pestaña Escribir).
- **Susurros traducidos** dentro de las ventanas de WIM. No hace falta nada más: WIM pasa cada susurro por los filtros del chat y RuEn Translator es uno de ellos.
- **Historial en ventana aparte:** un botón abre toda la conversación, con sus traducciones, para leerla o copiarla (Ctrl+A, Ctrl+C). Con **ElvUI** usa su ventana de historial; sin ElvUI, una ventana propia. Funciona aunque no tengas RuEn Translator.
- **Fuente:** WIM elige sus fuentes con LibSharedMedia, así que si tienes la [fuente Universal](#instalar-fuente) instalada (requiere ElvUI 2.76), aparece en sus opciones y puedes seleccionarla a mano.

<a id="requisitos"></a>
## Requisitos

- **WIM 3.6.18** para WoW 5.4.8. Viene incluido en la [descarga 1](#instalar-wim).
- [RuEn Translator](#instalar-ruen) 1.1.0.1 o superior, para los botones RU / EN y las traducciones. Sin él, WIM funciona normal y el botón de historial también.
- ElvUI es opcional.

<a id="instalar-wim"></a>
## Instalación fácil: WIM ya preparado (recomendada)

WIM 3.6.18 con el módulo y los dos cambios ya hechos (versión `3.6.18-ruen2`).

1. Descarga [WIM-3.6.18-ruen2.zip](descargas/WIM-3.6.18-ruen2.zip?raw=1).
2. Si ya tienes WIM, **borra o mueve** tu carpeta `Interface\AddOns\WIM` antes de copiar la nueva (tu configuración y tu historial de WIM no se pierden: están en la carpeta `WTF`).
3. Copia la carpeta **`WIM`** del zip en `World of Warcraft\Interface\AddOns\`.
4. Instala también [RuEn Translator](#instalar-ruen) si aún no lo tienes.
5. Cierra el juego por completo y vuelve a abrirlo.

<a id="instalar-modulo"></a>
## Instalación manual: solo el módulo

Para quien ya tiene WIM 3.6.18 y prefiere añadir el módulo a mano.

**1. Copia el módulo.** Descarga [wim3618ruen2_mod-main.zip](https://github.com/supermoko/wim3618ruen2_mod/archive/refs/heads/main.zip) y copia `WIM/Modules/RuEnTranslator.lua` en tu carpeta `Interface\AddOns\WIM\Modules\`.

**2. Edita `WIM\Modules\Includes.xml`.** Abre el archivo con el Bloc de notas y añade esta línea justo antes de `</Ui>`:

```xml
    <Script file="RuEnTranslator.lua"/>
```

**3. Edita `WIM\WIM.toc`.** Busca la línea que empieza por `## OptionalDeps:` y añade `RuEnTranslator, ElvUI, ` justo después de los dos puntos. Debe quedar así:

```
## OptionalDeps: RuEnTranslator, ElvUI, LibStub, CallbackHandler-1.0, ChatThrottleLib, LibSharedMedia-3.0, LibWho-2.0, LibChatHandler-1.0, Astrolabe, LibChatAnims
```

Esto hace que RuEn Translator y ElvUI se carguen antes que WIM.

Guarda los dos archivos y entra al juego (o escribe `/reload`).

---

# Parte 2 · Instalaciones adicionales

<a id="instalar-ruen"></a>
## RuEn Translator — botones RU / EN y traducciones

Traductor de chat offline (ruso, inglés y portugués ↔ español). Sin él no hay botones RU / EN ni susurros traducidos.

1. Descarga [RuENTranslator-main.zip](https://github.com/supermoko/RuENTranslator/archive/refs/heads/main.zip).
2. Copia la carpeta **`RuEnTranslator`** (la que está dentro de `RuENTranslator-main`) en `World of Warcraft\Interface\AddOns\`.
3. Entra al juego y escribe `/ret ui` para abrir sus opciones. En la pestaña **Escribir** eliges qué botones (RU, EN) se ven, también en WIM.

Más información en el repositorio de [RuEn Translator](https://github.com/supermoko/RuENTranslator).

<a id="instalar-fuente"></a>
## Fuente Universal para ElvUI — opcional

Para ver bien nombres y mensajes en ruso, griego, chino, japonés o coreano.

> ⚠️ **Antes de instalarla:**
> - **Solo funciona si tienes el addon ElvUI instalado**, y tiene que ser **la versión 2.76** para WoW 5.4.8. No es un addon independiente: añade la fuente a tu ElvUI. Sin ElvUI, o con otra versión de ElvUI, **no la instales** (reemplaza un archivo de ElvUI 2.76 y podría estropear otra versión).
> - **No se activa sola.** Después de instalarla tienes que **elegir la fuente «Universal» a mano** en cada sitio donde la quieras usar.

1. Comprueba que tienes **ElvUI 2.76** (en el juego aparece en *Interfaz > AddOns*, o en la lista de addons de la pantalla de personajes).
2. Descarga [ElvUI-FuenteUniversal-main.zip](https://github.com/supermoko/ElvUI-FuenteUniversal/archive/refs/heads/main.zip).
3. Copia la carpeta **`ElvUI`** (la que está dentro de `ElvUI-FuenteUniversal-main`) en `World of Warcraft\Interface\AddOns\` y acepta reemplazar los archivos.
4. Cierra el juego por completo y vuelve a abrirlo.
5. **Selecciona la fuente a mano:**
   - En **ElvUI**: escribe `/ec` y, en cada apartado donde la quieras (General, Chat, Marcos de unidad, Placas de nombre…), cambia la fuente a **Universal**.
   - En **WIM**: abre sus opciones y elige **Universal** en la fuente de las ventanas.

Más información en el repositorio de la [Fuente Universal](https://github.com/supermoko/ElvUI-FuenteUniversal).

---

<a id="creditos"></a>
## Créditos

- **WIM (WoW Instant Messenger):** Pazza (Bronzebeard); actualizado por Sylvanaar y MysticalOS. Todo el mérito de WIM es de sus autores. La [descarga 1](#instalar-wim) es WIM 3.6.18 con el módulo añadido, incluida solo para facilitar la instalación.
- **Módulo RuEnTranslator.lua:** warrinton (Discord: @warrinton).
- **RuEn Translator:** diseño y creación original de isaias4029; mejoras de warrinton.

World of Warcraft y Blizzard Entertainment son marcas registradas de Blizzard Entertainment, Inc.
