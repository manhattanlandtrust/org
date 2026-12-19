# METADATA
# title: "Who it binds"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-it-binds"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-the-sponsorship-binds"
#     title: "Who it binds"
#     comments: "file://./comments.md#who-it-binds"
#     kind: "statement"
#     topic: "other"
#     terms:
#       - id: "parties"
#         label: "Who it binds"
#         type: "text"
#         value: "MLT, the garden, and their successors or permitted assigns"
#     bindsFollowers: true
package handbook.mlt.policies["who-the-sponsorship-binds"]

import rego.v1

# METADATA
# title: "Who it binds"
# description: >-
#   This Agreement binds MLT, the garden, and their successors
#   or permitted assigns.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   terms:
#     - "parties"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "who-the-sponsorship-binds"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   This Agreement binds MLT, the garden, and their successors
#   or permitted assigns.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# Who it binds
	"parties": "MLT, the garden, and their successors or permitted assigns",
}
