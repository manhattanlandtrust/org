# What MLT’s address for notices settles, as tests:
# opa test shows it still stands where it is asked.
package handbook.mlt.tests["mlts-address-for-notices_test"]

import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# What it settles, the agreement it is a clause of still settles,
# and nothing that follows these documents settles otherwise.
test_its_terms_stand_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {"clause": "mlts-address-for-notices"}}]
	every answer in answers {
		not conflicted(answer)
		every id, value in {
			"address": "The Manhattan Land Trust, 148 West 37th Street, 13th Floor, New York, NY 10018",
			"to": "the President of the Board of Directors",
		} {
			answer.terms[id] == value
		}
	}
}

# Whether something it settles is settled otherwise by an organization
# that follows these documents.
conflicted(answer) if count(answer.conflicts) > 0
