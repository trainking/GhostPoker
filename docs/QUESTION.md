# Questions and Assumptions

This file tracks product/rules questions encountered while building the first playable Love2D version.

## First Playable Scope

- The current playable build implements normal-card play only. Ghost selection, ghost cards as wildcards, and active ghost-slot effects are not yet implemented.
- Start Game currently enters the table directly, skipping setup and ghost selection, so the first test loop is playable immediately.
- The first playable build uses one local human player, Player A, and three simple AI players.

## Rule Assumptions

- Starting score is set to 100 and base score to 10 for the first playable build. The design docs mention 10 as a starting score in places, but that makes the hunt phase end almost immediately.
- AI always plays the smallest legal hand it can find; otherwise it passes.
- The first pass/play action of each player in a round triggers the draw/hunt step before resolving the chosen action.
- Equal-value hands do not beat the current best hand in this version.

## Open Questions

- Should the first public playable version prioritize ghost cards as wildcards before ghost-slot persistent effects, or implement a small hand-picked set of ghost-slot effects first?
- Should local multiplayer reveal all players' hands, or should Player A remain the only visible hand while AI hands stay hidden?
- What should the default starting score be: 10 as in the current rule draft, or a larger test value that gives the hunt phase room to breathe?
- Should the game require the setup and ghost-select screens before table entry once the first playable loop is stable?
