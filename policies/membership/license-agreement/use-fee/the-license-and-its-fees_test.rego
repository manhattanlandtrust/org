# What The license and its fees settles, as tests:
# opa test shows it still stands where it is asked.
package handbook.mlt.tests["the-license-and-its-fees_test"]

import data.org.fairgarden.membership.policies.dues as standard
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# What it settles, the standard it answers still settles,
# and nothing that follows these documents settles otherwise.
test_its_terms_stand if {
	answers := [answer | answer := standard.decision with input as {"facts": {}}]
	every answer in answers {
		not conflicted(answer)
		every id, value in {"signing-fee": 10, "annual-fee": 100, "years": 2, "renewal-notice": 60} {
			answer.terms[id] == value
		}
	}
}

# What it settles, the agreement it is a clause of still settles,
# and nothing that follows these documents settles otherwise.
test_its_terms_stand_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"clause": "membership.fairgarden.org/policies/dues",
	}}]
	every answer in answers {
		not conflicted(answer)
		every id, value in {"signing-fee": 10, "annual-fee": 100, "years": 2, "renewal-notice": 60} {
			answer.terms[id] == value
		}
	}
}

# Whether something it settles is settled otherwise by an organization
# that follows these documents.
conflicted(answer) if count(answer.conflicts) > 0
