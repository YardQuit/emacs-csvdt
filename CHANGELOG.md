# Changelog

Up to 1.4.1 csvdt.el lived in the csvdt repository, in `emacs/`, and took
csvdt's version number; the entries below up to there are the Emacs parts of
csvdt's own changelog. csvdt itself is now kept in
[Tuatara-Editor/tuatara-csvdt](https://github.com/Tuatara-Editor/tuatara-csvdt).

## Unreleased

- A repository of its own, with its history. csvdt.el has a version of its
  own from here, and no longer has to match csvdt's.
- Installed with `package-vc-install` from this repository. The
  `emacs-csvdt` RPM is no longer made.
- The tests are in `test/` and run against the csvdt on the `PATH`, or
  the one `CSVDT` names. The checks against the binary that lived in
  csvdt's `checks/` are in `checks/`.

## 1.3.0

- The run summary and `csvdt-describe-run` say "1 line", not "1 lines".
- `csvdt-executable`, `csvdt-output-mode` and `csvdt-default-arguments`
  are risky local variables, so Emacs asks before a file's local
  variables set them, and does not offer to trust them for good.
- A run still going when Emacs exits is stopped and its temporary input
  file removed, where it was left behind.

## 1.2.0

A run on a region, a rectangle or banked lines gives csvdt the whole
accessible buffer and `--lines` with the lines selected, and csvdt widens
them to whole records. The package's own reading of the buffer for quoted
fields, the header and the dialect is gone, and so is the refusal of a run
on part of the buffer under `--comment`. The summary shows csvdt's note of
the lines it took, as `, widened to whole records: lines 2-3`.

Because csvdt reads the buffer from the top, `-d` with one column measures
the first selected row from the row before it, banked or not, where it used
to measure across the selection alone, and the output comes in buffer order
whatever order the ranges arrived in.

## 1.1.0

- csvdt runs in the background, so Emacs stays free during a long run; a
  failed run is reported in the echo area. Placing many selected ranges
  takes one pass over the buffer instead of one per range. With
  `--comment` in the arguments a region run is refused, and the new option
  `csvdt-comment-options` lists the names that count.
- Any word in the arguments that is neither an option nor an option's
  value is refused by name, since the package gives csvdt the input file
  itself. Only a file was refused before, and anything else reached csvdt,
  whose message named the temporary file. A value written apart from
  `--flexible`, as in `-f fix`, is shown joined: `-f=fix`.

## 1.0.0

- First release: csvdt run over a buffer or a selection, naming what it
  resolved.
