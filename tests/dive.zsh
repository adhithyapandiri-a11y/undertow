#!/usr/bin/env zsh
cd "$(dirname "$0")/.." || exit 1
source lib/dive.zsh || exit 1
source lib/screen.zsh || exit 1

fail() {
    printf '%s\n' >&2 "Failed: $1 (seed $seed, dive $level, turn $turn)"
    exit 1
}

for sample in 0 1 5 97 65536 999999999; do
    new_run $sample
    for stage in 1 2 3; do
        (( stage == 1 )) || upgrade 2
        soundings $dock
        for pos in "${cores[@]}" "${hunters[@]}"; do
            [[ -n ${distance[pos]} ]] || fail 'unreachable objective or hunter'
        done
        (( charges == stage + 1 )) || fail 'capacitor'
        (( ${#chart[@]} == width*height )) || fail 'chart size'
        (( ${#cores[@]} == (stage == 1 ? 2 : 3) )) || fail 'core count'
    done
done

new_run 5
original="${chart[*]}"
frame=()
dive_screen
[[ ${frame[2]} == *"Glass Reef"* && ${frame[9]} == "  ##@ "* ]] || fail 'initial display'
[[ ${frame[0]} == *"Best 0"* && ${frame[6]} == *"0/2"* ]] || fail 'initial counters'
act a
(( boat == dock && turn == 0 && oxygen == tank )) || fail 'wall cost'
hunters=()
chart[dock+1]='~'
act d
(( hull == 3 )) || fail 'hot vent'
act '.'
act a
act d
(( hull == 3 )) || fail 'safe vent'

new_run 5
[[ $original == "${chart[*]}" ]] || fail 'seed replay'
hunters=($((dock+2)) $((dock+5)))
chart[dock+3]=X
act ' '
(( ${#hunters[@]} == 1 && charges == 1 )) || fail 'pulse range'
[[ ${chart[dock+3]} == '.' ]] || fail 'mine clearance'
act '.'
(( hunters[0] == dock+4 )) || fail 'hunter timing'
charges=0
act ' '
(( turn == 2 )) || fail 'empty pulse cost'

new_run 5
oxygen=1
act '.'
[[ $phase == lost ]] || fail 'out of air'
new_run 5
boat=$((dock+1))
recovered=${#cores[@]}
oxygen=1
act a
[[ $phase == refit ]] || fail 'last breath docking'
upgrade 3
(( score == 350 )) || fail 'salvage bonus'

# A complete run on Glass Reef, The Narrows and Blackwater.
new_run 5
dives=(
    'ddd ssdddddwdwwwdddddddwass ssssawwaaaaaaasaaaaaaaww'
    'dddddd ddw dwdwwww.dddddssdddddsssssss.ssawwwwwwwwwaaaawwaaa.aasasssssdsssssaaaaaaawaaawwww'
    'dwwd.dd dddwdddddd ddddwdsssssssaasddwwwaawwwwaaaaaaasaa ssssdssaassaaaaaawwwwww'
)
for moves in "${dives[@]}"; do
    for (( i=0; i<${#moves}; i++ )); do
        [[ $phase == dive ]] || fail 'ended early'
        act "${moves:$i:1}"
    done
    if (( level < 3 )); then
        [[ $phase == refit ]] || fail 'missed airlock'
        upgrade 1
    fi
done
[[ $phase == won && $score == 1620 ]] || fail 'final score'
printf '%s\n' 'Dive tests passed.'
