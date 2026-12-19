# METADATA
# title: "The Board of Directors"
# description: >-
#   MLT is led by its gardens: most of its Directors are gardeners,
#   and the rest bring what the gardens need from outside.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-board-of-directors"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-board"
#     title: "The Board of Directors"
#     comments: "file://./comments.md#the-board-of-directors"
#     kind: "statement"
#     topic: "officers"
#     terms:
#       - id: "directors"
#         label: "How many Directors there are at most"
#         type: "number"
#         value: 15
#         unit: "Directors"
#       - id: "term"
#         label: "How long a Director serves"
#         type: "number"
#         value: 3
#         unit: "years"
#       - id: "in-a-row"
#         label: "How many terms in a row"
#         type: "number"
#         value: 2
#         unit: "terms"
#       - id: "meets"
#         label: "How often the Board meets at least"
#         type: "number"
#         value: 6
#         unit: "times"
#     standard: "membership.fairgarden.org/policies/board"
#     covers: "leading"
package handbook.mlt.policies["the-board"]

import rego.v1

# METADATA
# title: "The Board of Directors"
# description: >-
#   The Board of Directors controls and manages MLT’s affairs and property.
#   It has no more than 15 Directors, most of them Gardeners from the Member
#   Gardens; the others, Resource People, bring greening, business,
#   social service, law, nonprofit management or other skills.
#   Directors serve terms of 3 years, and no more than 2 terms in a row
#   unless two-thirds of the whole Membership Body set that aside;
#   one may return after a year away. The Board meets at least 6 times a year
#   besides its annual meeting, which falls 30 to 60 days before the end of the
#   fiscal year.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "officers"
#   terms:
#     - "directors"
#     - "term"
#     - "in-a-row"
#     - "meets"
#   standard: "membership.fairgarden.org/policies/board"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Board of Directors controls and manages MLT’s affairs and property.
#   It has no more than 15 Directors, most of them Gardeners from the Member
#   Gardens; the others, Resource People, bring greening, business,
#   social service, law, nonprofit management or other skills.
#   Directors serve terms of 3 years, and no more than 2 terms in a row
#   unless two-thirds of the whole Membership Body set that aside;
#   one may return after a year away. The Board meets at least 6 times a year
#   besides its annual meeting, which falls 30 to 60 days before the end of the
#   fiscal year.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# How many Directors there are at most
	"directors": 15,
	# How long a Director serves
	"term": 3,
	# How many terms in a row
	"in-a-row": 2,
	# How often the Board meets at least
	"meets": 6,
}
