// The standard library: 2000 names are sorted, joined, formatted and written as YAML.
local names = std.makeArray(2000, function(i) 'n%04d' % ((i * 7919) % 2000));
{
  sorted: std.sort(names)[:3],
  joined: std.length(std.join(',', names)),
  yaml: std.length(std.manifestYamlDoc({ [name]: { upper: std.asciiUpper(name) } for name in names })),
}
