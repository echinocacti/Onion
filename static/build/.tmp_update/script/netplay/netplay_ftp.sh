# The FTP server of the Pokemon sessions (sourced by easy-netplay_*_pokemon*.sh).
#
# The two consoles pass each other the cookie, the game, the saves and small
# "ready" files over FTP, without a login, on a hotspot whose password is
# public. The server used to give the whole system with write access
# (ftpd -w /): anyone on the hotspot could replace a script that runs as root.
#
# It now serves a folder made for the session, the only thing ftpd can see (it
# changes its root to it):
#
#   /tmp/netplay_ftp/mnt/SDCARD/...  copies of the files the other console asks for
#   /tmp/netplay_ftp/tmp/            what the other console sends ($netplay_inbox)
#
# The paths inside are the ones the consoles have always used, so a console
# with an earlier version still plays with this one. They are copies: a file
# written over by the other side is never the one on the card.

netplay_ftp_root=/tmp/netplay_ftp
netplay_inbox=$netplay_ftp_root/tmp

# Nothing of an earlier session
rm -rf "$netplay_ftp_root"

# Give the other console a file, under the path it asks for.
netplay_ftp_share() { # file
    mkdir -p "$netplay_ftp_root${1%/*}" && cp -f "$1" "$netplay_ftp_root$1"
}

# The game, and its picture when there is one. The path is the one written in
# the cookie, /mnt/SDCARD/Emu/<console>/../../Roms/... from Open MainUI's
# lists: made as it is spelled, both ways of asking for it find the file.
netplay_ftp_share_game() { # game
    netplay_ftp_share "$1" || return 1
    _nf_console=${1#*/Roms/}
    _nf_name=${1##*/}
    _nf_image="/mnt/SDCARD/Roms/${_nf_console%%/*}/Imgs/${_nf_name%.*}.png"
    [ -f "$_nf_image" ] && netplay_ftp_share "$_nf_image"
    return 0
}

netplay_ftp_start() {
    mkdir -p "$netplay_inbox"
    # ftpd too: a connection still open outlives tcpsvd
    killall -9 tcpsvd ftpd 2> /dev/null
    tcpsvd -E 0.0.0.0 21 ftpd -w "$netplay_ftp_root" &
}
