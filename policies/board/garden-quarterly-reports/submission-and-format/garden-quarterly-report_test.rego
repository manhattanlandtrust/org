# The examples of The quarterly report, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-quarterly-report_test"]

import data.handbook.mlt.policies["garden-quarterly-report"] as policy
import data.org.fairgarden.finances.policies.reports as standard
import rego.v1

# Example: The May to July report, sent August 20 with every receipt
# The garden has its own sub-account (Option A), it was sent by its quarter’s
# due date: August 30, November 30, February 28 or May 30,
# every check and receipt is attached, petty cash is reported from its opening
# to its closing balance, and the garden keeps petty cash.
# The answer should be yes.

# METADATA
# title: "The May to July report, sent August 20 with every receipt"
# custom:
#   example:
#     id: "august"
#     title: "The May to July report, sent August 20 with every receipt"
#     facts:
#       "main-account": false
#       "receipts-attached": true
#       "petty-cash-reported": true
#       "keeps-petty-cash": true
#       "sent-by-due-date": true
#     expect: {allow: true}
test_august if {
	answer := policy.decision with input as {"facts": {
		"main-account": false,
		"sent-by-due-date": true,
		"receipts-attached": true,
		"petty-cash-reported": true,
		"keeps-petty-cash": true,
	}}
	answer.allow == true
}

# Example: Sent in mid-September
# The garden has its own sub-account (Option A), it was sent after its quarter’s
# due date, every check and receipt is attached, petty cash is reported from its
# opening to its closing balance, and the garden keeps petty cash.
# The answer should be no, because of (a).

# METADATA
# title: "Sent in mid-September"
# custom:
#   example:
#     id: "september"
#     title: "Sent in mid-September"
#     facts:
#       "main-account": false
#       "receipts-attached": true
#       "petty-cash-reported": true
#       "keeps-petty-cash": true
#       "sent-by-due-date": false
#     expect: {allow: false, because: ["due-date"]}
test_september if {
	answer := policy.decision with input as {"facts": {
		"main-account": false,
		"sent-by-due-date": false,
		"receipts-attached": true,
		"petty-cash-reported": true,
		"keeps-petty-cash": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"due-date"}
}

# Example: The November to January report, sent March 1
# The garden has its own sub-account (Option A), it was sent after its quarter’s
# due date, every check and receipt is attached, petty cash is reported from its
# opening to its closing balance, and the garden keeps petty cash.
# The answer should be no, because of (a).

# METADATA
# title: "The November to January report, sent March 1"
# custom:
#   example:
#     id: "march"
#     title: "The November to January report, sent March 1"
#     facts:
#       "main-account": false
#       "sent-by-due-date": false
#       "receipts-attached": true
#       "petty-cash-reported": true
#       "keeps-petty-cash": true
#     expect: {allow: false, because: ["due-date"]}
test_march if {
	answer := policy.decision with input as {"facts": {
		"main-account": false,
		"sent-by-due-date": false,
		"receipts-attached": true,
		"petty-cash-reported": true,
		"keeps-petty-cash": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"due-date"}
}

# Example: Sent on time, without the receipts
# The garden has its own sub-account (Option A), it was sent by its quarter’s
# due date: August 30, November 30, February 28 or May 30,
# some checks or receipts are missing, petty cash is reported from its opening
# to its closing balance, and the garden keeps petty cash.
# The answer should be no, because of (b).

# METADATA
# title: "Sent on time, without the receipts"
# custom:
#   example:
#     id: "no-receipts"
#     title: "Sent on time, without the receipts"
#     facts:
#       "main-account": false
#       "receipts-attached": false
#       "petty-cash-reported": true
#       "keeps-petty-cash": true
#       "sent-by-due-date": true
#     expect: {allow: false, because: ["receipts"]}
test_no_receipts if {
	answer := policy.decision with input as {"facts": {
		"main-account": false,
		"sent-by-due-date": true,
		"receipts-attached": false,
		"petty-cash-reported": true,
		"keeps-petty-cash": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"receipts"}
}

# Example: A garden whose money MLT holds, which logs its petty cash
# MLT holds the garden’s money in its main account (Option B),
# it was sent after its quarter’s due date, some checks or receipts are missing,
# petty cash is reported from its opening to its closing balance,
# and the garden keeps petty cash.
# The answer should be yes.

# METADATA
# title: "A garden whose money MLT holds, which logs its petty cash"
# custom:
#   example:
#     id: "option-b"
#     title: "A garden whose money MLT holds, which logs its petty cash"
#     facts:
#       "main-account": true
#       "receipts-attached": false
#       "petty-cash-reported": true
#       "keeps-petty-cash": true
#       "sent-by-due-date": false
#     expect: {allow: true}
test_option_b if {
	answer := policy.decision with input as {"facts": {
		"main-account": true,
		"sent-by-due-date": false,
		"receipts-attached": false,
		"petty-cash-reported": true,
		"keeps-petty-cash": true,
	}}
	answer.allow == true
}

# What it allows in "The May to July report, sent August 20 with every receipt",
# nothing these documents follow refuses outright in the standard it answers.
test_august_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"main-account": false,
		"sent-by-due-date": true,
		"receipts-attached": true,
		"petty-cash-reported": true,
		"keeps-petty-cash": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A garden whose money MLT holds, which logs its petty cash",
# nothing these documents follow refuses outright in the standard it answers.
test_option_b_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"main-account": true,
		"sent-by-due-date": false,
		"receipts-attached": false,
		"petty-cash-reported": true,
		"keeps-petty-cash": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Sent in mid-September", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_september_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"main-account": false,
		"sent-by-due-date": false,
		"receipts-attached": true,
		"petty-cash-reported": true,
		"keeps-petty-cash": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The November to January report, sent March 1",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_march_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"main-account": false,
		"sent-by-due-date": false,
		"receipts-attached": true,
		"petty-cash-reported": true,
		"keeps-petty-cash": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Sent on time, without the receipts",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_no_receipts_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"main-account": false,
		"sent-by-due-date": true,
		"receipts-attached": false,
		"petty-cash-reported": true,
		"keeps-petty-cash": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["garden-quarterly-report"].decision`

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
