# The examples of Which document governs, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["which-document-governs_test"]

import data.handbook.mlt.policies["which-document-governs"] as policy
import rego.v1

# Example: The certificate and the bylaws
# The pair of documents that differ is the Certificate of Incorporation
# and the bylaws.
# The answer should be the Certificate of Incorporation.

# METADATA
# title: "The certificate and the bylaws"
# custom:
#   example:
#     id: "certificate"
#     title: "The certificate and the bylaws"
#     facts: {conflict: "certificate-and-bylaws"}
#     expect: {outcome: "certificate"}
test_certificate if {
	answer := policy.decision with input as {"facts": {"conflict": "certificate-and-bylaws"}}
	answer.outcome == "certificate"
}

# Example: The two agreements, on who may join a garden
# The pair of documents that differ is the License Agreement
# and the Fiscal Sponsorship Agreement, on land use or membership.
# The answer should be the License Agreement.

# METADATA
# title: "The two agreements, on who may join a garden"
# custom:
#   example:
#     id: "land"
#     title: "The two agreements, on who may join a garden"
#     facts: {conflict: "license-and-fsa-on-land"}
#     expect: {outcome: "license"}
test_land if {
	answer := policy.decision with input as {"facts": {"conflict": "license-and-fsa-on-land"}}
	answer.outcome == "license"
}

# Example: The agreement and the quarterly reporting policy
# The pair of documents that differ is the Fiscal Sponsorship Agreement
# and a financial policy.
# The answer should be the Fiscal Sponsorship Agreement.

# METADATA
# title: "The agreement and the quarterly reporting policy"
# custom:
#   example:
#     id: "fsa"
#     title: "The agreement and the quarterly reporting policy"
#     facts: {conflict: "fsa-and-a-policy"}
#     expect: {outcome: "fsa"}
test_fsa if {
	answer := policy.decision with input as {"facts": {"conflict": "fsa-and-a-policy"}}
	answer.outcome == "fsa"
}

# Example: MLT’s petty cash procedures and a garden’s
# The pair of documents that differ is MLT’s petty cash procedures
# and a garden’s own.
# The answer should be MLT’s own procedures document.

# METADATA
# title: "MLT’s petty cash procedures and a garden’s"
# custom:
#   example:
#     id: "petty"
#     title: "MLT’s petty cash procedures and a garden’s"
#     facts: {conflict: "petty-cash-and-a-garden"}
#     expect: {outcome: "mlt-document"}
test_petty if {
	answer := policy.decision with input as {"facts": {"conflict": "petty-cash-and-a-garden"}}
	answer.outcome == "mlt-document"
}
