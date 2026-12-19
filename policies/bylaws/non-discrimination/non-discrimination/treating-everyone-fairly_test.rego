# The examples of Treating everyone fairly, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["treating-everyone-fairly_test"]

import data.handbook.mlt.policies["treating-everyone-fairly"] as policy
import rego.v1

# Example: Choosing a contractor on price and quality
# It turns on no ground the law or these bylaws protect.
# The answer should be yes.

# METADATA
# title: "Choosing a contractor on price and quality"
# custom:
#   example:
#     id: "all-well"
#     title: "Choosing a contractor on price and quality"
#     facts: {"protected-grounds": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"protected-grounds": false}}
	answer.allow == true
}

# Example: Turning down an applicant for their age
# It turns on race, color, creed, sex, age, ethnicity, national origin,
# marital status, sexual preference, mental or physical ability,
# or another category the law protects.
# The answer should be no.

# METADATA
# title: "Turning down an applicant for their age"
# custom:
#   example:
#     id: "not-fair"
#     title: "Turning down an applicant for their age"
#     facts: {"protected-grounds": true}
#     expect: {allow: false, because: ["fair"]}
test_not_fair if {
	answer := policy.decision with input as {"facts": {"protected-grounds": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"fair"}
}
