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
- [x] use items as weapons
- [x] insert char from inventory to use it
- [x] unknown letters are terrain
- [x] health items
- [x] collect your corpse
    - [ ] drop full inventory chars
- [ ] treesitter parser highlighter
- [x] copy to new buffer on game start
- [x] highlight hurt
- [x] miss hits and dodges
- [x] delete to pickup
    - [ ] insert floor on delete
- [x] enemies drop loot
- [x] refactor to have types
- [ ] use registers for inventory
- [ ] nerd font chars
- [ ] animate cursor
- [ ] figure out how to disable on change event listener
- [ ] stats in status line
- [x] messages in split
- [ ] async enemy movements
- [ ] refactor all the code
- [x] show visible map and hide unexplored sections
    - [x] distance
    - [x] line of sight
- [ ] hand as reusable item
- [ ] wearable items
    - [x] wield slots
    - [x] durability on weapons
    - [ ] armour
- [ ] actions
    - [x] show inventory
    - [ ] show stats
    - [x] eat items from inventory
        - [x] eat affects attributes
        - [ ] different eat affects
        - [ ] eat corpses
    - [ ] configurable action leader
    - [ ] use which-key to show actions and inventory
    - [x] kick
    - [x] fuse items, by merging the item's stats
    - [x] look at items to see stats
    - [ ] build terrain, same but with terrain
      - [ ] pick up terrain, or only for in place
- [ ] vim features
    - [x] normal mode - move and attack
    - [x] cut/delete - pickup items
    - [x] insert - drop items
    - [x] change/replace - both pickup and drop
    - [x] visual - move without attacking ie sneaking
        - [x] an entity stat for sneakability
    - [x] yank - search, works in combination with sneaking
    - [ ] jumplist - ???
- [ ] item and enemy generation from dictionary
- [ ] item and enemy variations with different colours
- [ ] map generation
    - [x] generate random map progressively
    - [ ] have some structure to generated maps
    - [ ] new buffer for down
- [ ] performance
    - [x] write buffer once per tick
    - [x] store map as 2D array
- [ ] easy run
    - [ ] minimal neovim config with single command to run
    - [ ] slash screen
    - [ ] bundled exe?

