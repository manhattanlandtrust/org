# METADATA
# title: "The Manhattan Land Trust"
# custom:
#   organization:
#     name: "The Manhattan Land Trust"
#     namespace: "mlt"
#     currency: "USD"
#     leads: "both"
#     board: "Board of Directors"
#     timeZone: "America/New_York"
#     policyChanges: {approvals: 1}
package handbook.mlt.organization

import rego.v1

# The organization, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.organization
}

name := record.name
namespace := record.namespace
currency := record.currency
leads := record.leads
board := record.board
time_zone := record.timeZone
policy_changes := record.policyChanges

# Worked out from it: never read back.

responsible_otherwise := {"outcome": "board", "label": "the Board of Directors", "authority": "board"}

step_otherwise := {"outcome": "nobody-in-particular", "label": "nobody in particular"}
