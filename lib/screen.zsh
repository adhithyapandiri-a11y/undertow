typeset -a frame
typeset -A ink
typeset reset cyan white deep dim red gold green violet
typeset -i best

palette() {
    if (( ! ${+NO_COLOR} )) && [[ $TERM != dumb ]]; then
        reset=$'\e[0m'
        cyan=$'\e[1;96m'
        white=$'\e[1;97m'
        deep=$'\e[0;34m'
        dim=$'\e[0;90m'
        red=$'\e[1;91m'
        gold=$'\e[1;93m'
        green=$'\e[1;92m'
        violet=$'\e[1;95m'
    fi
    ink=('#' "$deep" '.' "$dim" 'O' "$green" '*' "$gold" '$' "$violet"
         '@' "$cyan" 'X' "$red" 'M' "$red" '+' "$green" '=' "$cyan"
         '~' "$dim" '!' "$red")
}

title_screen() {
    local art
    frame+=("" "   ${dim}D E E P   S E A   S A L V A G E                           BEST  ${white}$best" "")
    for art in \
        ' _   _ _   _ ____  _____ ____ _____ _____        __' \
        '| | | | \ | |  _ \| ____|  _ \_   _/ _ \ \      / /' \
        '| | | |  \| | | | |  _| | |_) || || | | | \ /\ / / ' \
        '| |_| | |\  | |_| | |___|  _ < | || |_| |\ V  V /  ' \
        ' \___/|_| \_|____/|_____|_| \_\|_| \___/  \_/\_/   '; do
        frame+=("           $cyan$art")
    done
    frame+=("" \
        "     ${deep}~  ~   ~    ~ ~    ~    ~  ~   ~    ~  ~    ~   ~    ~  ~   ~" \
        "                    ${dim}.           ${white}__|_             ${deep}.      ${dim}o" \
        "           ${dim}o            ${cyan}_______|____|______         ${dim}." \
        "                ${dim}o   ${cyan}|\\ /   ${white}o   o   o   o   ${cyan}\\__     ${dim}.   .   ." \
        "                    ${cyan}|/ \\_____________________/      ${gold}*  ${dim} .   ." \
        "" \
        "              ${white}Recover the cores. Get back before air runs out." \
        "" \
        "              ${cyan}[ENTER] ${white}Dive      ${cyan}[?] ${white}How to play      ${cyan}[Q] ${white}Quit" \
        "" \
        "              ${dim}3 wrecks    /    turn-based    /    seed $seed")
}

help_screen() {
    frame+=("" "   ${cyan}UNDERTOW    ${white}Field guide" "" \
        "   ${white}Pilot @ with WASD or arrows. Pick up every ${gold}* ${white}and return to ${green}O${white}." \
        "   Each move, wait [.] or pulse [Space] costs one unit of air." \
        "   Rocks block movement. Bumping a rock costs nothing." "" \
        "   ${red}M   ${white}Hunters close in every second turn within six water tiles." \
        "       Contact costs one hull point and destroys the hunter." \
        "   ${red}X   ${white}Mines break on contact and cost one hull point." \
        "   ${red}!   ${white}Hot vents hurt on entry. Wait for ${dim}~${white} to cross safely." \
        "       Vents switch every turn. Staying on one is safe." "" \
        "   ${cyan}Space   ${white}Clear mines and hunters within four steps by water." \
        "   ${green}+       ${white}Air +10       ${cyan}=   ${white}Pulse +1       ${violet}\$   ${white}Pearl +60 pts" "" \
        "   ${white}Each core pays 100. Dock for 5 per air and 25 per hull left." \
        "   Between wrecks, recharge, repair one hull and choose a bonus." "" \
        "   ${cyan}[?] ${white}Back")
}

dive_screen() {
    local -a view panel
    local -i p i
    local row symbol glyph air_color danger vent under
    view=($chart)
    for p in $hunters; do view[p]=M; done
    view[boat]='@'
    if (( turn % 2 )); then
        danger="${red}MOVE"
        vent="${dim}~  Safe"
    else
        danger="${green}Hold"
        vent="${red}!  Hot"
    fi
    air_color=$green
    (( oxygen <= 15 )) && air_color=$gold
    (( oxygen <= 7 )) && air_color=$red
    panel=(
        "${cyan}DIVE $level/3  ${white}$wrecks[level]"
        ""
        "${white}Air      $air_color$oxygen   ${dim}Turn $turn"
        "${white}Hull     ${green}$hull/$max_hull"
        "${white}Cores    ${gold}$recovered/$#cores"
        "${white}Pulses   ${cyan}$charges"
        ""
        "${dim}ON YOUR NEXT TURN"
        "${white}Hunters  $danger"
        "${white}Vents    $vent"
        ""
        "${cyan}@ ${white}You      ${green}O ${white}Airlock"
        "${gold}* ${white}Core     ${violet}\$ ${white}Pearl"
        "${green}+ ${white}Air      ${cyan}= ${white}Battery"
        "${red}M ${white}Hunter   ${red}X ${white}Mine"
    )
    frame+=("  ${cyan}U N D E R T O W     ${white}Score $score    ${dim}Best $best    Seed $seed" "")
    for (( i=1; i<=height; i++ )); do
        row='  '
        for (( p=(i-1)*width+1; p<=i*width; p++ )); do
            symbol=$view[p]
            if [[ $symbol == '~' ]] && (( turn % 2 == 0 )); then symbol='!'; fi
            glyph="$symbol "
            [[ $symbol == '#' ]] && glyph='##'
            # A hunter can share a square with a pickup or a hazard.
            if [[ $symbol == M && $chart[p] != '.' ]]; then
                under=$chart[p]
                if [[ $under == '~' ]] && (( turn % 2 == 0 )); then under='!'; fi
                glyph="M$ink[$under]$under"
            fi
            row+="$ink[$symbol]$glyph"
        done
        frame+=("$row  $panel[i]")
    done
    frame+=("" "  ${white}$logbook" "" \
        "  ${cyan}WASD ${white}Move   ${cyan}Space ${white}Pulse   ${cyan}. ${white}Wait   ${cyan}? ${white}Guide   ${cyan}Q ${white}Quit")
}

refit_screen() {
    frame+=("" "" "" "    ${cyan}AIRLOCK SEALED    ${white}$wrecks[level] cleared" "" \
        "    ${dim}Cores $recovered    Air $oxygen    Hull $hull    Total score $score" "" \
        "    ${white}Next stop: $wrecks[level+1]. Choose one before you dive." "" \
        "    ${cyan}[1]  ${white}Reinforced hull     ${green}Full repair and +2 max hull" "" \
        "    ${cyan}[2]  ${white}Capacitor           ${green}+1 pulse per dive" "" \
        "    ${cyan}[3]  ${white}Cash out salvage    ${gold}+250 points" "" "" \
        "    ${dim}Air and pulses refill. The crew repairs one hull point.")
}

end_screen() {
    local heading="${red}SIGNAL LOST     ${white}$logbook"
    [[ $phase == won ]] && heading="${cyan}BACK ON DECK    ${white}All eight cores recovered."
    frame+=("" "" "" "    $heading" "" \
        "    ${dim}Wreck      ${white}$level / 3  $wrecks[level]" \
        "    ${dim}Pearls     ${violet}$pearls" \
        "    ${dim}Score      ${gold}$score    ${dim}Best  ${white}$best" "" \
        "    ${dim}Replay with ./undertow --seed $seed" "" "" \
        "    ${cyan}[R] ${white}Retry this seed    ${cyan}[N] ${white}New map    ${cyan}[Q] ${white}Quit")
}

draw() {
    frame=()
    if (( too_small )); then
        frame+=("Resize to 76 x 22 or larger. Q quits.")
    else
        case $phase in
            title) title_screen ;;
            guide) help_screen ;;
            dive) dive_screen ;;
            refit) refit_screen ;;
            quit) frame+=("" "" "   ${white}Abandon this run?   ${red}[Y] ${white}Yes    ${cyan}[N] ${white}Resume") ;;
            won|lost) end_screen ;;
        esac
    fi
    local sep=$reset$'\e[K\r\n'
    print -rn -- $'\e[H'"${(pj:$sep:)frame}"$reset$'\e[J'
}
