# What The law that governs it settles, as tests:
# opa test shows it still stands where it is asked.
package handbook.mlt.tests["the-sponsorships-governing-law_test"]

import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# What it settles, the agreement it is a clause of still settles,
# and nothing that follows these documents settles otherwise.
test_its_terms_stand_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"clause": "the-sponsorships-governing-law",
	}}]
	every answer in answers {
		not conflicted(answer)
		every id, value in {"law": "the State of New York"} {
			answer.terms[id] == value
		}
	}
}

# Whether something it settles is settled otherwise by an organization
# that follows these documents.
conflicted(answer) if count(answer.conflicts) > 0
