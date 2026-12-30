![Ebon Grid for Project Ebonhold — a blue satchel and a compartmented treasure chest in a bank vault](docs/banner.png)

<div align="center">

**Project Ebonhold · World of Warcraft 3.3.5a · v1.0.2**

**[Download EbonGrid-1.0.2.zip](https://github.com/egerborn/EbonGrid/releases/download/v1.0.2/EbonGrid-1.0.2.zip)** · [Release notes](https://github.com/egerborn/EbonGrid/releases/tag/v1.0.2) · [Report a problem](https://github.com/egerborn/EbonGrid/issues/new)

</div>

**Ebon Grid** gives your **Extended Bank** and **Warband Bank** one continuous grid each. When one bag ends, the next starts in the very next slot. You can scan an entire row without stopping at bag names or gaps.

With sixteen 26-slot bags, the default layout fits **416 slots into 28 rows**. The original layout takes 48 item rows plus the bag headings. Your items stay in their original bags.

## Install

1. Close WoW and download **[EbonGrid-1.0.2.zip](https://github.com/egerborn/EbonGrid/releases/download/v1.0.2/EbonGrid-1.0.2.zip)**.
2. Extract the **EbonGrid** folder into `Interface\AddOns`. Check that `Interface\AddOns\EbonGrid\EbonGrid.toc` exists.
3. Start the game, visit a banker and open **Extended Bank** or **Warband Bank**. The grid appears automatically.

Upgrading? Replace the old EbonGrid folder. Your saved settings carry over.

## At the bank

| Control | What it does |
| --- | --- |
| **Gold backpack** in the upper right | Hide the equipped bags to give their space to the grid. Click again to bring them back. |
| **Hover over an equipped bag** | Highlight its slots, including empty ones, without scrolling. |
| **Left-click an equipped bag** | Jump to its first row. |
| **Slot size − / +** | Resize item slots and equipped bags together. |
| **Click the percentage** | Reset the current bank to 100% (15 columns). |

**New in v1.0.2** · Equipped bags match the size and spacing of your item slots. When a row fills up, the remaining bags wrap onto the next row. At 125% with 16 bags, you’ll see 12 on the first row and 4 on the second. The grid uses the space left above them.

**Each bank remembers its own slot size.** The backpack toggle applies to both. Search, Sort, Purchase and the Warband gold controls remain available. Your inventory and regular bank keep their usual layout.

> [!TIP]
> Try **15 columns** in the Extended Bank for a quick overview and **12 columns** in the Warband Bank for larger icons. Switch tabs to compare them.

## Commands

| Command | Action |
| --- | --- |
| `/ebgrid` | Check both saved column counts and the current layout. |
| `/ebgrid 12` | Set the open bank to 12 columns. Choose any whole number from 10 to 18. |
| `/ebgrid bags` | Show or hide the equipped bags. |
| `/ebgrid off` | Restore Ebonhold’s original layout. |
| `/ebgrid on` | Turn the grid back on with your saved settings. |

## Compatibility

Ebon Grid uses Project Ebonhold’s built-in bank interface. It repositions the existing slot buttons and leaves item transfers to the game. It requires no separate bag addon.

Very large banks may keep the original layout to limit the number of active buttons. If a client update changes the bank window, use `/ebgrid off` and [open an issue](https://github.com/egerborn/EbonGrid/issues/new) with the affected tab, the output of `/ebgrid` and a cropped screenshot.

---

[Changelog](CHANGELOG.md) · Also for Project Ebonhold — [Demonic Portal Atlas](https://github.com/egerborn/DemonicPortalAtlas)
