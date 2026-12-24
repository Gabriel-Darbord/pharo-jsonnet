local defaults = import 'defaults.libsonnet';

{
  service(name, index):: defaults.service(name) {
    port: 9000 + index,
    replicas+: 2,
    limits+: { scale:: 4, disk: 10 * super.memory },
  },
}
