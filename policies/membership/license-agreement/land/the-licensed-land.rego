# METADATA
# title: "The land"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-land"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-licensed-land"
#     title: "The land"
#     comments: "file://./comments.md#the-land"
#     kind: "statement"
#     topic: "spaces"
#     terms:
#       - id: "address"
#         label: "Where it is"
#         type: "text"
#         value: "[Garden Address]"
#       - id: "block"
#         label: "Its block on the tax map"
#         type: "text"
#         value: "[Block]"
#       - id: "lot"
#         label: "Its lot on the tax map"
#         type: "text"
#         value: "[Lot]"
#     bindsFollowers: true
package handbook.mlt.policies["the-licensed-land"]

import rego.v1

# METADATA
# title: "The land"
# description: >-
#   The Garden is the land MLT owns at [Garden Address], Block [Block],
#   Lot [Lot].
# entrypoint: true
# custom:
#   kind: statement
#   topic: "spaces"
#   terms:
#     - "address"
#     - "block"
#     - "lot"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "the-licensed-land"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Garden is the land MLT owns at [Garden Address], Block [Block],
#   Lot [Lot].
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# Where it is
	"address": "[Garden Address]",
	# Its block on the tax map
	"block": "[Block]",
	# Its lot on the tax map
	"lot": "[Lot]",
}
