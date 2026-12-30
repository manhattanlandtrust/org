# METADATA
# title: "The reporting quarters"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-reporting-quarters"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-reporting-quarters"
#     title: "The reporting quarters"
#     comments: "file://./comments.md#the-reporting-quarters"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "starts"
#         label: "When the fiscal year begins"
#         type: "text"
#         value: "May 1"
#       - id: "due"
#         label: "When each quarter’s report is due"
#         type: "text"
#         value: "August 30, November 30, February 28 and May 30"
#       - id: "months"
#         label: "The months in which a report is due"
#         type: "months"
#         value: ["february", "may", "august", "november"]
#     standard: "finances.fairgarden.org/policies/report-dates"
#     bindsFollowers: true
package handbook.mlt.policies["garden-reporting-quarters"]

import rego.v1

# METADATA
# title: "The reporting quarters"
# description: >-
#   Quarters follow MLT’s fiscal year, which begins May 1:
#   May to July, August to October, November to January, and February to April,
#   their reports due August 30, November 30, February 28 and May 30 in turn.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "starts"
#     - "due"
#     - "months"
#   standard: "finances.fairgarden.org/policies/report-dates"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Quarters follow MLT’s fiscal year, which begins May 1:
#   May to July, August to October, November to January, and February to April,
#   their reports due August 30, November 30, February 28 and May 30 in turn.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# When the fiscal year begins
	"starts": "May 1",
	# When each quarter’s report is due
	"due": "August 30, November 30, February 28 and May 30",
	# The months in which a report is due
	"months": ["february", "may", "august", "november"],
}
