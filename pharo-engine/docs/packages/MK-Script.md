# MK-Script

Script, builder, text, scene classes and the Arabic video scene collection.

| Class | Superclass | Purpose |
|---|---|---|
| `MKAM` | `Object` | Scene collection for an Arabic video: registers text specs, addScene:draw:, title:sub:secs:, theme colours. |
| `MKAlign` | `Object` | Aligns script words to recognised words and spreads times over scenes. |
| `MKBackdrop` | `Object` | Paints the background and the caption pill for narrated scenes. |
| `MKBuilder` | `Object` | Builds MKScene objects from script text and word timings. |
| `MKClaimScene` | `MKNarratedVideo` | `Object` | Scene DSL over MKScript/MKBuilder for narrated decks (title, claim, list, numberedList, quote). Tested with Arabic narration. |
| `MKScene` | Narrated claim scene. |
| `MKListScene` | `MKScene` | Narrated list scene. |
| `MKQuoteScene` | `MKScene` | Narrated quote scene. |
| `MKScene` | `Object` | Abstract narrated scene. Subclasses paint their body in paintBody:nc:t:. |
| `MKScript` | `Object` | Parses the script text into scenes. |
| `MKText` | `Object` | Text clean-up and normalisation helpers for narration alignment. |
| `MKTitleScene` | `MKScene` | Narrated title scene. |
| `MKWords` | `Object` | Narration word list with start times (from whisper output). |
