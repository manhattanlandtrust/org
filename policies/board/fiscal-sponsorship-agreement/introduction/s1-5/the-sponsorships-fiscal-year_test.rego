# What The fiscal year settles, as tests: opa test shows it still stands
# where it is asked.
package handbook.mlt.tests["the-sponsorships-fiscal-year_test"]

import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import data.org.fairgarden.finances.policies["fiscal-year"] as standard
import rego.v1

# What it settles, the standard it answers still settles,
# and nothing that follows these documents settles otherwise.
test_its_terms_stand if {
	answers := [answer | answer := standard.decision with input as {"facts": {}}]
	every answer in answers {
		not conflicted(answer)
		every id, value in {"starts-in": "may", "starts-on": 1} {
			answer.terms[id] == value
		}
	}
}

# What it settles, the agreement it is a clause of still settles,
# and nothing that follows these documents settles otherwise.
test_its_terms_stand_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"clause": "finances.fairgarden.org/policies/fiscal-year",
	}}]
	every answer in answers {
		not conflicted(answer)
		every id, value in {"starts-in": "may", "starts-on": 1} {
			answer.terms[id] == value
		}
	}
}

# Whether something it settles is settled otherwise by an organization
# that follows these documents.
conflicted(answer) if count(answer.conflicts) > 0
