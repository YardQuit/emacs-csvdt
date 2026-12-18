# Checks

Differential checks of the front end against the binary it wraps. They are
not the test suite: `test/run-tests.sh` pins behaviour that is decided, and
these ask, over generated input, whether a run from Emacs gives what csvdt
gives. Run them before a release:

```bash
checks/run-checks.sh                    # every check, against the csvdt on the PATH
checks/run-checks.sh emacs_selection    # one, by name
CSVDT=/path/to/csvdt checks/run-checks.sh
```

csvdt.el assembles, encodes and decodes text on the way through, and decides
which records a selection covers.

| check | question |
| --- | --- |
| `emacs_whole_buffer.el` | Does a run from Emacs give what the shell gives, byte for byte, for the same input and arguments? |
| `emacs_selection.el` | Does a selection send exactly the records it touches, each once? The buffer is built from records whose byte spans are known here by construction, so the reference does not share the code under test. |
| `emacs_compat.el` | Does the package keep to the Emacs its header asks for? Every function it uses, against the version Emacs's own NEWS files date it to. |

## Whether they work

A check that cannot fail is worse than no check, so each has been run against
a front end broken on purpose: a selection that does not reach out to whole
records or sends two banked stretches' record twice (`emacs_selection.el`),
and the package calling `string-search` or a 29-only `pos-bol`
(`emacs_compat.el`).

`emacs_compat.el` is the loosest of them and says so in its own comments. The
exact answer is byte-compiling under the oldest Emacs supported.
