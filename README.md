# sleepless_inventory_addons

Addon modules for ox_inventory and sleepless_inventory.

Uses ox_inventory when that resource is running. When sleepless_inventory is started, the modules call it directly. sleepless_inventory provides ox_inventory, so the dependency is satisfied by either inventory. Do not start both.

![](https://img.shields.io/github/downloads/Sleepless-Development/sleepless_inventory_addons/total?logo=github)
![](https://img.shields.io/github/downloads/Sleepless-Development/sleepless_inventory_addons/latest/total?logo=github)
![](https://img.shields.io/github/contributors/Sleepless-Development/sleepless_inventory_addons?logo=github)
![](https://img.shields.io/github/v/release/Sleepless-Development/sleepless_inventory_addons?logo=github)\
[![](https://badges.5metrics.dev/sleepless_inventory_addons/serverRank.svg?style=for-the-badge)](https://5metrics.dev/resource/sleepless_inventory_addons)
[![](https://badges.5metrics.dev/sleepless_inventory_addons/servers.svg?style=for-the-badge)](https://5metrics.dev/resource/sleepless_inventory_addons)
[![](https://badges.5metrics.dev/sleepless_inventory_addons/players.svg?style=for-the-badge)](https://5metrics.dev/resource/sleepless_inventory_addons)

## Modules

### backItems

Shows weapons and other configured items on the player while they are in the inventory. Slot groups, priority, and attachment offsets are set in `backItems/config.lua`. Attached items hide in most vehicles and while noclip is on.

### dragCraft

Craft by dragging one inventory item onto another. Recipes in `dragCraft/config.lua` name the two ingredients, how long the craft takes, and what it produces. A result can be a fixed amount or a random range, and client or server callbacks can cancel the craft.

### itemCarry

Plays a carry animation and attaches a prop while the player holds one configured item, such as a box or a TV. A second carry item is refused. If one is created while they are already carrying, it is removed and dropped on the ground. Items are set in `itemCarry/config.lua`.

## 🙏🏻 Credits
Big Thanks to [Zoo](https://github.com/FjamZoo) from renewed scripts. the Backitems section of this resource relies heavily on code and research he did for [Renewed-Weaponscarry](https://github.com/Renewed-Scripts/Renewed-Weaponscarry).

## 📃 Documentation

https://sleeplessdevelopment.dev/docs/inventoryaddons

## 💾 Download

[sleepless_inventory_addons.zip](https://github.com/Sleepless-Development/sleepless_inventory_addons/releases/latest/download/sleepless_inventory_addons.zip)
