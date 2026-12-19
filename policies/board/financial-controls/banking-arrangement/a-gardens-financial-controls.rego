# METADATA
# title: "A garden’s financial controls"
# description: >-
#   The Fiscal Sponsorship Agreement is the same for every garden.
#   What MLT allows each one is kept in one place, by MLT,
#   and changed in the open.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-gardens-financial-controls"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-gardens-financial-controls"
#     title: "A garden’s financial controls"
#     comments: "file://./comments.md#a-gardens-financial-controls"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "petty-cash"
#         label: "The usual largest petty cash fund"
#         type: "money"
#         value: 100
#     standard: "finances.fairgarden.org/policies/controls"
#     bindsFollowers: true
package handbook.mlt.policies["a-gardens-financial-controls"]

import rego.v1

# METADATA
# title: "A garden’s financial controls"
# description: >-
#   MLT keeps a financial controls form for each garden it sponsors,
#   which supersedes the one before it. It says how the garden’s money is held:
#   in its own sub-account, with its four authorized signers,
#   any restriction on signing checks, its debit cards and cardholders,
#   and its minimum balance and whether MLT provides it;
#   or in MLT’s main account. It says the most the garden may spend without
#   MLT’s written approval, if anything; whether the garden may keep petty cash,
#   how much (up to $100, or what MLT approves) and who its custodian is;
#   what it reports, and when its budget is due;
#   which online donation platforms MLT has approved;
#   and any further controls, such as extra reports
#   or approval of every expense. The garden does not sign it.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "petty-cash"
#   standard: "finances.fairgarden.org/policies/controls"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   MLT keeps a financial controls form for each garden it sponsors,
#   which supersedes the one before it. It says how the garden’s money is held:
#   in its own sub-account, with its four authorized signers,
#   any restriction on signing checks, its debit cards and cardholders,
#   and its minimum balance and whether MLT provides it;
#   or in MLT’s main account. It says the most the garden may spend without
#   MLT’s written approval, if anything; whether the garden may keep petty cash,
#   how much (up to $100, or what MLT approves) and who its custodian is;
#   what it reports, and when its budget is due;
#   which online donation platforms MLT has approved;
#   and any further controls, such as extra reports
#   or approval of every expense. The garden does not sign it.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The usual largest petty cash fund
	"petty-cash": 100,
}
