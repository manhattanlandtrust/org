# What The land settles, as tests: opa test shows it still stands
# where it is asked.
package handbook.mlt.tests["the-licensed-land_test"]

import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# What it settles, the agreement it is a clause of still settles,
# and nothing that follows these documents settles otherwise.
test_its_terms_stand_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {"clause": "the-licensed-land"}}]
	every answer in answers {
		not conflicted(answer)
		every id, value in {"address": "[Garden Address]", "block": "[Block]", "lot": "[Lot]"} {
			answer.terms[id] == value
		}
	}
}

# Whether something it settles is settled otherwise by an organization
# that follows these documents.
conflicted(answer) if count(answer.conflicts) > 0
