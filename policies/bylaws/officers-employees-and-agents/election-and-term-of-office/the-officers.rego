# METADATA
# title: "The officers"
# description: >-
#   MLT’s officers are Directors the Board chooses, who run its meetings,
#   keep its records and keep its accounts.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-officers"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-officers"
#     title: "The officers"
#     comments: "file://./comments.md#the-officers"
#     kind: "statement"
#     topic: "officers"
#     terms:
#       - id: "offices"
#         label: "The officers"
#         type: "list"
#         value:
#           - {id: "president", label: "a President"}
#           - {id: "vice-president", label: "a Vice-President"}
#           - {id: "secretary", label: "a Secretary"}
#           - {id: "treasurer", label: "a Treasurer"}
#       - id: "term"
#         label: "How long an officer serves"
#         type: "number"
#         value: 2
#         unit: "years"
#       - id: "in-a-row"
#         label: "How many terms in a row"
#         type: "number"
#         value: 2
#         unit: "terms"
#     standard: "membership.fairgarden.org/policies/officers"
#     covers: "officers"
package handbook.mlt.policies["the-officers"]

import rego.v1

# METADATA
# title: "The officers"
# description: >-
#   MLT’s officers are a President, a Vice-President, a Secretary,
#   and a Treasurer, and any others the Membership Body appoints.
#   All are Directors, and the President is not an employee.
#   The Board elects them at its annual meeting for terms of 2 years,
#   and an officer serves no more than 2 terms in a row
#   unless two-thirds of the Board set that aside.
#   One person may hold more than one office, but not both President
#   and Secretary.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "officers"
#   terms:
#     - "offices"
#     - "term"
#     - "in-a-row"
#   standard: "membership.fairgarden.org/policies/officers"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   MLT’s officers are a President, a Vice-President, a Secretary,
#   and a Treasurer, and any others the Membership Body appoints.
#   All are Directors, and the President is not an employee.
#   The Board elects them at its annual meeting for terms of 2 years,
#   and an officer serves no more than 2 terms in a row
#   unless two-thirds of the Board set that aside.
#   One person may hold more than one office, but not both President
#   and Secretary.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The officers
	"offices": ["president", "vice-president", "secretary", "treasurer"],
	# How long an officer serves
	"term": 2,
	# How many terms in a row
	"in-a-row": 2,
}
