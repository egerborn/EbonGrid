# Changelog

## [1.0.2](https://github.com/egerborn/EbonGrid/releases/tag/v1.0.2) · Matching bag and item sizes

- Equipped bags now follow the slot size saved for each bank. Change the size with **−** or **+**, or click the percentage to reset that tab to 100%.
- Extra bags wrap onto a second row. The item grid expands into the space saved by the smaller bag area.
- Paged banks reserve room for the navigation arrows. Hiding the bags still gives the full area to item slots.
- Turning Ebon Grid off restores the original bag size and layout.

Upgrade directly from 1.0.0 by replacing the EbonGrid folder. Your saved sizes and bag visibility preference carry over.

## [1.0.0](https://github.com/egerborn/EbonGrid/releases/tag/v1.0.0) · First stable release

- Display the contents of each extra bank tab in a continuous grid with no gaps between bags.
- Show or hide equipped bags with the gold backpack button.
- Highlight a bag’s slots on hover and scroll to them on left-click.
- Adjust slot size from 10 to 18 columns and save it separately for Extended Bank and Warband Bank.
- Keep the original layout available with `/ebgrid off` and use it automatically for exceptionally large banks.

The Lua code is unchanged from the tested 0.4.1 preview. Existing settings carry over.
