# METADATA
# title: "Fiscal sponsorship"
# description: >-
#   Fiscal sponsorship is optional. A garden that wants tax-deductible donations
#   can have them through MLT, which is a 501(c)(3) charity;
#   the fee pays for processing them, the accounts,
#   accountants and legal filings, insurance and oversight that keep
#   that status. Many fiscal sponsors charge between 5% and 15%.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#fiscal-sponsorship"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "fiscal-sponsorship"
#     title: "Fiscal sponsorship"
#     comments: "file://./comments.md#fiscal-sponsorship"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "fee"
#         label: "MLT’s administrative fee"
#         type: "number"
#         value: 10
#         unit: "percent"
#       - id: "fiscal-year"
#         label: "MLT’s fiscal year"
#         type: "text"
#         value: "May 1 to April 30"
#     standard: "finances.fairgarden.org/policies/sponsorship"
#     bindsFollowers: true
package handbook.mlt.policies["fiscal-sponsorship"]

import rego.v1

# METADATA
# title: "Fiscal sponsorship"
# description: >-
#   MLT receives and manages donations for a garden it sponsors,
#   and makes sure they are used for charitable purposes in line with its
#   mission: preserving, developing and improving community gardens
#   and open spaces in New York City for the people who live near them.
#   MLT keeps 10 percent of every donation as an administrative fee.
#   MLT’s fiscal year runs from May 1 to April 30.
#   Where this agreement and the License Agreement differ on land use
#   or membership, the License Agreement controls.
#   Every activity of a sponsored garden furthers MLT’s charitable mission of
#   supporting community gardening and environmental stewardship.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "fee"
#     - "fiscal-year"
#   standard: "finances.fairgarden.org/policies/sponsorship"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/sponsorship"
#       - "fiscal-sponsorship"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   MLT receives and manages donations for a garden it sponsors,
#   and makes sure they are used for charitable purposes in line with its
#   mission: preserving, developing and improving community gardens
#   and open spaces in New York City for the people who live near them.
#   MLT keeps 10 percent of every donation as an administrative fee.
#   MLT’s fiscal year runs from May 1 to April 30.
#   Where this agreement and the License Agreement differ on land use
#   or membership, the License Agreement controls.
#   Every activity of a sponsored garden furthers MLT’s charitable mission of
#   supporting community gardening and environmental stewardship.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# MLT’s administrative fee
	"fee": 10,
	# MLT’s fiscal year
	"fiscal-year": "May 1 to April 30",
}
