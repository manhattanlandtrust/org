# METADATA
# title: "The law that governs it"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-law-that-governs-it"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-licenses-governing-law"
#     title: "The law that governs it"
#     comments: "file://./comments.md#the-law-that-governs-it"
#     kind: "statement"
#     topic: "other"
#     terms:
#       - id: "law"
#         label: "The law that governs it"
#         type: "text"
#         value: "the State of New York"
#       - id: "courts"
#         label: "Where claims are heard"
#         type: "text"
#         value: "the federal or State courts in New York City"
#     bindsFollowers: true
package handbook.mlt.policies["the-licenses-governing-law"]

import rego.v1

# METADATA
# title: "The law that governs it"
# description: >-
#   It is governed by the laws of the State of New York,
#   and claims are heard in the federal or State courts in New York City,
#   or settled by arbitration or mediation where all agree.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   terms:
#     - "law"
#     - "courts"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "the-licenses-governing-law"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   It is governed by the laws of the State of New York,
#   and claims are heard in the federal or State courts in New York City,
#   or settled by arbitration or mediation where all agree.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The law that governs it
	"law": "the State of New York",
	# Where claims are heard
	"courts": "the federal or State courts in New York City",
}
