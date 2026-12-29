# Round 33: the record audited against the tree

Base `origin/round-23` at `1b16269` (tree `9d536bb`). This round changes no code, no default and no
behaviour. It checks the record the previous eight rounds left behind against the tree those rounds
produced, and fixes the record where it was wrong.

Every number below was taken on this box: 1 vCPU, 2 GB, Pharo 12 from `get.pharo.org/120+vm`, g++ 11.4,
with `native/libmkraster.so` built from the commit under test.

## 1. The eight notes, the index and the links: pass, one defect

| round | note | in `docs/INVENTORY.md` 0a | link resolves |
| --- | --- | --- | --- |
| 25 | `ROUND25_NATIVE_RASTERISER.md` | yes | yes |
| 26 | `ROUND26_LOOK.md` | yes | yes |
| 27 | `ROUND27_CANVAS_WRITE.md` | yes | yes |
| 28 | `ROUND28_PATH_SELECTION.md` | yes | yes |
| 29 | `ROUND29_ONE_RECORD.md` | yes | yes |
| 30 | `ROUND30_SCALED_COMPOSITE.md` | yes | yes |
| 31 | `ROUND31_CAIRO_SURFACE.md` | yes | yes |
| 32 | `ROUND32_FILTER_IN_MOTION.md` | yes | yes |

All eight files exist, all eight are in the table, and every relative link target in the table resolves
to the file it names (each `[...](...)` target resolved against the docs directory). Nothing was
missing and no link was broken.

One defect, fixed here: section 0a's heading read "Round notes index (25 to 31)" while the table
carried 32. It reads 25 to 33 now, and round 33's row is this audit.

## 2. Every claimed commit, and the tree it produced: pass

| claimed in | hash | resolves to | tree |
| --- | --- | --- | --- |
| round 27 | `a7dd2ed` | `a7dd2ed83eba82be430493df229bce37fdd51426` | `56d1b135cd5a709f0abdf8aaa8bff70c4e6c315b` |
| round 27 | `0541866` | `054186677a69faad9dd4cc16457c7d09d5f2f115` | `6b9ac83b86fc852e8fbdd5d1e3740a63ba40d152` |
| round 27 | `e5ae9de` | `e5ae9de9ecb0fba0360f7498aa4f389f985d6cfb` | `960d9f1f24e550c4104e980e9ccd7a31ec5daeca` |
| round 26 | `0a130e5` | `0a130e5e615230055b8647defe2c4dc2f87e5aa1` | `80789de1a05424222592b14a33dc0d7e2a636476` |
| rounds 30, 31, 32 | `7afebbb` | `7afebbb492a3c82dc81e083632e12e91e9878c4b` | `45ebb94d13bbe0b04308efa827a731d51f335964` |

Every hash the eight notes name resolves to a commit in the branch's history. None is invented.

The second half of the check is empty: no note claims a tree hash for any commit, so there is nothing
to match against. `CHANGELOG.md` and `INVENTORY.md` name none either. If the record is meant to carry
the tree each round was pushed at, it does not carry it anywhere in the repo.

## 3. Test counts: all nine match, six notes do not say what they measured

The suite re-run at each round's head, `PHARO_DIR=<image> scripts/fresh.sh scripts/run_tests.st`, with
the library built from that commit:

| commit | round | claimed | re-run | failures / errors |
| --- | --- | --- | --- | --- |
| `660e3d6` | 25 | 233 | **233** | 0 / 0 |
| `29e237e` | 26 | 248 (CHANGELOG) | **248** | 0 / 0 |
| `0541866` | 27, mid-round | 258 | **258** | 0 / 0 |
| `e5ae9de` | 27 | 261 | **261** | 0 / 0 |
| `bf2b79b` | 28 | 274 | **274** | 0 / 0 |
| `08d8a63` | 29 | 284 | **284** | 0 / 0 |
| `7afebbb` | 30 | 286 | **286** | 0 / 0 |
| `edca5a5` | 31 | 286 | **286** | 0 / 0 |
| `1b16269` | 32 | 287 | **287** | 0 / 0 |

The head runs 287 tests, 0 failures, 0 errors, which is what round 32 and the changelog claim for it.
Every earlier count is the count its own round ran: none of them is a stale head figure passed off as a
measurement.

What is missing is the tie. Only the round 27 note names the commits its counts belong to (`0541866`
for 258, `e5ae9de` for 261). Rounds 25, 28, 29, 30, 31 and 32 state a count and no head, so a reader
cannot tell from the note which tree it was measured on. The table above is that tie, and it is the one
thing this audit adds that the notes should have carried themselves.

## 4. Milliseconds: two of three reproduce, one does not

Harness: `MK_SPEC=... MK_SCENE=n MK_W=... MK_H=... MK_FPS=20 MK_MEMO=0 MK_NATIVE_DIR=<repo>/native
scripts/fresh.sh scripts/load_repo.st scripts/spec_worker.st`, with `draw_ms / frames` read from the
job's own profile line. Every run is a fresh image, so every run is a cold image, and round 32 records
that the first scene in a cold image reads high (its 44.5 ms row against 18.0 warm).

| figure | claimed | measured here | verdict |
| --- | --- | --- | --- |
| round 31 section 2, `look/ao_pair` s1, 960x540, 50 frames | 18.0 ms/frame | 19.4, 20.8, 23.0 | reproduces at the edge: 8% high on the best run, 28% on the worst |
| round 29 section 3, `look/ao_pair` s1, 1920x1080, 50 frames | 25.2 ms/frame | 25.1, 30.0 | reproduces: 0.4% on the first run, 19% high on the second |
| round 30 section 5, `camera/camera_param` s4, 1920x1080, 100 frames | 14.1 ms/frame | 28.7, 29.8 | does not reproduce: twice the claim |

The third is not only this box. As a calibration I re-ran the one scene none of these rounds touched,
`look/studio_still` s1 at 1920x1080 on the pure `aa: 2` path: **977 ms/frame here**, against 665.8
(round 29), 658.6 (round 31) and 833.3 (round 32) in the notes, so this machine is 1.2 to 1.5 times
slower than the one that wrote them. A 1.5 times factor turns 14.1 into 21, not 28.7.

The record does not hold that row tightly either. The same scene at the same size is 22.9 ms in round
29, 15.3 in round 31, and 17.2 and 17.8 in round 32: a 1.5 times spread inside the record, with no note
saying what moved. Nothing here says the frame is slower now, the digests are unchanged and the code
path is the same. It says the millisecond column is a single reading on a noisy box, presented as a
figure.

## 5. Claims about the code: all present, four exceptions

Checked at head `1b16269`. Every file a note names exists (`native/mkr2_layout.json`,
`native/mkr2_layout.h`, `src/MK-Native/MKRasterLayout.class.st`, `scripts/gen_abi.py`, the four
`docs/round26_*.png`, the `examples/look` and `examples/mesh_edit` specs). Every class exists
(`MK3DRasterPath`, `MK3DPathSelection`, `MK3DNativeRasterizer`, `MK3DRotatedTest`, `MK3DAbiTest`,
`MK3DDirectTest`, `MK3DLookTest`, `MK3DBandTest`). Every selector exists (`studioTermNormal:vd:roughness:`,
`ambientOcclusion`, `worldBounds:`, `shadowBox:`, `fanFlat:depth:word:`, `canWriteDirectOn:surface:`,
`imageSurfaceFor:w:h:pitch:format:`, `frameWords`, `supersample:`, `templateFor:`, `pathReport`). Every C
entry point exists (`mkr_abi`, `mkr2_abi`, `mkr2_open`, `mkr2_frame`, `mkr2_close`, `mkr2_project`,
`mkr2_resolve`). Every scene key exists (`shading`, `roughness`, `ao`, `shadow`, `floor`, `grid`,
`gridStep`, `gridAlpha`, `path`, `strictPath`, `nativeSupersample`). The offsets the notes quote are the
ones the generated layout carries (band 272, stride 276, part AO pointer 224, frame AO flag 268, frame
280 bytes, part 232). The library answers what the notes say it answers: `mkr2_abi` gives magic
`0x4D4B5232`, version 5, `280. 232. 240. 248. 256. 56. 160. 184. 224. 268. 272. 276`, and `mkr_abi`
gives `0x4D4B5231`, version 1, `144. 56. 16. 112. 16. 32`. No shipped spec carries
`nativeSupersample`, which is what rounds 31 and 32 claim.

Four things did not hold:

1. **`MK3DScreenTemplate` does not exist.** Round 32 section 1 says the path report was read from
   `MK3DScreenTemplate>>pathReport`. The class is `MK3DSceneTemplate`, and there is no screen template
   in the tree. Fixed in the note.
2. **`round32_sidebyside.mp4` is not in the tree.** Round 32 section 3 names the clip as the evidence
   for its motion analysis. It was delivered with the round and not committed, and the note did not say
   so. Said so.
3. **Round 26's class-level test counts are wrong, though its total is right.** The changelog says
   `MK3DLookTest` (12 tests) and that `MK3DNativeTest` grows four. At `29e237e` the look class has 10
   test methods and has had 10 at every commit since it was written, and the native class grew by five
   (`testAoOffReproducesTheStudioFrameBeforeAo`, `testClassicShadingReproducesThePreRound26Frame`,
   `testRealSceneWithAoIsByteIdentical`, `testStudioShadingKeepsTheTwoPathsIdentical`,
   `testStudioWithAoKeepsTheTwoPathsIdentical`). 233 + 5 + 10 = 248 is the suite the commit actually
   runs, so the two class counts were off and the total was not. Both fixed.
4. **`CHANGELOG.md` had no round 27 section at all.** It goes 26, then 28. The note exists and is
   indexed, so the hole was in the changelog only; added from the note, with the suite counts re-run
   here (258 at `0541866`, 261 at `e5ae9de`).

## 6. What the record gets right, what it overstates, what it cannot verify

**Gets right.** The structure is real: eight notes, an index that carries them, links that resolve, and
commit hashes that all exist. Every test count in every note is the count its own round actually ran,
which is the claim most likely to rot and the one that did not. The code claims are accurate for prose:
every class, selector, scene key, file, offset and ABI number I checked is in the tree, including the
ones that are easy to get wrong. The record also records its own refusals and corrections: round 30's
150 to 900 frame correction is in both the note and the changelog, round 31 says plainly that the
supersampled frame is not claimed to be better, and round 32 says it does not re-run the 960x540 half.

**Overstates.** Two class-level test counts in round 26 (12 for 10, four for five) and one class name
that does not exist. The millisecond tables read as properties of the code when they are single
readings on a box whose measured speed varies by 1.5 times between rounds: `camera_param` s4 at 1080p is
22.9, 15.3, 17.2 and 17.8 ms in four consecutive notes with no explanation, and round 30's 14.1 came
out at 28.7 on a box calibrated at 1.5 times slower. The notes say "best of five", which is honest about
method, but none of them carries the spread, so none of them says how much of the figure is the machine.

**Cannot verify.** Three things, and they are the three the rounds lean on hardest. (1) The 900-frame,
0-differing-digest proof: reproducing it means rendering 450 frames at two canvas sizes at two commits
and comparing manifests, 8 to 10 minutes of rendering per phase on this box, and I did not do it. What I
can say is that the machinery it depends on (manifest hashing, the frame memo off, the same spec files)
is in the tree and the suite's digest tests pass at both heads. (2) Round 32's temporal analysis, the
sign-flip rate 0.000 and the lag-1 autocorrelations 0.62 and 0.89: that needs the 230 pair frame dump
and its statistics script, which are not in the repo, so those numbers exist only in the note. (3) The
stills and the clip: I did not re-render or re-encode them. And one smaller gap: no note says which
head its count or its milliseconds belong to, so the tie in section 3 is this audit's work, not the
record's.

## 7. What changed in this round

Record only, no code and no default: section 0a's heading and a row for this audit; round 26's two class
counts; the round 27 section in `CHANGELOG.md`; round 32's class name and the note that the clip is not
in the tree. The suite at the new head is the same 287 tests, 0 failures, 0 errors, because nothing
executable changed.
