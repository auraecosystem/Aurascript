# macOS AppleScript examples

These examples are native macOS automation samples. They are not the AuraScript language runtime.

## Downloads organizer

`DownloadsOrganizer.applescript` sorts top-level Downloads files into `PDFs/` and `Images/`, merges PDFs, creates an image ZIP, and writes a report.

### Requirements

- macOS with Finder and AppleScript support
- Permission for Script Editor (or the host application) to control Finder
- `zip` (provided by macOS)
- Poppler's `pdfunite` for PDF merging; install with `brew install poppler`

### Run

1. Open the script in Script Editor.
2. Review the source and confirm the target Downloads folder.
3. Run it. The script displays a file-count summary and asks for confirmation before moving anything.
4. Review `Downloads/Lmlm_Report.txt`.

### Safety and behavior

- Only files directly inside Downloads are considered; subfolders are not traversed.
- Files are enumerated before any move operation begins.
- PDF and image moves are logged individually when an error occurs.
- The generated `merged.pdf` is excluded from later merge inputs.
- PDF and ZIP outputs are generated under temporary names and moved into place only after successful generation.
- Existing generated outputs are replaced only after a new output is ready.
- Source documents are moved, not deleted.
- The script has not been executed on macOS in this development environment. Run it against a test Downloads folder before using it with important files.

## Language-feature demonstrations

Keep language demonstrations separate from filesystem automation. Script-object inheritance, labeled handlers, folder-action handlers, raw Apple events, and library loading should each have focused tests that can be compiled and run independently on macOS.
