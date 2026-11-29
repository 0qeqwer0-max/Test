| texts durs chunks totalS ws data hdr put16 put32 |
Smalltalk compiler evaluate: ('mk_silence_defs.st' asFileReference contents).
Smalltalk compiler evaluate: ('mk_tts_defs.st' asFileReference contents).
texts := { 'The processor. This is how your computer actually thinks.'.
  'Every second, your CPU runs billions of tiny steps.'.
  'And every one of those steps comes down to just three moves: fetch, decode, execute.'.
  'The cycle never stops. Fetch, decode, execute, over and over, billions of times a second.'.
  'That rhythm is the clock speed, measured in gigahertz: billions of cycles every second.'.
  'The fastest memory in your computer lives inside the CPU itself: the registers.'.
  'A register answers in about one cycle. RAM takes around two hundred.'.
  'RAM is a city of cells, each one holding a single piece of data.'.
  'Between them sits the cache hierarchy: small, fast, and close to the core.'.
  'A cache hit is instant. A miss costs a hundred times more.'.
  'Inside the chip, the ALU is the calculator that does the actual math.'.
  'Everything it can do comes from a small vocabulary of instructions.'.
  'The program counter keeps its place: the address of the next instruction.'.
  'Pipelining turns the whole thing into an assembly line.'.
  'But branches break the flow. If this, then that, or else something else entirely.'.
  'So the CPU guesses the future, and it''s right more than ninety percent of the time.'.
  'Then one brain became many.'.
  'Eight cores means eight things happening at the exact same time.'.
  'But speed is not free. It costs power.'.
  'And power becomes heat, and heat is the enemy.'.
  'For fifty years, Moore''s law doubled the transistor count every two years.'.
  'So: fetch, decode, execute, billions of times a second. That is the whole trick.'.
  'And this video was rendered entirely inside Pharo. No browser, no Chrome, no JavaScript.' }.
