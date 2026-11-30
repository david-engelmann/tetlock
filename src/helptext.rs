//! Help and usage texts captured from the
//! Python at COLUMNS=80, byte for byte (the
//! family's 80-column pin).

/// The top-level usage line, printed before a
/// top-level parse error.
pub const TOP_USAGE: &str = r####"usage: tetlock [-h] {confess,grade,ledger,wall,tally} ...
"####;

/// The top-level help, printed by tetlock -h.
pub const TOP_HELP: &str = r####"usage: tetlock [-h] {confess,grade,ledger,wall,tally} ...

positional arguments:
  {confess,grade,ledger,wall,tally}
    confess             append a confession
    grade               append an outcome
    ledger              the ledger view
    wall                the wall view
    tally               the tally view

options:
  -h, --help            show this help message and exit
"####;

/// The confess usage, printed before a confess
/// parse error.
pub const CONFESS_USAGE: &str = r####"usage: tetlock confess [-h] --action ACTION --sentence SENTENCE --due DUE --at
                       AT --asserter ASSERTER --approval APPROVAL
                       record
"####;

/// The confess help, printed by tetlock confess -h.
pub const CONFESS_HELP: &str = r####"usage: tetlock confess [-h] --action ACTION --sentence SENTENCE --due DUE --at
                       AT --asserter ASSERTER --approval APPROVAL
                       record

positional arguments:
  record

options:
  -h, --help           show this help message and exit
  --action ACTION
  --sentence SENTENCE
  --due DUE
  --at AT
  --asserter ASSERTER
  --approval APPROVAL
"####;

/// The grade usage, printed before a grade parse
/// error.
pub const GRADE_USAGE: &str = r####"usage: tetlock grade [-h] --confession CONFESSION --grade GRADE --happened
                     HAPPENED --at AT --asserter ASSERTER
                     [--evidence EVIDENCE] [--supersedes SUPERSEDES]
                     record
"####;

/// The grade help, printed by tetlock grade -h.
pub const GRADE_HELP: &str = r####"usage: tetlock grade [-h] --confession CONFESSION --grade GRADE --happened
                     HAPPENED --at AT --asserter ASSERTER
                     [--evidence EVIDENCE] [--supersedes SUPERSEDES]
                     record

positional arguments:
  record

options:
  -h, --help            show this help message and exit
  --confession CONFESSION
  --grade GRADE
  --happened HAPPENED
  --at AT
  --asserter ASSERTER
  --evidence EVIDENCE
  --supersedes SUPERSEDES
"####;

/// The ledger usage, printed before a ledger parse
/// error.
pub const LEDGER_USAGE: &str = r####"usage: tetlock ledger [-h] --now NOW [-o OUTPUT] record
"####;

/// The ledger help, printed by tetlock ledger -h.
pub const LEDGER_HELP: &str = r####"usage: tetlock ledger [-h] --now NOW [-o OUTPUT] record

positional arguments:
  record

options:
  -h, --help            show this help message and exit
  --now NOW
  -o OUTPUT, --output OUTPUT
"####;

/// The wall usage, printed before a wall parse error.
pub const WALL_USAGE: &str = r####"usage: tetlock wall [-h] --date DATE [-o OUTPUT] record
"####;

/// The wall help, printed by tetlock wall -h.
pub const WALL_HELP: &str = r####"usage: tetlock wall [-h] --date DATE [-o OUTPUT] record

positional arguments:
  record

options:
  -h, --help            show this help message and exit
  --date DATE
  -o OUTPUT, --output OUTPUT
"####;

/// The tally usage, printed before a tally parse
/// error.
pub const TALLY_USAGE: &str = r####"usage: tetlock tally [-h] --now NOW [-o OUTPUT] record
"####;

/// The tally help, printed by tetlock tally -h.
pub const TALLY_HELP: &str = r####"usage: tetlock tally [-h] --now NOW [-o OUTPUT] record

positional arguments:
  record

options:
  -h, --help            show this help message and exit
  --now NOW
  -o OUTPUT, --output OUTPUT
"####;
