# descriptions

The named descriptions: each a description with a name and params, `(define-description <name ?param ..>
<body>)`, defined once and named everywhere else - rules, funcs, the nat-lang packs - as `<name ..>`,
never spelled out again. A body is one content relation, a description of several `<{..} {..}>`, or one
instance of another named description; its thing is its subject unless `@o` marks it (`{?who home @o}`,
`<at ?who @o ?when>`), or the episode itself when the body is captured whole (`{..}:@o`). A content
relation that leaves its subject out is about the thing: `{org ?org}` is `{@o org ?org}`. An instance IS
the description its body expands to and nothing beside it, so every param is named in the body. A
question is a `(define-func ..)` that composes named descriptions (funcs/witness.mc), and a pack line
names it. They are built on the ontology (every label, kind and flag they use is declared there) but are
no part of it. Merlin docs/plans/knowledge_forms_plan.md and description_plan.md are the design.
