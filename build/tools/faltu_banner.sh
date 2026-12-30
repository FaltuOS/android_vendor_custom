#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: FaltuOS
# SPDX-License-Identifier: Apache-2.0
#
# Prints the FALTU OS "build complete" banner.
#   faltu_banner.sh STYLE ZIP DEVICE VERSION ANDROID VARIANT [CERT] [MD5FILE]
#   faltu_banner.sh --demo            show every style with sample data
# STYLE: neon | bill | card      Set NO_COLOR=1 for plain text.
#
# Only bash builtins, stat and openssl are used, so it also works with the
# restricted PATH of the Android build. It never fails the build.

export LC_ALL=C.UTF-8

if [ -n "$NO_COLOR" ]; then
    c() { :; }
else
    c() { printf '\033[%sm' "$1"; }
fi
fg() { c "38;5;$1"; }
B() { c 1; }; D() { c 2; }; R() { c 0; }

rep() { local s='' i; for ((i = 0; i < $2; i++)); do s+=$1; done; printf '%s' "$s"; }
fit() { local s=$1 w=$2; ((${#s} > w)) && s="${s:0:w-2}.."; printf '%s%s' "$s" "$(rep ' ' $((w - ${#s})))"; }
mid() { local s=$1 w=$2 l; l=$(((w - ${#s}) / 2)); printf '%s%s%s' "$(rep ' ' $l)" "$s" "$(rep ' ' $((w - ${#s} - l)))"; }

LOGO=(
'███████╗ █████╗ ██╗  ████████╗██╗   ██╗'
'██╔════╝██╔══██╗██║  ╚══██╔══╝██║   ██║'
'█████╗  ███████║██║     ██║   ██║   ██║'
'██╔══╝  ██╔══██║██║     ██║   ██║   ██║'
'██║     ██║  ██║███████╗██║   ╚██████╔╝'
'╚═╝     ╚═╝  ╚═╝╚══════╝╚═╝    ╚═════╝ '
)
TAG='Naam Faltu, kaam nahi.'

neon() {
    local g=(213 207 171 135 99 63) i
    echo
    for i in "${!LOGO[@]}"; do printf '   %s%s%s%s\n' "$(B)" "$(fg ${g[i]})" "${LOGO[i]}" "$(R)"; done
    printf '   %s%s%s\n' "$(fg 245)" "$TAG" "$(R)"
    echo
    printf '   %s%s BUILD READY %s %s%s%s\n' "$(c '48;5;48')" "$(c '1;38;5;16')" "$(R)" "$(fg 48)" "$(rep '━' 46)" "$(R)"
    echo
    row() { printf '   %s%s%s%s%s%s\n' "$(fg 141)" "$(fit "$1" 11)" "$(R)" "$(B)" "$2" "$(R)"; }
    row Device "$DEVICE"
    row Version "$VERSION  (Android $ANDROID)"
    row Type "$VARIANT"
    row Signed "$SIGNER"
    row Size "$SIZE"
    [ -n "$MD5" ] && row MD5 "$MD5"
    echo
    printf '   %s%s%s%s\n' "$(fg 48)" "$(rep '━' 60)" "$(R)" ""
    printf '   %sZip%s        %s%s%s\n' "$(fg 141)" "$(R)" "$(fg 159)" "$ZIP" "$(R)"
    echo
}

bill() {
    local W=50 y e; y=$(fg 229); e=$(R)
    ln() { printf '   %s%s%s\n' "$y" "$1" "$e"; }
    it() { ln "|  $(fit "$1" 26)$(printf '%20s' "$2")  |"; }
    sep() { ln "|  $(rep '-' $((W - 4)))  |"; }
    echo
    ln " $(rep '/\' $((W / 2)))"
    printf '   %s|%s%s%s%s|%s\n' "$y" "$(B)" "$(mid 'F A L T U   O S' $W)" "$e" "$y" "$e"
    ln "|$(mid "$TAG" $W)|"
    sep
    it "BILL NO. $(printf '%(%Y%m%d-%H%M)T' -1)" "$(printf '%(%d %b %Y)T' -1)"
    sep
    it "1 x ROM for $DEVICE" "$VERSION"
    it '1 x Android' "$ANDROID"
    it "1 x $VARIANT build" 'pakka'
    it '1 x Signature' "$SIGNER"
    it 'Wazan (size)' "$SIZE"
    sep
    it 'Faltu features' 'FREE'
    it 'Neend kharab' 'priceless'
    sep
    printf '   %s|  %s%s%s%s  |%s\n' "$y" "$(c '1;38;5;48')" "$(fit 'TOTAL' 26)$(printf '%20s' 'BUILD COMPLETE')" "$e" "$y" "$e"
    sep
    ln "|$(mid 'Dhanyavaad! Bika hua maal wapas nahi hoga.' $W)|"
    ln " $(rep '\/' $((W / 2)))"
    echo
    printf '   %sZip%s  %s%s%s\n' "$(fg 245)" "$e" "$(fg 159)" "$ZIP" "$e"
    [ -n "$MD5" ] && printf '   %sMD5  %s%s\n' "$(fg 245)" "$MD5" "$e"
    echo
}

card() {
    local W=62 o e; o=$(fg 208); e=$(R)
    l() { printf '   %s│%s %s %s│%s\n' "$o" "$e" "$1" "$o" "$e"; }
    echo
    printf '   %s╭%s╮%s\n' "$o" "$(rep '─' $((W + 2)))" "$e"
    l "$(B)$(fg 208)$(fit 'FALTU OS' 12)$e$(fg 245)$(fit "$TAG" 34)$e$(c '1;38;5;48')$(printf '%16s' '[ COMPLETE ]')$e"
    printf '   %s├%s┤%s\n' "$o" "$(rep '─' $((W + 2)))" "$e"
    l "$(B)$(fit "$DEVICE  |  $VERSION  |  Android $ANDROID  |  $VARIANT  |  $SIZE" $W)$e"
    l "$(fg 245)$(fit "Signed by $SIGNER" $W)$e"
    l "$(fg 159)$(fit "${ZIP##*/}" $W)$e"
    printf '   %s╰%s╯%s\n' "$o" "$(rep '─' $((W + 2)))" "$e"
    printf '    %s%s%s\n\n' "$(fg 245)" "$ZIP" "$e"
}

if [ "$1" = --demo ]; then
    ZIP=out/target/product/rhodep/FaltuOS_rhodep-17.2-20261231-0030.zip
    DEVICE=rhodep VERSION=17.2 ANDROID=17 VARIANT=user SIGNER=FaltuOS
    SIZE='2.5 GB' MD5=5f0c9a7e3b1d48c6a2e49f7710bd83c5
    for s in neon bill card; do printf '\n##### %s #####\n' "$s"; $s; done
    exit 0
fi

STYLE=$1 ZIP=$2 DEVICE=$3 VERSION=$4 ANDROID=$5 VARIANT=$6 CERT=$7 MD5=
bytes=$(stat -L -c %s "$ZIP" 2>/dev/null || wc -c < "$ZIP" 2>/dev/null || echo 0)
mb=$((bytes / 1048576))
if ((mb >= 1024)); then SIZE="$((mb / 1024)).$((mb % 1024 * 10 / 1024)) GB"; else SIZE="$mb MB"; fi
[ -r "$8" ] && read -r MD5 _ < "$8"
SIGNER='test-keys'
if [[ -r "$CERT.x509.pem" && "$CERT" != */testkey ]]; then
    s=$(openssl x509 -in "$CERT.x509.pem" -noout -subject 2>/dev/null)
    s=${s##*CN = }; s=${s##*CN=}; SIGNER=${s%%,*}
    [ -n "$SIGNER" ] || SIGNER='private key'
fi
case $STYLE in neon | bill | card) $STYLE ;; *) bill ;; esac
exit 0
