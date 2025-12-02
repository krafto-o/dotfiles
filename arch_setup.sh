#!/bin/bash
# Modo estricto: detiene el script si hay errores o variables no definidas
set -euo pipefail

# Definición de colores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}--- Iniciando configuración de Arch Linux ---${NC}"

# Validar sudo al inicio para actualizar el token y no interrumpir después
echo -e "${YELLOW}[*] Solicitando permisos de superusuario...${NC}"
sudo -v

# Lista de paquetes
PKGS=(
  base-devel fish git atuin superfile neovim zellij zoxide
)

# 1. Instalación de paquetes oficiales
echo -e "${GREEN}[+] Instalando paquetes oficiales y dependencias...${NC}"
sudo pacman -Syu --needed "${PKGS[@]}"

# 2. Instalar yay (Solo si no existe)
if ! command -v yay >/dev/null; then
  echo -e "${GREEN}[+] Yay no detectado. Procediendo a compilar e instalar...${NC}"

  TMPDIR="$(mktemp -d)"
  echo -e "${BLUE}    Directorio temporal creado en: $TMPDIR${NC}"

  git clone https://aur.archlinux.org/yay-bin.git "$TMPDIR/yay-bin"
  cd "$TMPDIR/yay-bin"
  makepkg -si --noconfirm

  # Limpieza
  cd ~ # Volver al home antes de borrar
  rm -rf "$TMPDIR"
  echo -e "${GREEN}    Yay instalado y limpieza completada.${NC}"
else
  echo -e "${BLUE}[*] Yay ya está instalado. Saltando paso.${NC}"
fi

# 3. Configuración de fish
echo -e "${GREEN}[+] Configurando Fish Shell...${NC}"
FISH_CONFIG="$HOME/.config/fish/config.fish"
mkdir -p "$(dirname "$FISH_CONFIG")"
touch "$FISH_CONFIG"

add_config_line() {
  # grep -qF busca la cadena exacta para evitar duplicados
  if ! grep -qF "$1" "$FISH_CONFIG"; then
      echo "$1" >>"$FISH_CONFIG"
      echo -e "${BLUE}    Agregado: $1${NC}"
  fi
}

add_config_line 'set -g fish_greeting ""'
add_config_line 'atuin init fish | source'
add_config_line 'zoxide init fish | source'

# 4. Cambiar shell por defecto
FISH_PATH="$(command -v fish)"

if [ "$SHELL" != "$FISH_PATH" ]; then
    echo -e "${GREEN}[+] Cambiando shell por defecto a Fish...${NC}"
    chsh -s "$FISH_PATH"
    echo -e "${GREEN}    Shell cambiada correctamente.${NC}"
else
    echo -e "${BLUE}[*] Fish ya es tu shell por defecto.${NC}"
fi

echo -e "${YELLOW}--- Instalación finalizada con éxito ---${NC}"
echo -e "Reinicia tu sesión para ver todos los cambios."
