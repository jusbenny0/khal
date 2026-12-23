import re, sys
import vobject, icalendar
raw = open(sys.argv[1], newline="", encoding="utf-8").read()
un = raw.replace("\r\n ", "")
print("  raw   ", [l for l in un.split("\r\n") if l.startswith("CATEGORIES")],
      "maxline", max(len(l.encode()) for l in raw.split("\r\n")), "bareLF", bool(re.search(r"(?<!\r)\n", raw)))
v = vobject.readOne(raw).vevent
print("  vobj  ", v.categories.value if hasattr(v, "categories") else None)
for e in icalendar.Calendar.from_ical(raw).walk("VEVENT"):
    c = e.get("CATEGORIES"); print("  ical  ", [str(x) for x in c.cats] if c is not None else None)
