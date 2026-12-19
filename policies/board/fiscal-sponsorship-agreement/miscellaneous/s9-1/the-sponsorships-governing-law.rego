# METADATA
# title: "The law that governs it"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-law-that-governs-it"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-sponsorships-governing-law"
#     title: "The law that governs it"
#     comments: "file://./comments.md#the-law-that-governs-it"
#     kind: "statement"
#     topic: "other"
#     terms:
#       - id: "law"
#         label: "The law that governs it"
#         type: "text"
#         value: "the State of New York"
#     bindsFollowers: true
package handbook.mlt.policies["the-sponsorships-governing-law"]

import rego.v1

# METADATA
# title: "The law that governs it"
# description: >-
#   This Agreement is governed by the laws of the State of New York.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   terms:
#     - "law"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "the-sponsorships-governing-law"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   This Agreement is governed by the laws of the State of New York.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The law that governs it
	"law": "the State of New York",
}
