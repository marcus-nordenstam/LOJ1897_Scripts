# forms

The knowledge forms: each a named, parameterised description, `(define-form <name ?param ..> <body>)`,
defined once and named everywhere else - rules, funcs, the nat-lang packs - as `<name ..>`, never
re-spelled. A body is one content relation, a `(join ..)` of content relations, or one instance of another form; its thing
is its subject unless `@o` marks it (`{?who home @o}`, `<at ?who @o ?when>`), or the episode itself when
the body is captured whole (`{..}:@o`). A content relation that leaves its subject out is about the thing:
`{org ?org}` is `{@o org ?org}`. An instance's value is the description its body expands to and
nothing beside it, so every param is named in the body. A question is a `(define-func ..)` that composes
forms (funcs/witness.mc), and a pack line names it. Forms are built on the ontology (every label, kind and flag they
use is declared there) but are no part of it. Merlin docs/plans/knowledge_forms_plan.md and
description_plan.md are the design.
