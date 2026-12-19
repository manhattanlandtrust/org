# METADATA
# title: "Severability"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#severability"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-licenses-severability"
#     title: "Severability"
#     comments: "file://./comments.md#severability"
#     kind: "statement"
#     topic: "other"
#     bindsFollowers: true
package handbook.mlt.policies["the-licenses-severability"]

import rego.v1

# METADATA
# title: "Severability"
# description: >-
#   If any of its provisions is unenforceable, every other stays in full force
#   and effect.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "the-licenses-severability"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   If any of its provisions is unenforceable, every other stays in full force
#   and effect.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
