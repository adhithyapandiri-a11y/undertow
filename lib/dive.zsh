# Use the same array offsets in both shells.
if [[ -n ${ZSH_VERSION:-} ]]; then setopt ksh_arrays; fi

# Positions are zero-based offsets into a row-major chart. The outer rim is
# solid, so the four offsets also work at the edge of navigable water.
typeset -ir width=23 height=15
typeset -ir dock=$(( 7*width + 1 ))
steps=(1 -1 23 -23)
wrecks=('Glass Reef' 'The Narrows' 'Blackwater')
readonly steps wrecks
typeset -a chart hunters distance cores
typeset -i seed rng level turn boat hull max_hull oxygen tank charges capacity
typeset -i recovered score pearls
typeset phase logbook

# Keep the wrecks reproducible even when a replay takes a different route.
roll() {
    (( rng = rng * 48271 % 2147483647 ))
    (( REPLY = rng % $1 + 1 ))
}

# Shortest swimming distances through the reef. Hunters only need a small
# part of the field, so stop expanding at their detection range.
soundings() {
    local -i origin=$1 limit=${2:-345} head=0 here next step
    local -a queue
    queue=("$origin")
    distance=()
    distance[origin]=0
    while (( head < ${#queue[@]} )); do
        here=${queue[head++]}
        (( distance[here] >= limit )) && continue
        for step in "${steps[@]}"; do
            (( next = here + step ))
            [[ ${chart[next]} == '#' || -n ${distance[next]} ]] && continue
            distance[next]=$(( distance[here] + 1 ))
            queue+=($next)
        done
    done
}

reef() {
    local -i x y i p length step
    chart=()
    for (( y=0; y<height; y++ )); do
        for (( x=0; x<width; x++ )); do
            if (( !x || !y || x == width-1 || y == height-1 )); then
                chart+=('#')
            else
                chart+=('.')
            fi
        done
    done
    for (( i=0; i<18+level*4; i++ )); do
        roll 18; x=$((REPLY+2))
        roll 13; y=$REPLY
        roll 2; step=$(( REPLY == 1 ? 1 : width ))
        roll 4; length=$((REPLY+1))
        (( p = y*width + x ))
        while (( length-- )); do
            [[ ${chart[p]} == '#' ]] && break
            chart[p]='#'
            (( p += step ))
        done
    done
    soundings $dock
    for (( i=0; i<${#chart[@]}; i++ )); do
        if [[ ${chart[i]} == '.' && -z ${distance[i]} ]]; then
            chart[i]='#'
        fi
    done
}

# Pick a free square in an inclusive rectangle, away from the airlock.
place() {
    local symbol=$1
    local -i x y p
    local -a candidates=()
    for (( y=$4; y<=$5; y++ )); do
        for (( x=$2; x<=$3; x++ )); do
            (( p = y*width + x ))
            [[ ${chart[p]} == '.' ]] && (( distance[p] > 3 )) && candidates+=($p)
        done
    done
    (( ${#candidates[@]} )) || return 1
    roll ${#candidates[@]}
    REPLY=${candidates[REPLY-1]}
    chart[REPLY]=$symbol
}

lay_chart() {
    local -i i
    local tile
    reef
    chart[dock]='O'
    cores=()
    hunters=()
    place '*' 16 21 1 5 || return 1
    cores+=($REPLY)
    place '*' 16 21 9 13 || return 1
    cores+=($REPLY)
    if (( level > 1 )); then
        place '*' 6 11 10 13 || return 1
        cores+=($REPLY)
    fi
    place '+' 12 20 5 9 || return 1
    place '+' 5 11 1 6 || return 1
    for tile in '$' '$' '$' '$' '$' '='; do
        place "$tile" 1 21 1 13 || return 1
    done
    for (( i=0; i<6+level*3; i++ )); do
        place 'X' 3 21 1 13 || return 1
    done
    for (( i=0; i<4+level*3; i++ )); do
        place '~' 3 21 1 13 || return 1
    done
    for (( i=0; i<2+level*2; i++ )); do
        place 'M' 6 21 1 13 || return 1
        hunters+=($REPLY)
    done
    for i in "${hunters[@]}"; do chart[i]='.'; done
    return 0
}

begin_dive() {
    local -i p previous=$dock route=0
    (( rng = (seed + 7919 * level) % 2147483646 + 1 ))
    until lay_chart; do :; done

    # Budget for one real round trip, including detours around rock.
    for p in "${cores[@]}" $dock; do
        soundings $previous
        (( route += distance[p] ))
        previous=$p
    done
    (( tank = route + 13 - 3*level ))
    oxygen=$tank
    boat=$dock
    turn=0
    charges=$capacity
    recovered=0
    phase=dive
    logbook="Bring all ${#cores[@]} cores back to the airlock O."
}

new_run() {
    seed=$1
    level=1
    hull=4
    max_hull=4
    capacity=2
    score=0
    pearls=0
    begin_dive
}

upgrade() {
    case $1 in
        1) (( max_hull+=2 )); hull=$max_hull ;;
        2) (( capacity++ )) ;;
        3) (( score+=250 )) ;;
        *) return 1 ;;
    esac
    (( hull < max_hull )) && (( hull++ ))
    (( level++ ))
    begin_dive
}

hit() {
    (( hull > 0 )) && (( hull-- ))
    logbook="$1  Hull -1."
}

collect() {
    case ${chart[boat]} in
        '*') (( recovered++, score+=100 ))
             logbook="Core secured.  +100"
             if (( recovered == ${#cores[@]} )); then
                 logbook="All cores secured! Return to O."
             fi ;;
        '$') (( pearls++, score+=60 )); logbook="Pearl recovered.  +60" ;;
        '+') (( oxygen+=10 )); logbook="Spare cylinder.  Air +10." ;;
        '=') (( charges++ )); logbook="Battery found.  Pulse +1." ;;
        'X') hit "Mine struck!" ;;
        '~') (( turn % 2 )) && hit "Scalded by a vent!"
             return ;;
        'O') logbook="Airlock locked. Collect the remaining cores."
             return ;;
        *) return ;;
    esac
    chart[boat]='.'
}

pulse() {
    local -i p removed=0
    local -a survivors=()
    soundings $boat 4
    for p in "${hunters[@]}"; do
        if [[ -n ${distance[p]} ]]; then
            (( removed++ ))
        else
            survivors+=($p)
        fi
    done
    hunters=("${survivors[@]}")
    for (( p=0; p<${#chart[@]}; p++ )); do
        if [[ -n ${distance[p]} && ${chart[p]} == X ]]; then
            chart[p]='.'
            (( removed++ ))
        fi
    done
    (( charges-- ))
    logbook="Sonar pulse. Threats cleared: $removed."
}

hunt() {
    local -i p next step best
    local -a survivors=()
    local -a occupied=()
    (( turn % 2 == 0 )) && soundings $boat 6
    for p in "${hunters[@]}"; do occupied[$p]=1; done
    for p in "${hunters[@]}"; do
        occupied[$p]=''
        best=$p
        if (( turn % 2 == 0 )) && [[ -n ${distance[p]} ]]; then
            for step in "${steps[@]}"; do
                (( next = p + step ))
                [[ -z ${distance[next]} || -n ${occupied[$next]} ]] && continue
                (( distance[next] < distance[best] )) && best=$next
            done
        fi
        if (( best == boat )); then
            hit "Hunter impact!"
        else
            occupied[$best]=1
            survivors+=($best)
        fi
    done
    hunters=("${survivors[@]}")
}

act() {
    local -i next=$boat
    case $1 in
        w) (( next-=width )) ;;
        s) (( next+=width )) ;;
        a) (( next-- )) ;;
        d) (( next++ )) ;;
        '.') ;;
        ' ') if (( !charges )); then logbook="No pulses left. Find a battery =."; return; fi ;;
        *) return ;;
    esac
    if [[ ${chart[next]} == '#' ]]; then
        logbook="Rock ahead."
        return
    fi
    (( oxygen--, turn++ ))
    logbook=''
    if [[ $1 == ' ' ]]; then
        pulse
    elif (( boat != next )); then
        boat=$next
        collect
    fi

    if (( boat == dock && recovered == ${#cores[@]} && hull > 0 )); then
        (( score += oxygen*5 + hull*25 ))
        if (( level == 3 )); then phase=won; else phase=refit; fi
        return
    fi
    hunt
    if (( hull <= 0 )); then
        phase=lost
        logbook="The pressure cracked your hull."
    elif (( oxygen <= 0 )); then
        phase=lost
        logbook="Your last cylinder ran dry."
    elif [[ -z $logbook ]]; then
        if (( recovered == ${#cores[@]} )); then
            logbook="Cargo full. Return to the airlock O."
        elif (( oxygen <= 12 )); then
            logbook="Air running low. Look for a cylinder +."
        else
            logbook="Recover the cores * and return to O."
        fi
    fi
}
