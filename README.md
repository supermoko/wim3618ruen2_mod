# WIM 3.6.18 + RuEn Translator (ruen2)

Módulo para **WIM (WoW Instant Messenger) 3.6.18** en **World of Warcraft 5.4.8** que lo integra con [RuEn Translator](https://github.com/supermoko/RuENTranslator) y con ElvUI.

**Módulo:** warrinton — Discord: @warrinton

![Ventana de WIM con los botones RU / EN e historial](docs/captura-juego.png)

*Ventana de susurros de WIM con los botones RU, EN y el de historial junto a la caja de texto.*

> Este repositorio **no incluye WIM**. WIM es de sus autores (Pazza; actualizado por Sylvanaar y MysticalOS) y tiene todos los derechos reservados. Aquí solo está el módulo nuevo y las dos líneas que hay que añadir a tu WIM 3.6.18.

## Qué añade
- **Botones RU / EN** en cada ventana de susurros, como en el chat normal: clic izquierdo traduce tu texto para revisarlo, clic derecho traduce y envía, y Mayús + clic deshace. Qué botones se ven se decide en RuEn Translator (pestaña Escribir).
- **Susurros traducidos** dentro de las ventanas de WIM. No hace falta nada más: WIM pasa cada susurro por los filtros del chat y RuEn Translator es uno de ellos.
- **Historial en ventana aparte:** un botón abre toda la conversación, con sus traducciones, para leerla o copiarla (Ctrl+A, Ctrl+C). Con **ElvUI** usa su ventana de historial; sin ElvUI, una ventana propia. Funciona aunque no tengas RuEn Translator.
- **Fuente:** WIM elige sus fuentes con LibSharedMedia, así que si tienes la [fuente Universal](https://github.com/supermoko/ElvUI-FuenteUniversal) instalada, aparece en sus opciones.

## Requisitos
- **WIM 3.6.18** para WoW 5.4.8 (la versión original).
- [RuEn Translator](https://github.com/supermoko/RuENTranslator) 1.1.0.1 o superior para los botones RU / EN.
- ElvUI es opcional.

## Instalación (3 pasos)

**1. Copia el módulo.** Descarga este repositorio (botón verde **Code → Download ZIP**) y copia `WIM/Modules/RuEnTranslator.lua` en tu carpeta `Interface\AddOns\WIM\Modules\`.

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

## Créditos
- **WIM (WoW Instant Messenger):** Pazza (Bronzebeard); actualizado por Sylvanaar y MysticalOS. No incluido en este repositorio.
- **Módulo RuEnTranslator.lua:** warrinton (Discord: @warrinton).
- **RuEn Translator:** diseño y creación original de isaias4029; mejoras de warrinton.

World of Warcraft y Blizzard Entertainment son marcas registradas de Blizzard Entertainment, Inc.
