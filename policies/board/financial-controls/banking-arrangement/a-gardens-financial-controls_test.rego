# What A garden’s financial controls settles, as tests:
# opa test shows it still stands where it is asked.
package handbook.mlt.tests["a-gardens-financial-controls_test"]

import data.org.fairgarden.finances.policies.controls as standard
import rego.v1

# What it settles, the standard it answers still settles,
# and nothing that follows these documents settles otherwise.
test_its_terms_stand if {
	answers := [answer | answer := standard.decision with input as {"facts": {}}]
	every answer in answers {
		not conflicted(answer)
		every id, value in {"petty-cash": 100} {
			answer.terms[id] == value
		}
	}
}

# Whether something it settles is settled otherwise by an organization
# that follows these documents.
conflicted(answer) if count(answer.conflicts) > 0
