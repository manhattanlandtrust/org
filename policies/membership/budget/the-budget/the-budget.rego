# METADATA
# title: "2026/2027 MLT - Budget"
# description: >-
#   What MLT expects to take in and to spend over its fiscal year.
#   The Board of Directors drafted it, and the membership adopted it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#20262027-mlt---budget"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-budget"
#     title: "2026/2027 MLT - Budget"
#     comments: "file://./comments.md#20262027-mlt---budget"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "fiscal-year"
#         label: "The fiscal year it is for"
#         type: "fiscal-year"
#         value: "2026-05-01"
#       - id: "grants"
#         label: "Grants"
#         type: "budget-line"
#         value: 20000
#         flow: "income"
#       - id: "reimbursement-grants"
#         label: "Reimbursement Grants - Greenacres"
#         type: "budget-line"
#         value: 9000
#         flow: "income"
#       - id: "board-contribution"
#         label: "Board Contribution"
#         type: "budget-line"
#         value: 2500
#         flow: "income"
#       - id: "fundraising-events"
#         label: "Fundraising Events"
#         type: "budget-line"
#         value: 5000
#         flow: "income"
#       - id: "other-donations-contributions"
#         label: "Other Donations & Contributions"
#         type: "budget-line"
#         value: 7500
#         flow: "income"
#       - id: "water-payments-from-gardens"
#         label: "Water Payments from Gardens"
#         type: "budget-line"
#         value: 2400
#         flow: "income"
#       - id: "water"
#         label: "Water"
#         type: "budget-line"
#         value: 1800
#         flow: "expense"
#       - id: "insurance"
#         label: "Insurance"
#         type: "budget-line"
#         value: 16000
#         flow: "expense"
#       - id: "consultants"
#         label: "Consultants"
#         type: "budget-line"
#         value: 500
#         flow: "expense"
#       - id: "garden-improvements-maintenance"
#         label: "Garden Improvements & Maintenance"
#         type: "budget-line"
#         value: 6000
#         flow: "expense"
#       - id: "garden-supplies"
#         label: "Garden Supplies"
#         type: "budget-line"
#         value: 2000
#         flow: "expense"
#       - id: "grant-matching-funds"
#         label: "Grant Matching Funds"
#         type: "budget-line"
#         value: 3000
#         flow: "expense"
#       - id: "infrastructure-repairs"
#         label: "Infrastructure Repairs"
#         type: "budget-line"
#         value: 10000
#         flow: "expense"
#       - id: "office-supplies"
#         label: "Office Supplies"
#         type: "budget-line"
#         value: 400
#         flow: "expense"
#       - id: "postage"
#         label: "Postage"
#         type: "budget-line"
#         value: 200
#         flow: "expense"
#       - id: "donations"
#         label: "Donations"
#         type: "budget-line"
#         value: 300
#         flow: "expense"
#       - id: "membership-fee-lta-char-500"
#         label: "Membership fee LTA / Char 500"
#         type: "budget-line"
#         value: 800
#         flow: "expense"
#       - id: "fines-violations"
#         label: "Fines & Violations"
#         type: "budget-line"
#         value: 500
#         flow: "expense"
#       - id: "fundraising"
#         label: "Fundraising"
#         type: "budget-line"
#         value: 500
#         flow: "expense"
#       - id: "others"
#         label: "Others"
#         type: "budget-line"
#         value: 1000
#         flow: "expense"
#       - id: "rent"
#         label: "Rent"
#         type: "budget-line"
#         value: 500
#         flow: "expense"
#       - id: "verizon"
#         label: "Verizon"
#         type: "budget-line"
#         value: 850
#         flow: "expense"
package handbook.mlt.policies["the-budget"]

import rego.v1

# METADATA
# title: "2026/2027 MLT - Budget"
# description: >-
#   For the fiscal year from May 1, 2026 to April 30, 2027.
#
#
#   Revenues:
#
#   - Grants: $20,000
#
#   - Reimbursement Grants - Greenacres: $9,000
#
#   - Board Contribution: $2,500
#
#   - Fundraising Events: $5,000
#
#   - Other Donations & Contributions: $7,500
#
#   - Water Payments from Gardens: $2,400
#
#
#   Expenses:
#
#   - Water: $1,800
#
#   - Insurance: $16,000
#
#   - Consultants: $500
#
#   - Garden Improvements & Maintenance: $6,000
#
#   - Garden Supplies: $2,000
#
#   - Grant Matching Funds: $3,000
#
#   - Infrastructure Repairs: $10,000
#
#   - Office Supplies: $400
#
#   - Postage: $200
#
#   - Donations: $300
#
#   - Membership fee LTA / Char 500: $800
#
#   - Fines & Violations: $500
#
#   - Fundraising: $500
#
#   - Others: $1,000
#
#   - Rent: $500
#
#   - Verizon: $850
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "fiscal-year"
#     - "grants"
#     - "reimbursement-grants"
#     - "board-contribution"
#     - "fundraising-events"
#     - "other-donations-contributions"
#     - "water-payments-from-gardens"
#     - "water"
#     - "insurance"
#     - "consultants"
#     - "garden-improvements-maintenance"
#     - "garden-supplies"
#     - "grant-matching-funds"
#     - "infrastructure-repairs"
#     - "office-supplies"
#     - "postage"
#     - "donations"
#     - "membership-fee-lta-char-500"
#     - "fines-violations"
#     - "fundraising"
#     - "others"
#     - "rent"
#     - "verizon"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   For the fiscal year from May 1, 2026 to April 30, 2027.
#
#
#   Revenues:
#
#   - Grants: $20,000
#
#   - Reimbursement Grants - Greenacres: $9,000
#
#   - Board Contribution: $2,500
#
#   - Fundraising Events: $5,000
#
#   - Other Donations & Contributions: $7,500
#
#   - Water Payments from Gardens: $2,400
#
#
#   Expenses:
#
#   - Water: $1,800
#
#   - Insurance: $16,000
#
#   - Consultants: $500
#
#   - Garden Improvements & Maintenance: $6,000
#
#   - Garden Supplies: $2,000
#
#   - Grant Matching Funds: $3,000
#
#   - Infrastructure Repairs: $10,000
#
#   - Office Supplies: $400
#
#   - Postage: $200
#
#   - Donations: $300
#
#   - Membership fee LTA / Char 500: $800
#
#   - Fines & Violations: $500
#
#   - Fundraising: $500
#
#   - Others: $1,000
#
#   - Rent: $500
#
#   - Verizon: $850
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The fiscal year it is for
	"fiscal-year": {"starts": "2026-05-01", "ends": "2027-04-30"},
	# Grants
	"grants": {"amount": 20000, "flow": "income"},
	# Reimbursement Grants - Greenacres
	"reimbursement-grants": {"amount": 9000, "flow": "income"},
	# Board Contribution
	"board-contribution": {"amount": 2500, "flow": "income"},
	# Fundraising Events
	"fundraising-events": {"amount": 5000, "flow": "income"},
	# Other Donations & Contributions
	"other-donations-contributions": {"amount": 7500, "flow": "income"},
	# Water Payments from Gardens
	"water-payments-from-gardens": {"amount": 2400, "flow": "income"},
	# Water
	"water": {"amount": 1800, "flow": "expense"},
	# Insurance
	"insurance": {"amount": 16000, "flow": "expense"},
	# Consultants
	"consultants": {"amount": 500, "flow": "expense"},
	# Garden Improvements & Maintenance
	"garden-improvements-maintenance": {"amount": 6000, "flow": "expense"},
	# Garden Supplies
	"garden-supplies": {"amount": 2000, "flow": "expense"},
	# Grant Matching Funds
	"grant-matching-funds": {"amount": 3000, "flow": "expense"},
	# Infrastructure Repairs
	"infrastructure-repairs": {"amount": 10000, "flow": "expense"},
	# Office Supplies
	"office-supplies": {"amount": 400, "flow": "expense"},
	# Postage
	"postage": {"amount": 200, "flow": "expense"},
	# Donations
	"donations": {"amount": 300, "flow": "expense"},
	# Membership fee LTA / Char 500
	"membership-fee-lta-char-500": {"amount": 800, "flow": "expense"},
	# Fines & Violations
	"fines-violations": {"amount": 500, "flow": "expense"},
	# Fundraising
	"fundraising": {"amount": 500, "flow": "expense"},
	# Others
	"others": {"amount": 1000, "flow": "expense"},
	# Rent
	"rent": {"amount": 500, "flow": "expense"},
	# Verizon
	"verizon": {"amount": 850, "flow": "expense"},
}
