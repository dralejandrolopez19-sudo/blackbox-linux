# Descarga el Tor Browser estable, comprueba su firma y lo deja en $1/opt (lo usa build.sh)
tor_browser() {
  local a=$1 t=$2 u=https://dist.torproject.org/torbrowser v f
  # Huella de la clave maestra de Tor Browser: support.torproject.org
  local clave=EF6E286DDA85EA2A4BA7DE684E2C6E8793298290
  mkdir -p "$t/gpg"; chmod 700 "$t/gpg"
  v=$(curl -fsSL --retry 3 "$u/" | grep -oE 'href="[0-9]+(\.[0-9]+)+/"' | grep -oE '[0-9.]+' | sort -V | tail -1)
  [[ -n $v ]] || { echo "No encuentro la versión de Tor Browser."; return 1; }
  f=tor-browser-linux-x86_64-$v.tar.xz; echo "Tor Browser $v"
  curl -fsSL --retry 3 -o "$t/clave" "https://openpgpkey.torproject.org/.well-known/openpgpkey/torproject.org/hu/kounek7zrdx745qydx6p59t9mqjpuhdf?l=torbrowser"
  curl -fsSL --retry 3 -o "$t/$f" "$u/$v/$f"; curl -fsSL --retry 3 -o "$t/$f.asc" "$u/$v/$f.asc"
  gpg --homedir "$t/gpg" -q --batch --import "$t/clave"
  gpg --homedir "$t/gpg" --batch --status-fd 1 --verify "$t/$f.asc" "$t/$f" 2>/dev/null > "$t/estado" || { echo "Firma de Tor Browser NO válida."; return 1; }
  grep -qE "^\[GNUPG:\] VALIDSIG .* $clave\$" "$t/estado" || { echo "Tor Browser no está firmado por su clave oficial."; return 1; }
  gpgconf --homedir "$t/gpg" --kill all || true
  mkdir -p "$a/opt"; tar -xJf "$t/$f" -C "$a/opt" --no-same-owner
  chmod -R go=rX,u+w "$a/opt/tor-browser"; touch "$a/opt/tor-browser/Browser/is-packaged-app"
}
