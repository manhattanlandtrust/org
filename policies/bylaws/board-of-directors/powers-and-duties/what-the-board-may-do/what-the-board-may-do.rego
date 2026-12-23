# METADATA
# title: "What the Board may do"
# description: "Everyone knows what is the Board’s to do."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-the-board-may-do"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-the-board-may-do"
#     title: "What the Board may do"
#     comments: "file://./comments.md#what-the-board-may-do"
#     kind: "statement"
#     topic: "officers"
package handbook.mlt.policies["what-the-board-may-do"]

import rego.v1

# METADATA
# title: "What the Board may do"
# description: >-
#   The Board may appoint and discharge advisors and consultants,
#   employ and discharge people, and use every other power needed to manage
#   MLT’s affairs and further its purposes, within the Certificate of
#   Incorporation and these Bylaws.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "officers"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Board may appoint and discharge advisors and consultants,
#   employ and discharge people, and use every other power needed to manage
#   MLT’s affairs and further its purposes, within the Certificate of
#   Incorporation and these Bylaws.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
