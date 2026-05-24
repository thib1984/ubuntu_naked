#!/usr/bin/env bash

# =============================================================================
# Script de nettoyage Ubuntu + installation GNOME Classic
# - Installe gnome-session + GNOME Flashback (classic)
# - Supprime Snap et snapd
# - Empêche la réinstallation automatique de Snap
# - Désinstalle plusieurs surcouches/logicielles Ubuntu jugés inutiles
# - Active GDM3
#
# Compatible :
#   Ubuntu 22.04 / 24.04
#
# Usage :
#   chmod +x clean-ubuntu.sh
#   sudo ./clean-ubuntu.sh
# =============================================================================

set -euo pipefail

echo "=== Mise à jour du système ==="
apt update
apt full-upgrade -y

echo "=== Installation de GNOME Classic ==="

DEBIAN_FRONTEND=noninteractive apt install -y \
    gnome-session \
    gnome-flashback \
    gnome-tweaks \
    vanilla-gnome-desktop \
    gdm3

echo "=== Activation de GDM3 ==="
systemctl enable gdm3

echo "=== Suppression des paquets Snap installés ==="

SNAPS=$(snap list 2>/dev/null | awk 'NR>1 {print $1}' | tac)

for snap_pkg in $SNAPS; do
    echo "Suppression snap : $snap_pkg"
    snap remove --purge "$snap_pkg" || true
done

echo "=== Arrêt de snapd ==="
systemctl stop snapd || true
systemctl disable snapd || true
systemctl mask snapd || true

echo "=== Suppression de snapd ==="
apt purge -y snapd

echo "=== Nettoyage des dossiers Snap ==="
rm -rf /snap
rm -rf /var/snap
rm -rf /var/lib/snapd
rm -rf ~/snap

echo "=== Blocage de la réinstallation de Snap ==="

cat >/etc/apt/preferences.d/no-snap.pref <<EOF
Package: snapd
Pin: release a=*
Pin-Priority: -10
EOF

echo "=== Remplacement des paquets forcés en Snap ==="

apt install -y \
    firefox \
    thunderbird

echo "=== Suppression des surcouches Ubuntu inutiles ==="

apt purge -y \
    ubuntu-web-launchers \
    ubuntu-session \
    yaru-theme-* \
    gnome-shell-extension-ubuntu-dock \
    apport \
    whoopsie \
    popularity-contest \
    ubuntu-report \
    aisleriot \
    thunderbird-locale-* \
    transmission-common \
    simple-scan \
    rhythmbox \
    remmina \
    cheese \
    shotwell

echo "=== Nettoyage des paquets GNOME/Ubuntu non nécessaires ==="

apt autoremove --purge -y
apt autoclean -y

echo "=== Désactivation des pubs/propositions Ubuntu Pro ==="

pro config set apt_news=false || true

mkdir -p /etc/default/motd-news.d

cat >/etc/default/motd-news <<EOF
ENABLED=0
EOF

systemctl disable motd-news.timer || true
systemctl stop motd-news.timer || true

echo "=== Désactivation des services de télémétrie ==="

systemctl disable whoopsie || true
systemctl stop whoopsie || true

echo "=== Configuration terminée ==="
echo
echo "Au prochain login, choisissez :"
echo "  -> GNOME Flashback"
echo "ou"
echo "  -> GNOME Classic"
echo
