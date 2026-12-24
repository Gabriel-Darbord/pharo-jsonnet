// 100 overlays on one object. Each reads the field below it.
std.foldl(
  function(object, index) object { n: super.n + 1, deep+: { n+: 1, last: index } },
  std.range(1, 100),
  { n: 0, twice: self.n * 2, deep: { n: 0 } }
)
