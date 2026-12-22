# METADATA
# title: "Where the documents disagree with themselves, still to be settled"
# custom:
#   inconsistencies:
#     list:
#       - id: "yearly-license-fee"
#         title: "What a garden pays each year"
#         question: "Is the least a garden group pays each year $100,
#           as the figure says, or $50, as the words do?"
#         says: "Section 4 of the license (Use Fee) says “Fifty Dollars
#           ($100.00)”. The 2025 to 2027 license raised the fee from $50 to
#           $100: the figure was changed, and the words before it were not."
#         reading: "The license and its fees goes by the figure:
#           at least $100 a year."
#         policies: ["the-license-and-its-fees"]
#       - id: "license-end-date"
#         title: "When the license ends"
#         question: "Does the license end on April 30, 2027,
#           as its first page says, or on one of the two earlier dates it
#           also gives?"
#         says: "The first page says “2025-05-01 until 2027-04-30”.
#           In the license the members adopted, section 5 (Length of Agreement)
#           says two years “beginning upon signing and ending on April 30th,
#           2023”, and section 13 (Notices and Contact Persons) says “MLT
#           License Agreement ending 2025-04-30”.
#           Both dates are before this license begins.
#           As kept here, section 5 has a blank for the date,
#           and section 13 leaves that line out."
#         reading: "The license and its fees goes by the first page:
#           two years, to April 30, 2027. Renewing a license names no date:
#           it counts 60 days back from whenever the old one ends."
#         policies:
#           - "the-license-and-its-fees"
#           - "renewing-a-license"
#           - "sending-a-notice"
package handbook.mlt.inconsistencies

import rego.v1

# The inconsistencies, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.inconsistencies
}

list := record.list
