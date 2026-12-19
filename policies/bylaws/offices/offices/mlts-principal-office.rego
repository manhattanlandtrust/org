# METADATA
# title: "MLT’s principal office"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#mlts-principal-office"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "mlts-principal-office"
#     title: "MLT’s principal office"
#     comments: "file://./comments.md#mlts-principal-office"
#     kind: "statement"
#     topic: "other"
#     terms:
#       - id: "county"
#         label: "The county of its principal office"
#         type: "text"
#         value: "County of New York"
#       - id: "state"
#         label: "Its state"
#         type: "text"
#         value: "State of New York"
#     standard: "procedure.fairgarden.org/policies/principal-office"
package handbook.mlt.policies["mlts-principal-office"]

import rego.v1

# METADATA
# title: "MLT’s principal office"
# description: >-
#   MLT’s principal office is in County of New York, State of New York.
#   It may have offices elsewhere, as the Board decides or its business needs.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   terms:
#     - "county"
#     - "state"
#   standard: "procedure.fairgarden.org/policies/principal-office"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   MLT’s principal office is in County of New York, State of New York.
#   It may have offices elsewhere, as the Board decides or its business needs.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The county of its principal office
	"county": "County of New York",
	# Its state
	"state": "State of New York",
}
