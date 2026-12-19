# METADATA
# title: "MLT’s fiscal year"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#mlts-fiscal-year"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "mlts-fiscal-year"
#     title: "MLT’s fiscal year"
#     comments: "file://./comments.md#mlts-fiscal-year"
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
#     setBy: ["the-sponsorships-fiscal-year"]
package handbook.mlt.policies["mlts-fiscal-year"]

import rego.v1

# METADATA
# title: "MLT’s fiscal year"
# description: >-
#   MLT’s fiscal year starts on May 1 each year, as the Board sets it.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "starts-in"
#     - "starts-on"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   MLT’s fiscal year starts on May 1 each year, as the Board sets it.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The month it starts in
	"starts-in": "may",
	# The day of the month it starts on
	"starts-on": 1,
}
