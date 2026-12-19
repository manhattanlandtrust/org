# METADATA
# title: "Refilling the petty cash"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "refilling-the-petty-cash"
#     title: "Refilling the petty cash"
#     trigger: "Petty cash falls below the least the garden keeps on hand"
#     outcome: "The fund is back to its set amount,
#       and every dollar is accounted for"
#     steps:
#       - id: "compile"
#         actor: "The custodian"
#         action: "puts together the ledger and every receipt since the
#           last refill"
#         policies: []
#       - id: "check"
#         actor: "The Treasurer or finance committee"
#         action: "checks the ledger against the receipts and the cash on hand"
#         policies: []
#       - id: "refill"
#         actor: "The account’s co-signers"
#         action: "write a check to refill the fund, or ask MLT for one"
#         policies:
#           - policy: "garden-refilling-petty-cash"
#             otherwise: "Refill it by check only, once the ledger is checked."
#             goTo: "end"
#     setIn: "pnp/garden-petty-cash/funding-and-replenishment"
package handbook.mlt.procedures["refilling-the-petty-cash"]

import rego.v1

# The procedure, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.procedure
}

id := record.id
title := record.title
trigger := record.trigger
outcome := record.outcome
steps := record.steps
set_in := record.setIn

# Worked out from it: never read back.

step_responsibilities := {
	"refilling-the-petty-cash-compile": {
		"says": "Refilling the petty cash: puts together the ledger and every receipt since the last refill",
		"outcome": "the-custodian",
		"label": "the custodian",
	},
	"refilling-the-petty-cash-check": {
		"says": "Refilling the petty cash: checks the ledger against the receipts and the cash on hand",
		"outcome": "the-treasurer-or-finance-committee",
		"label": "the Treasurer or finance committee",
	},
	"refilling-the-petty-cash-refill": {
		"says": "Refilling the petty cash: write a check to refill the fund, or ask MLT for one",
		"outcome": "the-accounts-co-signers",
		"label": "the account’s co-signers",
	},
}
