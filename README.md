# Back to the Future - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Back to the Future** (Pony Canyon, 1985) for the MSX, a 32 KB cartridge.

- **100 %** of the binary explained: 9,917 bytes of code and 22,851 of named data; not one byte unassigned.
- **51.6 %** of the instructions commented, 507 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The nine whole streets, with what they hide: [THE ROUNDS](docs/THE-ROUNDS.md). How it is played and what each enemy drops: [THE GAME](docs/THE-GAME.md).
- The secret menu and the clue that gives it away, the sneeze in the header and other finds: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/BackToTheFuture-disassembly/>
(in Spanish: <https://antxiko.github.io/BackToTheFuture-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `backtothefuture.rom` (sha1 `1a6a7513...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
