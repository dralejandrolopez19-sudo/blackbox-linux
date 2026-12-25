# Blackbox Linux

Distro de privacidad y seguridad basada en Arch Linux, con i3. Funciona desde un USB
o instalada en el disco. No es un producto oficial de Arch Linux.

## Empezar

1. Graba la ISO en un USB de 8 GB (16 GB o más si quieres persistencia), en modo imagen ("dd"):
   balenaEtcher, Rufus en modo DD, o `sudo dd if=blackbox-*.iso of=/dev/sdX bs=4M oflag=sync`.
   Esto borra el USB. Ventoy no sirve para la persistencia.
2. Desactiva Secure Boot en la BIOS (la ISO no está firmada).
3. Elige un modo al arrancar:

| Modo | Guarda datos | Red |
|---|---|---|
| Sin rastro | No, todo vive en la RAM | Directa |
| Persistencia cifrada | Sí, en el USB | Directa |
| Sin rastro + Tor | No | Solo por Tor |
| Persistencia + Tor | Sí, en el USB | Solo por Tor |

## Almacenamiento persistente

```
sudo blackbox-persist crear    # usa el espacio libre del USB
sudo blackbox-persist borrar   # destruye las claves
```

Reinicia y elige "Persistencia cifrada". Se conservan tu carpeta personal (chats,
correo, claves, rclone, archivos) y las redes wifi. El sistema no se guarda: vuelve
limpio en cada arranque, así que un virus en el sistema no sobrevive al reinicio.
La frase también pasa a ser la contraseña de `sudo` y del bloqueo de pantalla.
**Si la olvidas, no hay forma de recuperar los datos.**

## Aplicaciones

| Para | Programa | Notas |
|---|---|---|
| Chat cifrado | Signal, Element (Matrix), Dino (XMPP) | Signal exige un número de teléfono. En Dino activa OMEMO en cada chat |
| Correo cifrado | Thunderbird | Crea tu clave en Configuración de cuenta > Cifrado de extremo a extremo |
| Nube | rclone | Ver abajo |
| Ofimática | LibreOffice en español | Abre Word, Excel y PowerPoint. Macros sin firmar y enlaces remotos bloqueados; borra tus datos personales al guardar |
| Copias cifradas | restic | |
| Contraseñas | KeePassXC | |
| Archivos cifrados | VeraCrypt, age, Kleopatra | |
| Navegar | Firefox reforzado, Tor Browser | Incluido, con la firma comprobada |
| Compartir anónimamente | OnionShare | |
| PDF | Atril (ver), Xournal++ (firmar y rellenar), PDF Arranger | Atril no tiene acceso a internet |
| Video y sonido | mpv (ver), Kdenlive y Audacity (editar) | mpv no tiene acceso a internet |
| Fotos | GIMP | |
| ZIP, 7z y RAR | Engrampa | También con clic derecho en Thunar |
| Memorias y discos | Discos de GNOME, GParted | Pueden borrar un disco entero: comprueba cuál eliges |
| Escanear y leer texto | Simple Scan, Tesseract | |
| Quitar metadatos | Metadata Cleaner, `mat2` | |

El correo solo va cifrado de extremo a extremo si la otra persona también usa OpenPGP.

### rclone cifrado

`rclone config`: crea primero tu nube (por ejemplo `drive`) y luego otro remoto de tipo
**crypt** que apunte a `drive:blackbox`. Copia siempre al remoto crypt: el proveedor solo
verá datos cifrados. En el mismo menú, "Set configuration password" protege tus accesos.

## Antivirus

```
blackbox-antivirus actualizar       # hazlo primero
blackbox-antivirus escanear ~/Descargas
blackbox-antivirus vigilar on       # bloquea al abrir un archivo infectado en Descargas
```

También con clic derecho en Thunar: "Analizar con antivirus". `--cuarentena` mueve lo
infectado a `~/.cuarentena`. En el disco, las firmas y la vigilancia se activan solas; en el
USB hay que activarla porque usa cerca de 1,5 GB de RAM. Un antivirus solo reconoce virus
ya conocidos: no abras archivos en los que no confías.

## Contra el espionaje

| Para | Orden |
|---|---|
| Bloquear la cámara y silenciar el micrófono | `blackbox-camara off` (`on` para volver) |
| Ver qué programas usan internet | `sudo nethogs` |
| Buscar programas ocultos (rootkits) | `sudo rkhunter --check` |
| Buscar señales de espionaje en un teléfono | `mvt-android` y `mvt-ios`, [guía](https://docs.mvt.re) |

El micrófono solo se silencia: un programa malicioso podría reactivarlo. MVT exige tener el
teléfono en la mano y el permiso de su dueño; no encontrar nada **no** demuestra que esté
limpio. Si crees que te espían de verdad, no borres nada y busca ayuda de un especialista.

## Copias de seguridad

```
blackbox-copia hacer       # en otra memoria USB, cifrada con su propia contraseña
blackbox-copia restaurar   # la recupera en una carpeta nueva, sin tocar lo actual
```

Guarda tu carpeta personal, comprueba la copia y borra las muy antiguas. No borra lo demás
que haya en la memoria. Ten la memoria guardada aparte: si está siempre conectada, un virus
o un ladrón se la llevan también. En el sistema instalado, autorízala antes (ver Protecciones).

## Autorreparación

- **Cada 10 minutos** se comprueban el cortafuegos, el bloqueo del modo Tor, las protecciones del
  kernel y los servicios básicos. Lo que haya fallado se vuelve a poner en marcha, siempre con un aviso:
  algo que se cae a menudo puede ser una avería o un ataque. Lo que detengas tú no se toca.
- **Antes de cada actualización** se guarda una foto del sistema instalado (las 4 últimas). Para volver:
  `deshaz la actualización`. Si no arranca, desde el USB: `sudo blackbox-reparar volver`.
  También vuelven atrás la configuración y las contraseñas de usuario; tus archivos personales, no.
- `repara los archivos del sistema` busca archivos dañados o cambiados y ofrece reinstalarlos.
- **Cada mes** se comprueba el disco. Con un solo disco se detectan los errores, pero no se pueden arreglar.

No repara hardware roto, no recupera tus archivos (para eso son las copias) y no limpia una intrusión:
si sospechas de una, reinstala.

## Llave física (YubiKey y similares)

Firefox ya las reconoce: añádela en los ajustes de seguridad de tu correo, banco o nube.
Registra **dos** y guarda una en casa, por si pierdes la otra. En el sistema instalado, un
USB nuevo está bloqueado hasta que lo autorices (ver Protecciones).

## Botón de pánico

`Super+Shift+Supr` apaga el equipo al instante, sin preguntar y **sin guardar**. En modo Sin
rastro la sesión desaparece; con persistencia o instalado, el disco queda cerrado y cifrado.
Con la pantalla bloqueada el atajo no llega: mantén pulsado el botón de encendido.

## Modo Tor

Para navegar en privado basta **Tor Browser** (`Super+Shift+B`), que ya viene incluido y no necesita
este modo. El modo Tor es para que **todo** el equipo salga por Tor. Viene apagado: se enciende y se
apaga con `Super+T`, un clic en la barra o `blackbox-tor on|off`, o eligiéndolo en el menú de arranque
o al instalar. La barra dice `[TOR: CONECTANDO]` y, cuando de verdad funciona, `[TOR: ON]`. Todo el sistema sale por Tor o no
sale: si Tor se cae, no hay red. UDP e IPv6 se bloquean, así que las llamadas no funcionan.
En un sistema instalado, el archivo `/etc/blackbox-tor-siempre` decide si arranca encendido.

- **Wifi de hotel o cafetería**: apaga Tor, acepta su página de entrada y vuelve a encenderlo.
- **Algunos bancos y webs bloquean Tor.** No lo apagues para eso si no quieres que sepan dónde estás.
- **La hora del equipo debe ser correcta**: con Tor encendido no se puede ajustar por internet.
- Quien da la conexión ve que usas Tor, aunque no qué haces. En algunos países es delicado.
- **¿Tu red bloquea Tor?** `blackbox-tor puentes incluidos` usa los puentes obfs4 de Tor Browser. Esos son públicos y
  también pueden estar bloqueados: pide otros a @GetBridgesBot en Telegram o en bridges.torproject.org y ponlos con
  `blackbox-tor puentes propios`. Hazlo **antes** de encender Tor: el modo Tor del menú de arranque empieza sin puentes,
  salvo con persistencia, que los recuerda. Snowflake y webtunnel solo funcionan dentro de Tor Browser.
- `blackbox-tor comprobar` confirma que sales por Tor; `blackbox-tor identidad` pide circuitos nuevos.
- `vigila tor` enseña los circuitos. Tor Browser usa el mismo Tor del sistema.

## Hablarle a la terminal

Escribe lo que quieres hacer, sin saber órdenes:

```
conecta el wifi
abre firefox
busca el archivo informe
cifra informe.pdf
```

Siempre enseña la orden real, pregunta antes de cambiar algo y nunca borra discos. `di ayuda`
da la lista completa; `di -n FRASE` enseña la orden sin ejecutarla. Funciona sin conexión y
no envía a nadie lo que escribes. Es una lista de tareas conocidas, no una inteligencia
artificial: si no entiende una frase, lo dice.

## Instalar en el disco

```
nmtui                   # opcional: con internet instala las versiones más nuevas
sudo blackbox-install   # menús con números; UEFI obligatorio
```

BORRA el disco que elijas, pero solo después de escribir `BORRAR` al final. Si se cierra la ventana, la instalación
sigue: repite la orden para volver a verla.

Sin internet usa los programas que trae el USB: actualiza con `sudo pacman -Syu` en cuanto te conectes.

O refuerza un Arch que ya tengas: `sudo ./rootfs/usr/local/bin/blackbox-harden`
(`--no-desktop` para omitir i3). Guarda copias en `/var/backups/`, pero haz antes la tuya.
No cifra un disco ya instalado.

## Protecciones

| Capa | Qué hace |
|---|---|
| Disco | LUKS2 con Argon2id |
| Kernel | `linux-hardened`, lockdown, memoria borrada al liberarse, sysctl restrictivos |
| Aplicaciones | AppArmor, namespaces cerrados a usuarios normales |
| Red | Entrante bloqueado, DNS cifrado si es posible (Quad9), MAC aleatoria, nombre del equipo oculto |
| USB (instalado) | Solo funcionan los conectados en el primer arranque y los que autorices |
| Cuentas | Root bloqueado, `sudo` con registro, bloqueo tras 5 fallos |
| Registro (instalado) | Auditoría de cambios en cuentas, sudo, PAM y cortafuegos |
| Arranque (instalado) | Secure Boot con claves propias: `sudo blackbox-secureboot` |

`sudo blackbox-check` comprueba que están activas.

Autorizar un USB nuevo: `sudo usbguard list-devices --blocked` y luego
`sudo usbguard allow-device NÚMERO -p`. Ten tu teclado USB conectado en el primer arranque.

## Teclas (Super = tecla Windows)

| Tecla | Acción | Tecla | Acción |
|---|---|---|---|
| Super+Enter | Terminal | Super+T | Activar o apagar Tor |
| Super+D | Programas | Super+Escape | Bloquear |
| Super+B | Firefox | Super+Shift+Q | Cerrar ventana |
| Super+Shift+B | Tor Browser | Super+1…9 | Cambiar de escritorio |
| Super+C | Signal | Super+F | Pantalla completa |
| Super+O | LibreOffice | Super+N | Archivos |
| Super+Shift+Supr | Pánico: apagar ya | Alt+Shift | Teclado inglés / latino |
| Super+M | Correo | Super+Shift+E | Salir |

## Límites: léelos

- **Ningún sistema es infalible.** Este reduce riesgos; no protege de un equipo con
  hardware manipulado, de una contraseña débil ni de instalar programas maliciosos.
- **Tor no te oculta si te identificas.** Entrar en tu cuenta personal o en Signal, que
  usa tu número, revela quién eres. Para navegar de forma anónima usa Tor Browser.
- **No ha pasado una auditoría externa.** Si tu seguridad física depende de ello, usa Tails.
- **X11** permite a un programa ver teclas y ventanas de otros. Sway (Wayland) lo evita.
- **Firefox** pierde una de sus capas de aislamiento con los namespaces cerrados, y las
  miniaturas de imágenes se abren sin la suya. Es el precio de cerrar esa vía de ataque al kernel.
- **USB sin persistencia:** la contraseña está vacía. Ponla con `passwd`.
- Las actualizaciones hechas en el USB no se conservan: genera una ISO nueva cada mes.
  En el disco, `sudo pacman -Syu` cada semana.

## Generar la ISO

`sudo ./build.sh` en Arch, o en cualquier Linux con Docker. Queda en `out/`.

## Licencia

Código abierto bajo GPL-3.0 (ver `LICENSE`). Cada programa incluido conserva su propia licencia.
Basada en Arch Linux; proyecto independiente, sin relación con Arch Linux.
