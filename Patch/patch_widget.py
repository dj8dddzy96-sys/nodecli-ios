import sys
p = sys.argv[1]
s = open(p).read()
if '@available(iOS 18.0, *)' not in s:
    s = s.replace('struct ServiceToggleControl: ControlWidget {', '@available(iOS 18.0, *)
struct ServiceToggleControl: ControlWidget {')
    s = s.replace('struct ToggleServiceControlIntent: SetValueIntent {', '@available(iOS 18.0, *)
struct ToggleServiceControlIntent: SetValueIntent {')
    open(p, 'w').write(s)
print(s[:300])
