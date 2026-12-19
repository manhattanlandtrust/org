# METADATA
# title: "Where requests go"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#where-requests-go"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-where-requests-go"
#     title: "Where requests go"
#     comments: "file://./comments.md#where-requests-go"
#     kind: "statement"
#     topic: "communications"
#     terms:
#       - id: "email"
#         label: "Where to email them"
#         type: "text"
#         value: "financial@manhattanlandtrust.org"
#     bindsFollowers: true
package handbook.mlt.policies["garden-where-requests-go"]

import rego.v1

# METADATA
# title: "Where requests go"
# description: >-
#   Requests go by email to financial@manhattanlandtrust.org,
#   or through MLT’s online submission process where it has one.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "communications"
#   terms:
#     - "email"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Requests go by email to financial@manhattanlandtrust.org,
#   or through MLT’s online submission process where it has one.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# Where to email them
	"email": "financial@manhattanlandtrust.org",
}
