#!/bin/bash
# usage: matrix.sh label
export PYTHONIOENCODING=utf-8 LC_ALL=C.UTF-8
W=$(mktemp -d); mkdir $W/cal; cat > $W/conf <<C
[calendars]
[[one]]
path = $W/cal
[locale]
local_timezone = Europe/Berlin
default_timezone = Europe/Berlin
timeformat = %H:%M
dateformat = %d.%m.
longdateformat = %d.%m.%Y
datetimeformat = %d.%m. %H:%M
longdatetimeformat = %d.%m.%Y %H:%M
[default]
default_calendar = one
print_new = path
[sqlite]
path = $W/db
C
K="khal -c $W/conf"
show(){ python -I ci-check/parse.py "$1"; }
run(){ echo "## $1"; shift; f=$($K new "$@" 2>$W/err); rc=$?; echo "rc=$rc $(tail -1 $W/err)"; [ -f "$f" ] && show "$f"; }
E="13.03.2027 12:00 13:00 Visit"
echo "===== $1"
run one -g work $E
run two -g work,private $E
run spaces -g ' work ,  team meeting , private ' $E
run emptyitem -g 'work,,private' $E
run emptystring -g '' $E
run comma -g ',' $E
run trailing -g 'work,' $E
run quotes -g '"work,private",x' $E
run semicolon_backslash -g 'a;b,c\d,e\,f' $E
run unicode -g 'práce,会議,🎉' $E
run dup -g 'a,a' $E
run long -g "$(printf 'category%s,' {1..15})end" $E
run none $E
run repeat -g work,private -r weekly -u 13.05.2027 $E
echo "## format"
sed 's/print_new = path/print_new = event/' $W/conf > $W/conf2
khal -c $W/conf2 new -g 'work, private' --format '[{categories}] {title}' $E
khal -c $W/conf2 new -g 'work, private' --json categories --json title $E
echo; echo "## interactive new -i"
printf 'Inter\n14.03.2027 12:00 14.03.2027 13:00\n\n\nn\n' | $K new -i -g 'work, private' 13.03.2027 12:00 13:00 Inter >$W/out 2>&1; echo rc=$?
f=$(grep -l Inter $W/cal/*.ics); show "$f"
echo "## edit: set categories to x, y"
f=$($K new 15.03.2027 12:00 13:00 Editme); printf 'c\nx, y\nn\n' | $K edit Editme >$W/out 2>&1; echo rc=$?; show "$f"
echo "## edit: trailing comma"
printf 'c\nx,\nn\n' | $K edit Editme >$W/out 2>&1; echo rc=$?; show "$f"
echo "## import"
cat > $W/i.ics <<C
BEGIN:VCALENDAR
VERSION:2.0
PRODID:-//x//EN
BEGIN:VEVENT
UID:imp1
DTSTAMP:20270101T000000Z
DTSTART:20270316T120000Z
DTEND:20270316T130000Z
SUMMARY:Imported
CATEGORIES:work,private
END:VEVENT
END:VCALENDAR
C
$K import --batch $W/i.ics; echo rc=$?; show $(grep -l Imported $W/cal/*.ics)
