# The examples of What a decision of the Members takes, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["what-the-members-decide_test"]

import data.handbook.mlt.policies["what-the-members-decide"] as policy
import rego.v1

# Example: Electing the Directors
# What is being decided is electing the Directors.
# The answer should be a majority of the votes cast.

# METADATA
# title: "Electing the Directors"
# custom:
#   example:
#     id: "election"
#     title: "Electing the Directors"
#     facts: {matter: "electing-directors"}
#     expect: {outcome: "majority"}
test_election if {
	answer := policy.decision with input as {"facts": {"matter": "electing-directors"}}
	answer.outcome == "majority"
}

# Example: Selling a garden lot
# What is being decided is selling land MLT owns.
# The answer should be a majority of the votes cast.

# METADATA
# title: "Selling a garden lot"
# custom:
#   example:
#     id: "selling-a-lot"
#     title: "Selling a garden lot"
#     facts: {matter: "selling-land"}
#     expect: {outcome: "majority"}
test_selling_a_lot if {
	answer := policy.decision with input as {"facts": {"matter": "selling-land"}}
	answer.outcome == "majority"
}

# Example: Amending the bylaws
# What is being decided is amending the certificate of incorporation
# or these bylaws.
# The answer should be two-thirds of the votes cast,
# and at least as many votes for it as make a quorum.

# METADATA
# title: "Amending the bylaws"
# custom:
#   example:
#     id: "new-bylaws"
#     title: "Amending the bylaws"
#     facts: {matter: "amending"}
#     expect: {outcome: "two-thirds"}
test_new_bylaws if {
	answer := policy.decision with input as {"facts": {"matter": "amending"}}
	answer.outcome == "two-thirds"
}

# Example: Merging with another land trust
# What is being decided is a plan of merger.
# The answer should be two-thirds of the votes cast,
# and at least as many votes for it as make a quorum.

# METADATA
# title: "Merging with another land trust"
# custom:
#   example:
#     id: "merging"
#     title: "Merging with another land trust"
#     facts: {matter: "merger"}
#     expect: {outcome: "two-thirds"}
test_merging if {
	answer := policy.decision with input as {"facts": {"matter": "merger"}}
	answer.outcome == "two-thirds"
}

# Example: Approving a financial statement
# What is being decided is anything else.
# The answer should be a majority of the votes cast.

# METADATA
# title: "Approving a financial statement"
# custom:
#   example:
#     id: "a-budget"
#     title: "Approving a financial statement"
#     facts: {matter: "other"}
#     expect: {outcome: "majority"}
test_a_budget if {
	answer := policy.decision with input as {"facts": {"matter": "other"}}
	answer.outcome == "majority"
}
