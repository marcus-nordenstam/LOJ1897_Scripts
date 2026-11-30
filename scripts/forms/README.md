# forms

The knowledge forms: each a named, parameterised description, `(define-form <name ?param ..> <body>)`,
defined once and named everywhere else - rules, funcs, the nat-lang packs - as `<name ..>`, never
re-spelled. A body is one clause, a `(join ..)` of clauses, or one instance of another form; its thing
is its subject unless `@o` marks it (`{?who home @o}`, `<at ?who @o ?when>`), or the episode itself when
the body is captured whole (`{..}:@o`). An instance's value holds the form's name, the count of its args
and the args as given, then the description its body expands to, so a param the body never names rides
in the args for whoever reads them, `(form-arg <description> <param>)`. Forms are built on the ontology (every label, kind and flag they
use is declared there) but are no part of it. Merlin docs/plans/knowledge_forms_plan.md and
description_plan.md are the design.
