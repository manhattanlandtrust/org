# The examples of Who is who in MLT, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["who-is-who-in-mlt_test"]

import data.handbook.mlt.policies["who-is-who-in-mlt"] as policy
import rego.v1

# Example: A gardener their garden elected its Representative
# The person is not an Honorary or Ex-Officio Director,
# the person is not a Director, the person’s garden elected them its
# Representative, the person is not their garden’s Alternate,
# and the person is a gardener of a Member Garden.
# The answer should be a Representative, who votes for their garden at meetings
# of the Members.

# METADATA
# title: "A gardener their garden elected its Representative"
# custom:
#   example:
#     id: "representative"
#     title: "A gardener their garden elected its Representative"
#     facts:
#       honorary: false
#       "is-director": false
#       "elected-representative": true
#       "elected-alternate": false
#       "is-gardener": true
#     expect: {outcome: "representative"}
test_representative if {
	answer := policy.decision with input as {"facts": {
		"honorary": false,
		"is-director": false,
		"elected-representative": true,
		"elected-alternate": false,
		"is-gardener": true,
	}}
	answer.outcome == "representative"
}

# Example: A gardener elected Alternate
# The person is not an Honorary or Ex-Officio Director,
# the person is not a Director, the person is not their garden’s Representative,
# the person’s garden elected them its Alternate,
# and the person is a gardener of a Member Garden.
# The answer should be an Alternate, who votes for their garden
# when its Representative cannot.

# METADATA
# title: "A gardener elected Alternate"
# custom:
#   example:
#     id: "alternate"
#     title: "A gardener elected Alternate"
#     facts:
#       honorary: false
#       "is-director": false
#       "elected-representative": false
#       "elected-alternate": true
#       "is-gardener": true
#     expect: {outcome: "alternate"}
test_alternate if {
	answer := policy.decision with input as {"facts": {
		"honorary": false,
		"is-director": false,
		"elected-representative": false,
		"elected-alternate": true,
		"is-gardener": true,
	}}
	answer.outcome == "alternate"
}

# Example: A gardener elected to the Board
# The person is not an Honorary or Ex-Officio Director,
# the person is a Director, the person is not their garden’s Representative,
# the person is not their garden’s Alternate, and the person is a gardener of a
# Member Garden.
# The answer should be a Director, who votes on the Board.

# METADATA
# title: "A gardener elected to the Board"
# custom:
#   example:
#     id: "director"
#     title: "A gardener elected to the Board"
#     facts:
#       honorary: false
#       "is-director": true
#       "elected-representative": false
#       "elected-alternate": false
#       "is-gardener": true
#     expect: {outcome: "director"}
test_director if {
	answer := policy.decision with input as {"facts": {
		"honorary": false,
		"is-director": true,
		"elected-representative": false,
		"elected-alternate": false,
		"is-gardener": true,
	}}
	answer.outcome == "director"
}

# Example: A founder made an Honorary Director
# The person is an Honorary or Ex-Officio Director,
# the person is not a Director, the person is not their garden’s Representative,
# the person is not their garden’s Alternate, and the person is not a gardener
# of a Member Garden.
# The answer should be an Honorary or Ex-Officio Director,
# who takes part and does not vote.

# METADATA
# title: "A founder made an Honorary Director"
# custom:
#   example:
#     id: "honorary"
#     title: "A founder made an Honorary Director"
#     facts:
#       honorary: true
#       "is-director": false
#       "elected-representative": false
#       "elected-alternate": false
#       "is-gardener": false
#     expect: {outcome: "honorary-director"}
test_honorary if {
	answer := policy.decision with input as {"facts": {
		"honorary": true,
		"is-director": false,
		"elected-representative": false,
		"elected-alternate": false,
		"is-gardener": false,
	}}
	answer.outcome == "honorary-director"
}

# Example: A gardener with no office
# The person is not an Honorary or Ex-Officio Director,
# the person is not a Director, the person is not their garden’s Representative,
# the person is not their garden’s Alternate, and the person is a gardener of a
# Member Garden.
# The answer should be a gardener of a Member Garden, with no vote of their own.

# METADATA
# title: "A gardener with no office"
# custom:
#   example:
#     id: "gardener"
#     title: "A gardener with no office"
#     facts:
#       honorary: false
#       "is-director": false
#       "elected-representative": false
#       "elected-alternate": false
#       "is-gardener": true
#     expect: {outcome: "gardener"}
test_gardener if {
	answer := policy.decision with input as {"facts": {
		"honorary": false,
		"is-director": false,
		"elected-representative": false,
		"elected-alternate": false,
		"is-gardener": true,
	}}
	answer.outcome == "gardener"
}

# Example: A neighbor visiting a garden
# The person is not an Honorary or Ex-Officio Director,
# the person is not a Director, the person is not their garden’s Representative,
# the person is not their garden’s Alternate, and the person is not a gardener
# of a Member Garden.
# The answer should be a member of the public.

# METADATA
# title: "A neighbor visiting a garden"
# custom:
#   example:
#     id: "neighbor"
#     title: "A neighbor visiting a garden"
#     facts:
#       honorary: false
#       "is-director": false
#       "elected-representative": false
#       "elected-alternate": false
#       "is-gardener": false
#     expect: {outcome: "public"}
test_neighbor if {
	answer := policy.decision with input as {"facts": {
		"honorary": false,
		"is-director": false,
		"elected-representative": false,
		"elected-alternate": false,
		"is-gardener": false,
	}}
	answer.outcome == "public"
}
