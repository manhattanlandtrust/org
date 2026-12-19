# METADATA
# title: "Its headings"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#its-headings"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-licenses-headings"
#     title: "Its headings"
#     comments: "file://./comments.md#its-headings"
#     kind: "statement"
#     topic: "other"
#     bindsFollowers: true
package handbook.mlt.policies["the-licenses-headings"]

import rego.v1

# METADATA
# title: "Its headings"
# description: >-
#   Its paragraph headings are for convenience only,
#   and do not enlarge or limit what its paragraphs mean.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "the-licenses-headings"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Its paragraph headings are for convenience only,
#   and do not enlarge or limit what its paragraphs mean.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
