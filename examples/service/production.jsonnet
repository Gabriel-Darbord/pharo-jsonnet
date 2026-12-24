local labels = import 'lib/labels.libsonnet';

(import 'shop.libsonnet') {
  stage:: 'production',
  host:: std.extVar('host'),
  replicas: 4,
  database+: {
    host: 'db.' + super.host,
    pool+: 2,
  },
  monitor: labels.of(self) + { url: $.url + 'health' },
}
