# Undertow

A turn-based submarine game for zsh and Bash. Recover eight cores across three wrecks and get back to the airlock after each dive. Every move costs air, but you can take as long as you like to plan it.

## Play

Use an interactive terminal at least **76 columns wide and 22 rows tall**. You need Git to clone the repository and either zsh or Bash to play. Tested on macOS with zsh 5.9, Bash 3.2 and Bash 5.3.

```sh
git clone https://github.com/adhithyapandiri-a11y/undertow.git
cd undertow
./undertow
```

Press **Enter** to dive. You start at the airlock. Move your submarine `@` over each core `*`, then return to `O` to dock. The airlock becomes visible when you move off it.

`./undertow` prefers zsh and falls back to Bash when zsh is unavailable. You can also run `bash ./undertow` or `zsh ./undertow` directly. For hosts that ask you to select a Bash script, choose **`play.sh`** and keep the full repository together.

![Glass Reef on turn three. A hunter is one tile above and one tile to the right of the submarine.](docs/glass-reef.png)

**Try this opening.** Run `./undertow --seed 5`, press **Enter**, then press **D** three times to reach the position above. The hunter is about to move. Press **Space** to clear it, or head south to save your pulse.

## Controls

| Key | Action |
| --- | --- |
| Arrow keys or `W` `A` `S` `D` | Move one tile |
| `Space` | Clear mines and hunters within four steps through water |
| `.` | Wait one turn |
| `?` | Open or close the field guide |
| `1` / `2` / `3` | Choose a bonus between dives |
| `R` / `N` | Retry the same seed or start a new map after a run |
| `Q` | Quit. During a dive, press `Y` to confirm or `N` to resume |

## Surviving a dive

Moving, waiting and firing sonar each cost **one air**. Bumping into rock (`##`) costs nothing. You can dock on your last breath if you have all the cores.

- **Hunters `M`** move every other turn when they're within six steps through water. Contact destroys the hunter and costs one hull point.
- **Mines `X`** explode on contact and cost one hull point.
- **Vents `!` and `~`** switch every turn. Entering a hot vent costs one hull point. Wait until it shows `~` to cross safely. A vent can heat up under you without causing damage.
- **Supplies** are collected as you pass over them. A cylinder `+` adds 10 air and a battery `=` adds one sonar pulse.

Check **On your next turn** before crossing a vent. Hunters move on the turns when vents are safe to enter.

## Scoring and upgrades

Glass Reef has two cores. The Narrows and Blackwater have three each. Each core earns **100 points** and each optional pearl `$` earns **60**. Docking adds **5 points per air** and **25 per hull point** remaining.

Between dives, the crew refills your air and sonar and repairs one hull point. Pick one bonus before heading back out.

| Key | Bonus | Effect |
| --- | --- | --- |
| `1` | Reinforced hull | Fully repair the hull and raise its maximum by two |
| `2` | Capacitor | Start each remaining dive with one extra pulse |
| `3` | Cash out salvage | Take 250 points immediately |

Your best score is saved in `~/.local/state/undertow/best`, or under `$XDG_STATE_HOME/undertow/best` if set. Only the best score persists between sessions.

## Install and replay

To launch the game from any directory, run these commands inside the cloned repository.

```sh
./undertow --install
~/.local/bin/undertow
```

The installer creates a symbolic link, so keep the repository in place. If `~/.local/bin` is on your `PATH`, you can launch the game with just `undertow`.

The seed at the top of the screen recreates all three maps. Use any number from 0 to 999999999.

```sh
./undertow --seed 5
NO_COLOR=1 ./undertow
./undertow --help
```

## Tests

Run `bash tests/dive.zsh` or `zsh tests/dive.zsh` from the repository root. The tests cover map generation, hazards, upgrades, last-breath docking and a complete 1,620-point run on seed 5.
