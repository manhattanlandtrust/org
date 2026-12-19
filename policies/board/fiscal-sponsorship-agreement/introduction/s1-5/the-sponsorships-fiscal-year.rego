# METADATA
# title: "The fiscal year"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-fiscal-year"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-sponsorships-fiscal-year"
#     title: "The fiscal year"
#     comments: "file://./comments.md#the-fiscal-year"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "starts-in"
#         label: "The month it starts in"
#         type: "choice"
#         value: "may"
#         choices:
#           - {id: "january", label: "January"}
#           - {id: "february", label: "February"}
#           - {id: "march", label: "March"}
#           - {id: "april", label: "April"}
#           - {id: "may", label: "May"}
#           - {id: "june", label: "June"}
#           - {id: "july", label: "July"}
#           - {id: "august", label: "August"}
#           - {id: "september", label: "September"}
#           - {id: "october", label: "October"}
#           - {id: "november", label: "November"}
#           - {id: "december", label: "December"}
#       - id: "starts-on"
#         label: "The day of the month it starts on"
#         type: "number"
#         value: 1
#     standard: "finances.fairgarden.org/policies/fiscal-year"
#     bindsFollowers: true
package handbook.mlt.policies["the-sponsorships-fiscal-year"]

import rego.v1

# METADATA
# title: "The fiscal year"
# description: "MLT’s fiscal year begins on May 1."
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "starts-in"
#     - "starts-on"
#   standard: "finances.fairgarden.org/policies/fiscal-year"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/fiscal-year"
#       - "the-sponsorships-fiscal-year"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: "MLT’s fiscal year begins on May 1."
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The month it starts in
	"starts-in": "may",
	# The day of the month it starts on
	"starts-on": 1,
}
