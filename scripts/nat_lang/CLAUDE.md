# CLAUDE.md - nat_lang (every language pack)

## Policy: write grammar, not hand lines (Marcus 2026-12-25)

A **hand line** is an ordinary sentence, question or noun phrase written out whole in a `.mgr` file
because no rule says it yet. **Do not add one.** When a line is not read or not said, extend the
grammar: a lexicon entry first, a clause rule when no rule has the shape, an engine feature when no
rule can be written. One entry is told, asked, denied and embedded by every rule it fits; one hand
line covers one sentence in one tense.

### Does it belong in the grammar proper?

1. **Productivity**: can speakers create new instances by substituting or combining elements?
2. **Compositionality**: can the meaning be computed from the meanings of its parts and their
   grammatical relationships?
3. **Structural variability**: can constituents be modified, reordered, coordinated or embedded?
4. **Inflectional behaviour**: does the expression take part in ordinary inflection and agreement?
5. **Syntactic integration**: can it function as a constituent in larger constructions?
6. **Predictability**: can its form be generated from general grammatical rules rather than
   requiring memorization?

The more of these are absent, the stronger the case for a lexicalized unit, a template or an opaque
string.

A grammar does not exclude such expressions from its coverage; it excludes them from ordinary
productive derivation. They are still recognized, classified and generated, by separate mechanisms.
The ideal is not a grammar that tries to explain every possible string, but a grammar inside a
broader language system that knows when to stop doing grammar.

### Where a line goes

| It is | It goes in | Examples |
|---|---|---|
| Ordinary grammar: its meaning comes from its parts and general rules give its wording | `lexicon.mlex` (the words), `syntax.mrule` (the shape) | "did Tom kill anybody", "are you grieving", "my name is X" |
| An idiom whose verb inflects | `lexicon.mlex`, an entry with its inner words | "toils away as a", "has it in for" |
| Formulaic: the whole line is one act, its words fixed | the pack's `.mgr`, usually `(formulaic <phrase> ..)` in `Formulaics.mgr`; a hole in it takes the whole grammar | "How do you do", "that is none of your business", "I must go now because $st(ST)" |
| A vocative, a politeness, a discourse word at a sentence's edge | `adjuncts.madj` | "sir", "if you please" |
| Vocabulary: single words and names of kinds | the pack's word lists | pronouns, weekdays, "brother" / "brothers" |
| Clock times, dates and addresses: they take new values, yet no general rule gives their wording | written by hand in `Times.mgr` and `NounPhrases.mgr` | "half past $hour(NUM)", "$number(NUM) $street(PNAME)" |

### These are not reasons to write a hand line

- "It calls a func." That says who works out the answer, not how the sentence is built.
- "It is only ever said one way." Often only one way was ever written: "are you grieving".
- "No rule covers it." That is the reason to write the rule.
- "There are hand lines like it beside it." The grammar lines still in the `.mgr` files are waiting to
  be moved, not examples to copy.

If a line seems to need a hand line and is in none of the kept rows above, ask Marcus first.

A pack without its own `syntax.mrule` and `lexicon.mlex` has no clause rules yet and still says its
clauses by `.mgr` lines. The order in which every pack moves, and what is left, is in Merlin's
`docs/plans/natlang_chart_grammar_plan.md` (WHAT IS NEXT, WHAT STAYS WRITTEN).
