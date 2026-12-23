#!/usr/bin/env zsh
emulate -R zsh
source "${0:A:h:h}/lib/dive.zsh" || exit 1

fail() {
    print -u2 "Failed: $1 (seed $seed, dive $level, turn $turn)"
    exit 1
}

for sample in 0 1 5 97 65536 999999999; do
    new_run $sample
    for stage in 1 2 3; do
        (( stage == 1 )) || upgrade 2
        soundings $dock
        for pos in $cores $hunters; do
            [[ -n $distance[pos] ]] || fail 'unreachable objective or hunter'
        done
        (( charges == stage + 1 )) || fail 'capacitor'
        (( $#chart == width*height )) || fail 'chart size'
        (( $#cores == (stage == 1 ? 2 : 3) )) || fail 'core count'
    done
done

new_run 5
original="${(j::)chart}"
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
[[ $original == "${(j::)chart}" ]] || fail 'seed replay'
hunters=($((dock+2)) $((dock+5)))
chart[dock+3]=X
act ' '
(( $#hunters == 1 && charges == 1 )) || fail 'pulse range'
[[ $chart[dock+3] == '.' ]] || fail 'mine clearance'
act '.'
(( hunters[1] == dock+4 )) || fail 'hunter timing'
charges=0
act ' '
(( turn == 2 )) || fail 'empty pulse cost'

new_run 5
oxygen=1
act '.'
[[ $phase == lost ]] || fail 'out of air'
new_run 5
boat=$((dock+1))
recovered=$#cores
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
for moves in $dives; do
    for action in "${(@s::)moves}"; do
        [[ $phase == dive ]] || fail 'ended early'
        act "$action"
    done
    if (( level < 3 )); then
        [[ $phase == refit ]] || fail 'missed airlock'
        upgrade 1
    fi
done
[[ $phase == won && $score == 1620 ]] || fail 'final score'
print 'Dive tests passed.'
