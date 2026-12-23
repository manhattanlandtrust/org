# METADATA
# title: "Recruiting a new garden group"
# description: "A garden is never left without people to look after it."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#recruiting-a-new-garden-group"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "recruiting-a-new-garden-group"
#     title: "Recruiting a new garden group"
#     comments: "file://./comments.md#recruiting-a-new-garden-group"
#     kind: "statement"
#     topic: "grievances"
#     bindsFollowers: true
package handbook.mlt.policies["recruiting-a-new-garden-group"]

import rego.v1

# METADATA
# title: "Recruiting a new garden group"
# description: >-
#   The Garden Operations and Maintenance Committee supervises the recruitment
#   of a new garden group. The agreement with the old one ends
#   when it is replaced.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "grievances"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "recruiting-a-new-garden-group"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Garden Operations and Maintenance Committee supervises the recruitment
#   of a new garden group. The agreement with the old one ends
#   when it is replaced.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
