# METADATA
# title: "MLT’s address for notices"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#mlts-address-for-notices"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "mlts-address-for-notices"
#     title: "MLT’s address for notices"
#     comments: "file://./comments.md#mlts-address-for-notices"
#     kind: "statement"
#     topic: "communications"
#     terms:
#       - id: "address"
#         label: "Its address"
#         type: "text"
#         value: "The Manhattan Land Trust, 148 West 37th Street, 13th Floor,
#           New York, NY 10018"
#       - id: "to"
#         label: "Who they are for"
#         type: "text"
#         value: "the President of the Board of Directors"
#     bindsFollowers: true
package handbook.mlt.policies["mlts-address-for-notices"]

import rego.v1

# METADATA
# title: "MLT’s address for notices"
# description: >-
#   Notices to MLT go to The Manhattan Land Trust, 148 West 37th Street,
#   13th Floor, New York, NY 10018, for the President of the Board of Directors.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "communications"
#   terms:
#     - "address"
#     - "to"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "mlts-address-for-notices"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Notices to MLT go to The Manhattan Land Trust, 148 West 37th Street,
#   13th Floor, New York, NY 10018, for the President of the Board of Directors.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# Its address
	"address": "The Manhattan Land Trust, 148 West 37th Street, 13th Floor, New York, NY 10018",
	# Who they are for
	"to": "the President of the Board of Directors",
}
