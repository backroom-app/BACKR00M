// Prints "<Name>\t<compiled Body type>" for every ported MCUI piece; see scripts/mcui-check.sh.
for (name, type) in MCUICheckModifiers.bodies {
    print("\(name)\t\(String(reflecting: type))")
}
