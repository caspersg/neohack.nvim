# neohack.nvim
Roguelike game built inside neovim

Move your cursor to move your player.
Move to an enemy to attack it.
Because you have vim motions, your player can attach and teleport from a distance.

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
- [ ] eat letters
- [x] health items
- [x] collect your corpse
- [ ] treesitter parser highlighter
- [ ] reset buffer settings on game end, so you can play in your code
- [ ] copy to new buffer on game start
- [ ] highlight hurt
- [ ] miss hits
- [ ] async enemy movements
- [ ] refactor all the code
- [ ] show visible map and hide unexplored sections
- [ ] map generation
    - [x] generate random map progressively
    - [ ] have some structure to generated maps
- [ ] performance
    - [x] write buffer once per tick
    - [x] store map as 2D array
