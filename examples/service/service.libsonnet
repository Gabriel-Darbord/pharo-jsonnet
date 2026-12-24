// One service with its defaults. A variant changes only what is different.
local labels = import 'lib/labels.libsonnet';

{
  assert self.replicas > 0 : 'A service needs a replica.',
  assert std.length(self.name) <= 20 : 'The name %s is too long.' % self.name,

  name: error 'Give the service a name.',
  stage:: 'local',
  host:: 'localhost',
  port: 8080,
  replicas: 1,

  // self is the finished variant, so the address uses its host and port.
  url: 'http://%s:%d/' % [self.host, self.port],
  labels: labels.of(self),
  database: {
    host: $.host,
    pool: 2 * $.replicas,
  },
}
