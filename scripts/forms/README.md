# forms

The knowledge forms: each a named, parameterised clause, `(define-form <name ?param ..> {..} ?value)`,
defined once and named everywhere else - rules, funcs, the nat-lang packs - as `<name ..>`, never
re-spelled. Forms are built on the ontology (every label, kind and flag they use is declared there)
but are no part of it. Merlin docs/plans/knowledge_forms_plan.md is the design.
