// The shop is a service. Both variants import this file.
(import 'service.libsonnet') {
  name: 'shop',
  labels+: { team: 'sales' },
}
