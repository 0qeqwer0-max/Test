# C++ review, spec only

`student.cpp` is the exact code from the user's message, including blank lines, indentation and spelling. No main/includes were supplied. `wrap.cpp` adds iostream/string, `using namespace std`, and one function per section. `#line` preserves original line numbers; separating functions avoids creating an artificial duplicate `sum` declaration between exercises.

## Reproduce the evidence

From this folder:

```sh
LC_ALL=C g++ -Wall -Wextra -O1 -c wrap.cpp -o /dev/null 2> gpp_output.txt
# exit 1: real original-code errors

g++ -Wall -Wextra -O1 -fno-diagnostics-show-caret -c syntax_fixed_part2.cpp -o /dev/null 2> syntax_fixed_part2_output.txt
# exit 0: real warnings after syntax fixes only

g++ -Wall -Wextra -O1 -fno-diagnostics-show-caret -c scope_probe_part3.cpp -o /dev/null 2> scope_probe_part3_output.txt
# exit 1: reveals the missing semicolon after providing Row
```

Compiler used: g++ (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0. `gpp_output.txt` is unedited output. `compiler_excerpt.txt` and `warning_excerpt.txt` select diagnostic lines verbatim for the terminal scenes. No invented compiler text is labelled as compiler output. The squiggle labels are short English paraphrases, not verbatim quotes.

`syntax_fixed_part2.cpp` fixes only the missing semicolon, `invome`, and the four disconnected `endl` statements. `scope_probe_part3.cpp` adds an outer Row declaration solely to expose the missing semicolon. This probe is not a fix: Row is still uninitialized. These modified passes are labelled separately from the original run. Source excerpts are disabled for these passes because #line maps them to the unchanged original file.

## Render

From the repo root:

```sh
scripts/validate_spec.sh examples/cpp/cpp_review_spec.json
MK_SPEC=examples/cpp/cpp_review_spec.json scripts/fresh.sh scripts/load_repo.st scripts/spec_video.st
```

The video comes solely from `cpp_review_spec.json` and source/evidence text files. All scene building uses the shared pipeline. There is no custom Smalltalk scene script. Arabic captions distinguish compiler errors, modified-pass warnings and my logical review.

## Assumptions and limits

- The first exercise's array bounds are correct. Printing every matching position may be intended, not a bug. Missing not-found output/newlines are usability suggestions.
- For income, proposed logic assumes nonpositive values are a stop signal and should not be included. The original do/while permits out-of-bounds access, uses an uninitialized index, reads unused slots and computes the wrong denominator. The proposed diff is an explanation snippet, not a separately executed complete program.
- For grades, the proposal assumes six students and six subjects, and keeps the total separate rather than overwriting subject six. If the last column was intended to hold a total for five subjects, the right denominator/storage shape differs. The intent was not supplied, so this is labelled as an assumption.
- No original or corrected program was run interactively. Only compilation was executed. No claim about runtime test coverage.
- Silent video, no face or mouth animation. Timings for content authoring, validation and rendering are documented in `docs/AUTHORING_COST.md`.

Raw original diagnostics were reproduced a second time with `LC_ALL=C` and compared byte-for-byte successfully. There are 15 compiler error lines in the original run (including repeated Row/endl uses), not 15 independent logical bugs. The second pass reports four real initialization warnings. The missing grade-string semicolon is only shown as compiler-confirmed after the separate Row scope probe.
