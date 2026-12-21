# The examples of A petty cash fund, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["a-petty-cash-fund_test"]

import data.handbook.mlt.policies["a-petty-cash-fund"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import data.org.fairgarden.finances.policies["petty-cash-fund"] as standard
import rego.v1

# Example: An approved fund of $60
# MLT approved a petty cash fund for the garden, the size of the fund is $60,
# and the largest fund MLT allows the garden, which is $100
# unless MLT sets another is $100.
# The answer should be yes.

# METADATA
# title: "An approved fund of $60"
# custom:
#   example:
#     id: "sixty"
#     title: "An approved fund of $60"
#     facts: {"petty-cash-approved": true, "fund-size": 60, "largest-fund": 100}
#     expect: {allow: true}
test_sixty if {
	answer := policy.decision with input as {"facts": {
		"petty-cash-approved": true,
		"fund-size": 60,
		"largest-fund": 100,
	}}
	answer.allow == true
}

# Example: A fund of $200
# MLT approved a petty cash fund for the garden, the size of the fund is $200,
# and the largest fund MLT allows the garden, which is $100
# unless MLT sets another is $100.
# The answer should be no, because of (b).

# METADATA
# title: "A fund of $200"
# custom:
#   example:
#     id: "two-hundred"
#     title: "A fund of $200"
#     facts:
#       "petty-cash-approved": true
#       "fund-size": 200
#       "largest-fund": 100
#     expect: {allow: false, because: ["small"]}
test_two_hundred if {
	answer := policy.decision with input as {"facts": {
		"petty-cash-approved": true,
		"fund-size": 200,
		"largest-fund": 100,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"small"}
}

# Example: A coffee tin of cash nobody approved
# MLT has not approved a petty cash fund for the garden,
# the size of the fund is $30, and the largest fund MLT allows the garden,
# which is $100 unless MLT sets another is $100.
# The answer should be no, because of (a).

# METADATA
# title: "A coffee tin of cash nobody approved"
# custom:
#   example:
#     id: "unapproved"
#     title: "A coffee tin of cash nobody approved"
#     facts:
#       "petty-cash-approved": false
#       "fund-size": 30
#       "largest-fund": 100
#     expect: {allow: false, because: ["approved"]}
test_unapproved if {
	answer := policy.decision with input as {"facts": {
		"petty-cash-approved": false,
		"fund-size": 30,
		"largest-fund": 100,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "An approved fund of $60", nothing these documents follow
# refuses outright in the standard it answers.
test_sixty_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"petty-cash-approved": true,
		"fund-size": 60,
		"largest-fund": 100,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A fund of $200", the standard it answers still refuses,
# whatever an organization that follows these documents adds.
test_two_hundred_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"petty-cash-approved": true,
		"fund-size": 200,
		"largest-fund": 100,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A coffee tin of cash nobody approved",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_unapproved_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"petty-cash-approved": false,
		"fund-size": 30,
		"largest-fund": 100,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A fund of $200", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_two_hundred_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"petty-cash-approved": true,
		"fund-size": 200,
		"largest-fund": 100,
		"clause": "finances.fairgarden.org/policies/petty-cash-fund",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A coffee tin of cash nobody approved",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_unapproved_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"petty-cash-approved": false,
		"fund-size": 30,
		"largest-fund": 100,
		"clause": "finances.fairgarden.org/policies/petty-cash-fund",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["a-petty-cash-fund"].decision`

# Whether an answer beneath this one, of an organization these documents follow,
# refuses outright: for what it was told, and not for what it was not.
refused_beneath(answer) if {
	some mine in answer.by
	mine.by == own
	some other in answer.by
	other.layer < mine.layer
	other.decision.allow == false
	not lacking(other)
}

# Whether an answer wants facts it was not told.
lacking(other) if count(other.decision.missing) > 0
