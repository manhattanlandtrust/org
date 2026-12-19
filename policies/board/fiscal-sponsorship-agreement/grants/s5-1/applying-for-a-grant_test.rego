# The examples of Applying for a grant, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["applying-for-a-grant_test"]

import data.handbook.mlt.policies["applying-for-a-grant"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import data.org.fairgarden.finances.policies.grants as standard
import rego.v1

# Example: A foundation grant for 501(c)(3)s
# The grant needs a 501(c)(3) to apply and the application uses MLT’s name.
# The answer should be MLT, for its network of gardens.

# METADATA
# title: "A foundation grant for 501(c)(3)s"
# custom:
#   example:
#     id: "foundation"
#     title: "A foundation grant for 501(c)(3)s"
#     facts: {"needs-501c3": true, "uses-sponsor-name": true}
#     expect: {outcome: "mlt"}
test_foundation if {
	answer := policy.decision with input as {"facts": {"needs-501c3": true, "uses-sponsor-name": true}}
	answer.outcome == "mlt"
}

# Example: A grant from a local business that sponsors the garden itself, once
# The grant does not need a 501(c)(3) and the application does not use
# MLT’s name.
# The answer should be the garden, telling MLT.

# METADATA
# title: "A grant from a local business that sponsors the garden itself, once"
# custom:
#   example:
#     id: "local-shop"
#     title: "A grant from a local business that sponsors the garden
#       itself, once"
#     facts: {"needs-501c3": false, "uses-sponsor-name": false}
#     expect: {outcome: "garden-telling-mlt"}
test_local_shop if {
	answer := policy.decision with input as {"facts": {"needs-501c3": false, "uses-sponsor-name": false}}
	answer.outcome == "garden-telling-mlt"
}

# Example: A grant the garden wants to apply for as an MLT garden
# The grant does not need a 501(c)(3) and the application uses MLT’s name.
# The answer should be the garden, with MLT’s written approval first.

# METADATA
# title: "A grant the garden wants to apply for as an MLT garden"
# custom:
#   example:
#     id: "as-mlt"
#     title: "A grant the garden wants to apply for as an MLT garden"
#     facts: {"needs-501c3": false, "uses-sponsor-name": true}
#     expect: {outcome: "garden-with-approval"}
test_as_mlt if {
	answer := policy.decision with input as {"facts": {"needs-501c3": false, "uses-sponsor-name": true}}
	answer.outcome == "garden-with-approval"
}

# Who it says decides in "A foundation grant for 501(c)(3)s" still decides in
# the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_foundation_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"needs-501c3": true,
		"uses-sponsor-name": true,
	}}]
	every answer in answers {
		approves(answer, "mlt")
	}
}

# Who it says decides in "A grant from a local business
# that sponsors the garden itself, once" still decides in the standard it
# answers, in turn with whoever an organization that follows these
# documents says.
test_local_shop_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"needs-501c3": false,
		"uses-sponsor-name": false,
	}}]
	every answer in answers {
		approves(answer, "garden-telling-mlt")
	}
}

# Who it says decides in "A grant the garden wants to apply for as an MLT
# garden" still decides in the standard it answers,
# in turn with whoever an organization that follows these documents says.
test_as_mlt_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"needs-501c3": false,
		"uses-sponsor-name": true,
	}}]
	every answer in answers {
		approves(answer, "garden-with-approval")
	}
}

# Who it says decides in "A foundation grant for 501(c)(3)s" still decides in
# the agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_foundation_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"needs-501c3": true,
		"uses-sponsor-name": true,
		"clause": "finances.fairgarden.org/policies/grants",
	}}]
	every answer in answers {
		approves(answer, "mlt")
	}
}

# Who it says decides in "A grant from a local business
# that sponsors the garden itself, once" still decides in the agreement it is a
# clause of, in turn with whoever an organization
# that follows these documents says.
test_local_shop_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"needs-501c3": false,
		"uses-sponsor-name": false,
		"clause": "finances.fairgarden.org/policies/grants",
	}}]
	every answer in answers {
		approves(answer, "garden-telling-mlt")
	}
}

# Who it says decides in "A grant the garden wants to apply for as an MLT
# garden" still decides in the agreement it is a clause of,
# in turn with whoever an organization that follows these documents says.
test_as_mlt_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"needs-501c3": false,
		"uses-sponsor-name": true,
		"clause": "finances.fairgarden.org/policies/grants",
	}}]
	every answer in answers {
		approves(answer, "garden-with-approval")
	}
}

# Whether an answer has this outcome among those who decide:
# the first, or any after it in turn.
approves(answer, outcome) if answer.outcome == outcome

approves(answer, outcome) if {
	some approval in answer.approvals
	approval.outcome == outcome
}
