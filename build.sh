#!/usr/bin/env bash
# Genera out/blackbox-*.iso. En Arch usa archiso directamente; en otro Linux, Docker.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
if [[ ! -f /etc/arch-release ]]; then
  command -v docker >/dev/null || { echo "Necesitas Arch Linux o Docker."; exit 1; }
  # shellcheck disable=SC2086
  exec docker run --rm --privileged ${BLACKBOX_DOCKER_ARGS:-} -v "$PWD:/src" "${BLACKBOX_IMAGE:-archlinux:latest}" bash /src/build.sh
fi
[[ $EUID -eq 0 ]] || { echo "Ejecuta con sudo."; exit 1; }
command -v mkarchiso >/dev/null || pacman -Syu --noconfirm --needed archiso

work=$(mktemp -d /var/tmp/blackbox.XXXX); trap limpiar EXIT; trap 'exit 130' INT TERM
# Si se interrumpe, /dev y /proc del equipo siguen montados dentro de $work:
# se desmontan antes de borrar, y --one-file-system impide tocarlos si algo falla
limpiar() {
  local m
  findmnt -rno TARGET | { grep -F "$work/" || true; } | sort -r | while IFS= read -r m; do umount -l "$m" || true; done
  rm -rf --one-file-system "$work"
}
p=$work/profile; a=$p/airootfs
cp -r /usr/share/archiso/configs/releng "$p"

# Paquetes del sistema en vivo (también con el kernel linux-hardened)
cat packages/*.txt >> "$p/packages.x86_64"
sed -i '/^linux$/d; /^broadcom-wl/d; /^grml-zsh-config$/d' "$p/packages.x86_64"
# Herramientas de rescate y servidores que aquí solo amplían la superficie de ataque
for x in archinstall clonezilla cloud-init darkhttpd dhcpcd dnsmasq irssi iwd lftp lynx nfs-utils nmap open-iscsi \
  partimage ppp pptpclient refind tcpdump vpnc wvdial xl2tpd; do sed -i "/^$x\$/d" "$p/packages.x86_64"; done
sort -u -o "$p/packages.x86_64" "$p/packages.x86_64"

cp -r rootfs/. "$a/"
cp live/blackbox-persist.service "$a/etc/systemd/system/"
# shellcheck source=live/tor-browser.sh
source live/tor-browser.sh; tor_browser "$a" "$work/tb"
# Copia de los paquetes para poder instalar en el disco sin internet; pacman comprueba sus firmas aquí
chmod 711 "$work"; repo=$a/opt/blackbox-paquetes; mkdir -p "$repo" "$work/db"
mapfile -t pk < <(cat packages/*.txt)
pacman -Syw --noconfirm --noprogressbar --dbpath "$work/db" --cachedir "$repo" "${pk[@]}"
rm -f "$repo"/*.sig; repo-add -q "$repo/blackbox.db.tar.gz" "$repo"/*.pkg.tar.*
mkdir -p "$a/usr/share/blackbox"; cp -r rootfs packages "$a/usr/share/blackbox/"

# Red: NetworkManager en lugar de networkd/iwd; sin cloud-init
find "$a/etc/systemd/system" \( -name 'systemd-networkd*' -o -name 'iwd.service' -o -name 'dbus-org.freedesktop.network1.service' -o -name 'cloud-init.target.wants' \) -prune -exec rm -rf {} +
w=$a/etc/systemd/system
mkdir -p "$w/multi-user.target.wants"
ln -sf /usr/lib/systemd/system/{NetworkManager,nftables,apparmor}.service "$w/multi-user.target.wants/"
ln -sf ../blackbox-{persist,tor-arranque}.service "$w/multi-user.target.wants/"
mkdir -p "$w/timers.target.wants"; ln -sf ../blackbox-reparar.timer "$w/timers.target.wants/"
mkdir -p "$w/NetworkManager.service.requires"; ln -sf ../blackbox-tor-arranque.service "$w/NetworkManager.service.requires/"
rm -f "$a/etc/systemd/resolved.conf.d/archiso.conf"
ln -sf /usr/lib/systemd/system/lightdm.service "$w/display-manager.service"
rm -f "$w/multi-user.target.wants/sshd.service"

# Usuario "live" con contraseña vacía (sudo no la pide). Root, bloqueado
echo 'live:x:1000:1000::/home/live:/usr/bin/zsh' >> "$a/etc/passwd"
printf 'root:!*:14871::::::\nlive::14871::::::\n' > "$a/etc/shadow"
printf 'root:x:0:root\nautologin:x:1001:live\nlive:x:1000:\nwheel:x:998:live\n' > "$a/etc/group"
printf 'root:!*::root\nautologin:!*::live\nlive:!*::\nwheel:!*::live\n' > "$a/etc/gshadow"
printf 'live ALL=(ALL:ALL) ALL\nlive ALL=(root) NOPASSWD: /usr/local/bin/blackbox-panico ""\n' > "$a/etc/sudoers.d/90-live"
mkdir -p "$a/etc/lightdm/lightdm.conf.d"
printf '[Seat:*]\nautologin-user=live\nautologin-session=i3\nuser-session=i3\n' > "$a/etc/lightdm/lightdm.conf.d/live.conf"
echo 'exec --no-startup-id alacritty -e sh -c "cat /etc/motd; exec zsh"' >> "$a/etc/skel/.config/i3/config"
cp live/motd "$a/etc/motd"
rm -f "$a/root/.zlogin" "$w/getty@tty1.service.d/autologin.conf"
echo blackbox > "$a/etc/hostname"
# Idioma y teclado de la ISO; glibc genera los idiomas al instalarse
printf 'es_MX.UTF-8 UTF-8\nen_US.UTF-8 UTF-8\n' > "$a/etc/locale.gen"
echo 'LANG=es_MX.UTF-8' > "$a/etc/locale.conf"
echo 'KEYMAP=us' > "$a/etc/vconsole.conf"
mkdir -p "$a/etc/X11/xorg.conf.d"
printf 'Section "InputClass"\n  Identifier "teclado"\n  MatchIsKeyboard "on"\n  Option "XkbLayout" "us,latam"\n  Option "XkbVariant" "altgr-intl,"\n  Option "XkbOptions" "grp:alt_shift_toggle"\nEndSection\n' > "$a/etc/X11/xorg.conf.d/00-keyboard.conf"

cat >> "$p/profiledef.sh" <<'C'
iso_name="blackbox"
iso_label="BLACKBOX_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="Blackbox Linux"
iso_application="Blackbox Linux (basada en Arch Linux)"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
file_permissions+=(
  ["/etc/gshadow"]="0:0:400"
  ["/etc/sudoers.d/10-blackbox"]="0:0:440"
  ["/etc/sudoers.d/90-live"]="0:0:440"
  ["/usr/local/bin/blackbox-install"]="0:0:755"
  ["/usr/local/bin/blackbox-harden"]="0:0:755"
  ["/usr/local/bin/blackbox-check"]="0:0:755"
  ["/usr/local/bin/blackbox-secureboot"]="0:0:755"
  ["/usr/local/bin/element-desktop"]="0:0:755"
  ["/usr/local/bin/blackbox-antivirus"]="0:0:755"
  ["/usr/local/bin/blackbox-tor"]="0:0:755"
  ["/usr/local/bin/di"]="0:0:755"
  ["/usr/local/bin/torbrowser-launcher"]="0:0:755"
  ["/usr/local/bin/blackbox-camara"]="0:0:755"
  ["/usr/local/bin/blackbox-copia"]="0:0:755"
  ["/usr/local/bin/blackbox-reparar"]="0:0:755"
  ["/usr/local/bin/blackbox-panico"]="0:0:755"
  ["/usr/local/bin/blackbox-persist"]="0:0:755"
  ["/etc/skel/.config/polybar/launch.sh"]="0:0:755"
)
C
# mkarchiso quita los permisos de ejecución: se declaran los de Tor Browser
{ echo 'file_permissions+=('; find "$a/opt/tor-browser" -type f -perm -u+x -printf '  ["/opt/tor-browser/%P"]="0:0:755"\n'; echo ')'; } >> "$p/profiledef.sh"
# Menú de arranque: cuatro modos
kopt="archisobasedir=%INSTALL_DIR% archisosearchuuid=%ARCHISO_UUID% copytoram=n cow_spacesize=50% quiet $(sed 's/ audit=1 / /' packages/cmdline)"
rm -f "$p"/efiboot/loader/entries/*; cp live/splash.png "$p/syslinux/splash.png"
printf 'timeout 15\ndefault 1-*\neditor no\n' > "$p/efiboot/loader/loader.conf"
sed -i 's/Arch Linux/Blackbox Linux/; s/^SERIAL.*//' "$p/syslinux/archiso_head.cfg"
sed -i 's/^DEFAULT .*/DEFAULT bb1/' "$p/syslinux/archiso_sys.cfg"
: > "$p/syslinux/archiso_sys-linux.cfg"
n=0
while IFS='|' read -r title args; do
  n=$((n+1)); b="/%INSTALL_DIR%/boot/%ARCH%"
  printf 'title    %s\nsort-key 0%s\nlinux    %s/vmlinuz-linux-hardened\ninitrd   %s/initramfs-linux-hardened.img\noptions  %s %s\n' \
    "$title" "$n" "$b" "$b" "$kopt" "$args" > "$p/efiboot/loader/entries/$n-blackbox.conf"
  printf 'LABEL bb%s\nMENU LABEL %s\nLINUX %s/vmlinuz-linux-hardened\nINITRD %s/initramfs-linux-hardened.img\nAPPEND %s %s\n\n' \
    "$n" "$title" "$b" "$b" "$kopt" "$args" >> "$p/syslinux/archiso_sys-linux.cfg"
done < live/modos.txt

mkdir -p out
mkarchiso -v -w "$work/w" -o out "$p"
(cd out && sha256sum blackbox-*.iso > SHA256SUMS)
ls -lh out
