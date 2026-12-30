#!/usr/bin/env bash
# Fills the capture stack with fictional patients, as the clients hospital-a, hospital-b and clinic-c would, and
# then asks as record-viewer and clinic-c, so that the audit has queries in it. See ../README.md, "The console
# captures". Run it once on a fresh stack: a second run sends everything again, and the merge is refused.
#
#   docker compose -p idem-landing-capture up -d --wait && ./feed.sh
set -euo pipefail
cd "$(dirname "$0")"
IDEM=http://127.0.0.1:18080/fhir
TOKEN_URI=http://127.0.0.1:18180/realms/care/protocol/openid-connect/token
NATIONAL=urn:oid:2.999.0.1 HOSPITAL_A=urn:oid:2.999.1.1 HOSPITAL_B=urn:oid:2.999.1.2 CLINIC_C=urn:oid:2.999.1.3
FHIR=(-H 'Accept: application/fhir+json' -H 'Content-Type: application/fhir+json')

declare -A TOKENS
for CLIENT in hospital-a hospital-b clinic-c record-viewer; do
    TOKENS[$CLIENT]=$(curl -sS --fail-with-body -d grant_type=client_credentials -d "client_id=$CLIENT" -d client_secret=secret "$TOKEN_URI" |
        sed 's/.*"access_token":"\([^"]*\)".*/\1/')
done

# request <client> <what it is> <curl options and the path>: says the status, and stops if it is not the expected one
request() {
    local -r client=$1 what=$2 expected=${EXPECT:-2} path=${*: -1}
    local status
    status=$(curl -sS -o /dev/null -w '%{http_code}' -H "Authorization: Bearer ${TOKENS[$client]}" "${FHIR[@]}" "${@:3:$#-3}" "$IDEM$path")
    echo "$status  $client: $what"
    [ "${status:0:1}" = "$expected" ] || { echo "expected ${expected}xx" >&2; exit 1; }
}

id() { printf '{"system":"%s","value":"%s"}' "$1" "$2"; }

# person <given> <family> <birth date> <gender> <street> <postal code> <city>
person() {
    printf '"active":true,"name":[{"use":"official","given":["%s"],"family":"%s"}],"birthDate":"%s","gender":"%s",' "${@:1:4}"
    printf '"address":[{"line":["%s"],"postalCode":"%s","city":"%s"}]' "${@:5:3}"
}

# feed <client> <system> <value> <other content> [<other identifier>...]: ITI-104
feed() {
    local -r client=$1 system=$2 value=$3 content=$4
    local identifiers identifier
    identifiers=$(id "$system" "$value")
    for identifier in "${@:5}"; do identifiers+=",$identifier"; done
    request "$client" "feeds $value" -X PUT \
        --data "{\"resourceType\":\"Patient\",\"identifier\":[$identifiers],$content}" "/Patient?identifier=$system%7C$value"
}

uuid() { cat /proc/sys/kernel/random/uuid; }

# Anna Jansen: both hospitals know her national number. The clinic does not, and has the number that Hospital B
# referred her under. Hospital A sends her as a message (ITI-93)
ANNA=$(person Anna Jansen 1984-06-17 female 'Lindenlaan 4' 3581 Utrecht)
request hospital-a 'feeds A-104522 as a message' -X POST --data @- '/$process-message' <<JSON
{ "resourceType": "Bundle", "id": "$(uuid)", "type": "message", "entry": [
  { "fullUrl": "urn:uuid:$(uuid)", "resource": { "resourceType": "MessageHeader", "id": "$(uuid)",
      "eventUri": "urn:ihe:iti:pmir:2019:patient-feed",
      "source": { "endpoint": "https://hospital-a.example.org/fhir" },
      "destination": [ { "endpoint": "https://idem.example.org/fhir/\$process-message" } ],
      "focus": [ { "reference": "Bundle/changes" } ] } },
  { "fullUrl": "urn:uuid:$(uuid)", "resource": { "resourceType": "Bundle", "id": "changes", "type": "history", "entry": [
    { "fullUrl": "urn:uuid:$(uuid)",
      "resource": { "resourceType": "Patient",
        "identifier": [ $(id $HOSPITAL_A A-104522), $(id $NATIONAL 840617-2291) ], $ANNA },
      "request": { "method": "POST", "url": "Patient" }, "response": { "status": "200" } } ] } } ] }
JSON
feed hospital-b $HOSPITAL_B B-88310 "$ANNA" "$(id $NATIONAL 840617-2291)"
feed clinic-c $CLINIC_C C-2057 "$ANNA" "$(id $HOSPITAL_B B-88310)"
# her twin sister, whom only the clinic knows
feed clinic-c $CLINIC_C C-2058 "$(person Sara Jansen 1984-06-17 female 'Lindenlaan 4' 3581 Utrecht),\"multipleBirthBoolean\":true"

# people whom two sources know under the same national number
PIETER=$(person Pieter 'de Vries' 1948-01-02 male 'Zeedijk 15' 4381 Vlissingen)
feed hospital-a $HOSPITAL_A A-100871 "$PIETER" "$(id $NATIONAL 480102-1175)"
feed hospital-b $HOSPITAL_B B-81244 "$PIETER" "$(id $NATIONAL 480102-1175)"
EMMA=$(person Emma Visser 1991-09-23 female 'Molenpad 8' 2801 Gouda)
feed hospital-a $HOSPITAL_A A-107310 "$EMMA" "$(id $NATIONAL 910923-3408)"
feed clinic-c $CLINIC_C C-2101 "$EMMA" "$(id $NATIONAL 910923-3408)"
THOMAS=$(person Thomas Vos 1990-08-27 male 'Parkweg 40' 2611 Delft)
feed hospital-a $HOSPITAL_A A-106618 "$THOMAS" "$(id $NATIONAL 900827-2953)"
feed hospital-b $HOSPITAL_B B-92051 "$THOMAS" "$(id $NATIONAL 900827-2953)"
DAAN=$(person Daan Hendriks 1963-12-05 male 'Kerkstraat 12' 2311 Leiden)
feed hospital-b $HOSPITAL_B B-87702 "$DAAN" "$(id $NATIONAL 631205-8840)"
feed clinic-c $CLINIC_C C-2133 "$DAAN" "$(id $NATIONAL 631205-8840)"
EVA=$(person Eva Kok 1957-05-08 female 'Dorpsstraat 3' 6811 Arnhem)
feed hospital-a $HOSPITAL_A A-103349 "$EVA" "$(id $NATIONAL 570508-1296)"
feed clinic-c $CLINIC_C C-2077 "$EVA" "$(id $NATIONAL 570508-1296)"

# people whom one source knows
feed hospital-b $HOSPITAL_B B-90417 "$(person Lucas Meijer 1976-03-11 male 'Havenweg 71' 3011 Rotterdam)" "$(id $NATIONAL 760311-5562)"
feed hospital-b $HOSPITAL_B B-85390 "$(person Julia Peters 1968-04-14 female 'Stationsplein 1' 6511 Nijmegen)" "$(id $NATIONAL 680414-3371)"
feed hospital-a $HOSPITAL_A A-110245 "$(person Noor 'de Wit' 2012-03-09 female 'Kerkstraat 28' 2311 Leiden)" "$(id $NATIONAL 120309-6027)"
feed hospital-a $HOSPITAL_A A-111002 "$(person Finn Dekker 2019-01-30 male 'Singel 9' 3811 Amersfoort)" "$(id $NATIONAL 190130-4418)"

# possible duplicates: the same name and birth date, and nothing that links them
MILA=$(person Mila Novak 1985-06-12 female 'Beatrixlaan 22' 6811 Arnhem)
feed clinic-c $CLINIC_C C-2140 "$MILA"
feed hospital-b $HOSPITAL_B B-93377 "$MILA"
feed hospital-a $HOSPITAL_A A-102256 "$(person Sofie Bakker 1972-07-19 female 'Dorpsstraat 31' 2611 Delft)" "$(id $NATIONAL 720719-4410)"
feed hospital-a $HOSPITAL_A A-109984 "$(person Sofie Bakker 1972-07-19 female 'Parkweg 7' 2611 Delft)"

# a contradiction: Hospital B's record has Hospital A's number of somebody with another national number
feed hospital-a $HOSPITAL_A A-108433 "$(person Iris Mulder 2001-02-03 female 'Molenpad 80' 2801 Gouda)" "$(id $NATIONAL 010203-6614)"
feed hospital-b $HOSPITAL_B B-91530 "$(person Irene Mulder 1999-10-21 female 'Molenpad 18' 2801 Gouda)" "$(id $NATIONAL 991021-7732)" "$(id $HOSPITAL_A A-108433)"

# a merge: registered again at the emergency department, and put right by the hospital
feed hospital-a $HOSPITAL_A A-101190 "$(person Willem Smit 1955-11-30 male 'Havenweg 12' 3011 Rotterdam)" "$(id $NATIONAL 551130-2087)"
AGAIN=$(person Willem Smit 1955-11-30 male Unknown 3011 Rotterdam)
feed hospital-a $HOSPITAL_A A-109120 "$AGAIN"
feed hospital-a $HOSPITAL_A A-109120 \
    "${AGAIN/true/false},\"link\":[{\"type\":\"replaced-by\",\"other\":{\"identifier\":$(id $HOSPITAL_A A-101190)}}]"

# queries, for the audit
request record-viewer 'asks for the identifiers of A-104522' "/Patient/\$ihe-pix?sourceIdentifier=$HOSPITAL_A%7CA-104522"
request clinic-c 'asks for the identifiers of C-2101' "/Patient/\$ihe-pix?sourceIdentifier=$CLINIC_C%7CC-2101"
request record-viewer 'searches for Vos, born 1990-08-27' '/Patient?family=Vos&birthdate=1990-08-27'
request record-viewer 'asks who Anna Jansen could be' -X POST --data @- '/Patient/$match' <<JSON
{ "resourceType": "Parameters", "parameter": [ { "name": "resource", "resource": {
    "resourceType": "Patient", "identifier": [ $(id $NATIONAL 840617-2291) ],
    "name": [ { "family": "Jansen", "given": [ "Anna" ] } ], "gender": "female", "birthDate": "1984-06-17" } } ] }
JSON
request record-viewer 'asks for the identifiers of B-87702' "/Patient/\$ihe-pix?sourceIdentifier=$HOSPITAL_B%7CB-87702"
# the clinic's token has no scope for a match, so this one is refused
EXPECT=4 request clinic-c 'asks who Mila Novak could be, without the scope' -X POST --data @- '/Patient/$match' <<JSON
{ "resourceType": "Parameters", "parameter": [ { "name": "resource", "resource": {
    "resourceType": "Patient", "name": [ { "family": "Novak", "given": [ "Mila" ] } ], "birthDate": "1985-06-12" } } ] }
JSON
request hospital-b 'asks for the identifiers of B-81244' "/Patient/\$ihe-pix?sourceIdentifier=$HOSPITAL_B%7CB-81244"

echo
echo "http://localhost:18080/ui/, as m.peeters with the password capture"
