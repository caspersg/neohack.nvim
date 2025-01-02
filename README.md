# neohack.nvim
Roguelike game built inside neovim

Move your cursor to move your player.
Because you have vim motions, your player can attack and teleport from a distance.
Move to an enemy to attack it.
Delete items to pick them up.
Insert text to drop items from you inventory, then pick it up to reorder inventory.
Yank to search.
Visual mode is sneaking which searches, avoids attacking, and avoids being hit.

Actions
- <leader>i show inventory
- <leader>l look at item in inventory
- <leader>w wield item as weapon
- <leader>f fuse multiple items into one item
- <leader>k kick in a direction

## TODO
- [ ] refactor all the code
    - [x] add features first
    - [x] refactor to have types
    - [ ] have actually nice code
    - [ ] unit tests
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
- [ ] entity component system
  - [ ] refactor
  - [ ] enemies have inventory
  - [ ] player and enemies drop inventory the same way
  - [ ] enemies pickup items
  - [ ] enemies use weapons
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
        - [ ] steal items
    - [x] yank - search, works in combination with sneaking
    - [ ] paste - ???
    - [ ] jumplist - ???
    - [ ] use registers for inventory
    - [x] insert to run actions
    - [ ] dot repeat
        - doesn't seem possible, as game loop sets the last change
    - [ ] macros
- [x] varied entities
    - [x] item and enemy generation from dictionary
    - [x] item and enemy variations with different colours
- [ ] map generation
    - [x] generate random map progressively
    - [x] have some structure to generated maps
    - [x] new buffer for down
- [ ] performance
    - [x] write buffer once per tick
    - [x] store map as 2D array
- [ ] vim tutor/tutorial map
- [ ] easy run
    - [x] minimal neovim config with single command to run
    - [ ] slash screen
    - [ ] bundled exe?

