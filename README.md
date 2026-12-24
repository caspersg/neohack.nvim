# neohack.nvim
Traditional Roguelike game built inside neovim and ported to love2d so it can be played without neovim too.

[Download the exe](https://github.com/caspersg/neohack.nvim/releases/)

Game is currently a Proof of Concept.

## Introduction

![neovim](screenshots/neohack.png)

Move your cursor to move your player.

Because you have vim motions, your player can attack and teleport from a distance.

Move to an enemy to attack it.

Delete items to pick them up.

Insert text to drop items from you inventory, then pick it up to reorder inventory.

Yank to search.

Visual mode is sneaking which searches, avoids attacking, and avoids being hit.

## Play

### As a Neovim plugin
Install neovim, Clone the repo, and run `./start.sh`

This starts neovim with a custom config designed to play the game.

### On windows
Download the [latest zip](https://github.com/caspersg/neohack.nvim/releases/), unzip, run Neohack.exe

### On linux
Clone the repo, run `make run`

### build

`make dist`

packages are under releases

## Dependencies

- [neovim](https://neovim.io/) 0.12 for the neovim version
- [which-key](https://github.com/folke/which-key.nvim) for the neovim menus
- [love2d](https://love2d.org/) 11.5.02 for the standalone version
- [rotlove](https://github.com/caspersg/rotLove) modified fork to add roguelike text display support to love2d
- [boon](https://github.com/camchenry/boon/releases/download/0.4.0/boon-linux-amd64.zip) build tool


## TODO
- [x] Proof of Concept
    - [x] basic controls
    - [x] good enough performance
    - [x] explore some features
    - [x] enough vim features to try out an exe for windows
    - [ ] neovim plugin mode to use your code as the map (reintroduce this mode)
- [ ] refactor all the code
    - [x] add features first
    - [x] refactor to have types
    - [ ] have actually nice code
    - [ ] unit tests
    - [ ] performance
- [x] basics
    - [x] track cursor movement
    - [x] bounce off walls
    - [x] collect coins
    - [x] hit enemies
    - [x] hurt by enemies
    - [x] 4 way enemy movement
    - [x] randomized movement
    - [x] player death
    - [x] enemy death
    - [x] more diverse movements
    - [x] highlight hits
    - [x] deal with player changes
    - [x] scan for new enemies when inserted
    - [x] highlight enemies
- [x] item basics
    - [x] use items as weapons
    - [x] insert char from inventory to use it
    - [x] unknown letters are terrain
    - [x] health items
    - [x] collect your corpse
- [x] copy to new buffer on game start
- [x] highlight hurt
- [x] miss hits and dodges
    - [x] move to floor in order to dodge
- [x] delete to pickup
    - [x] insert floor on delete
- [x] enemies drop loot
- [ ] visuals
    - [ ] nerd font chars
    - [ ] animate cursor
    - [ ] treesitter parser highlighter
    - [ ] figure out how to disable on change event listener
    - [x] stats in status line
    - [x] messages in split
    - [x] animate attacks
    - [x] highlight on attack animation
- [ ] async enemy movements
- [x] show visible map and hide unexplored sections
    - [x] distance
    - [x] line of sight
- [x] hand as reusable item
- [ ] actions
    - [x] show inventory
    - [x] wearable items
        - [x] wield slots
        - [x] durability on weapons
        - [x] armour
        - [x] wear on different body slots
    - [x] show stats
    - [x] eat items from inventory
        - [x] eat affects attributes
        - [ ] different eat affects
        - [x] enemy corpses as items
        - [x] kick enemy corpses to get drops
        - [x] eat corpses
    - [ ] configurable action leader
    - [x] use which-key to show actions and inventory
    - [x] kick
    - [x] fuse items, by merging the item's stats
    - [x] look at items to see stats
    - [ ] say / speak
        - [x] say spells and cast on enemy names
        - [x] say buffs
    - [x] spells
        - [x] affect enemies
        - [x] affect items
        - [x] permanent stat effects
        - [x] temporary stat effects
        - [x] generate random spell effects
        - [ ] add more specific effects
    - [ ] build terrain, same but with terrain
      - [ ] pick up terrain, or only for in place
    - [x] rename item
- [ ] movement
  - [ ] restrict teleport with an item
- [ ] physics
  - [ ] entity weight
  - [ ] entity strength
  - [ ] force
  - [ ] knockdown
  - [ ] kick acceleration
  - [ ] bump acceleration
  - [ ] pickup weight
  - [ ] teleport acceleration?
  - [ ] water and density?
  - [ ] slippery floor?
- [ ] entity component system
  - [ ] refactor
    - [x] extract all features into components
    - [x] all player actions can be performed by entities
    - [x] enemy sneak makes them not visible
    - [ ] use the same move logic for everything
  - [x] ai for entities to choose action
    - [x] choose target
    - [x] choose other actions
  - [x] kick player
  - [ ] control player movement with a spell
  - [x] enemies have inventory
  - [x] player and enemies drop inventory the same way
  - [x] enemies have view_distance
  - [x] target for enemies
  - [ ] target for friends
  - [x] enemies pickup items
    - [ ] but don't pickup everything
  - [x] enemies use weapons
  - [ ] npcs
- [ ] friends
    - [x] enchant enemies into friends
    - [x] friend follows player
    - [x] friend attacks enemies
    - [ ] friend follows enemies
    - [ ] friend instructions attack/follow/pickup
    - [x] friend does something to player heal on bumped
    - [x] bring item to life as a pet
- [ ] vim features
    - [x] normal mode - move and attack
    - [x] cut/delete - pickup items
    - [x] insert - drop items
    - [x] change/replace - both pickup and drop
    - [x] visual - move without attacking ie sneaking
        - [x] an entity stat for sneakability
        - [x] steal items from entity inventory
    - [x] yank - search, works in combination with sneaking
    - [ ] paste - ???
    - [ ] jumplist - ???
    - [ ] use registers for inventory
    - [x] insert to run actions
    - [ ] dot repeat
        - doesn't seem possible, as game loop sets the last change
    - [ ] macros
    - [ ] marks not working
    - [ ] undo?
- [x] varied entities
    - [x] item and enemy generation from dictionary
    - [x] item and enemy variations with different colors
- [ ] map generation
    - [x] generate random map progressively
    - [x] have some structure to generated maps
    - [x] new buffer for down
    - [ ] add enemies and items in a later stage
    - [ ] pick a selection, not fully random
- [ ] buffer as multidimensional movement
    - [ ] :bprev dig lower, :bnext dig higher
    - [ ] allow entities to do it too
- [ ] performance
    - [x] write buffer once per tick
    - [x] store map as 2D array
- [ ] vim tutor/tutorial map
    - [ ] teach basic vim motions as game mechanics
- [ ] easy run
    - [x] minimal neovim config with single command to run
    - [ ] slash screen
- [ ] love2d
    - [x] win exe
    - [x] make run for linux
    - [ ] reimplement vim motions
      - [x] hjkl
      - [x] words
      - [x] ftFT
      - [ ] counts
    - [x] reimplement which-key
    - [ ] modes
      - [x] v sneak
      - [ ] V aiming
      - [ ] C-v - other TODO: what should this mode do?
      - [x] colored cursor and status line for different modes
    - [ ] try different timers for each entity
      - [ ] async movement
    - [ ] change events
      - [ ] insert for commands

