// 1000 services with an overlay. All of them import the same two files.
{
  ['service%d' % index]:
    (import 'lib/production.libsonnet').service('s%d' % index, index)
    { same: (import 'lib/defaults.libsonnet').service('s').port }
  for index in std.range(1, 1000)
}
