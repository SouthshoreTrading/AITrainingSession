# From Prompt to Tested Code

A hands-on workshop: take a one-line stakeholder request to a verified, reviewed code change with an AI coding assistant. All data in this repository is fictional.

## Quick start

1. **Clone** this repository, or download it as a ZIP and unzip it.

   ```
   git clone https://github.com/SouthshoreTrading/AITrainingSession.git
   ```

2. **Open the workspace** in VS Code: *File > Open Workspace from File…* and choose `workshop.code-workspace`. Then open a terminal: *Terminal > New Terminal*.

3. **Install the session tools** (Node.js, and Git if you need it). Everything goes into `.tools/` inside this folder; nothing on your machine changes.

   | Windows | macOS / Linux |
   | --- | --- |
   | `.\setup.cmd` | `./setup.sh` |

   It ends with one line: `PASS` or `FAIL`. On `FAIL`, post `setup.log` in the Teams chat.

4. **Check and view** the starter application:

   | Windows | macOS / Linux |
   | --- | --- |
   | `.\check.cmd` | `./check.sh` |
   | `.\show.cmd` | `./show.sh` |

   `show` serves the attendance page at http://localhost:3000.

5. **Start Claude Code** in the same terminal: `claude`.

## During the session

When the trainer releases new material, run `sync` with the name they announce, for example `.\sync.cmd stage3` or `./sync.sh stage3`. Your own work is saved first.

## What's here

| Folder | Contents |
| --- | --- |
| `src/` | The attendance application |
| `test/` | Its tests |
| `exercises/` | One folder per stage: worksheets and prompt templates |
| `tools/` | The scripts behind setup, check, show and sync |

Delete this folder to remove everything the workshop installed.
