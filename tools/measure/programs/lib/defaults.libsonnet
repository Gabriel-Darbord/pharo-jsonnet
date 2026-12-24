{
  service(name):: {
    assert self.replicas > 0 : 'no replica',
    name: name,
    port: 8080,
    replicas: 1,
    url: 'http://%s:%d/' % [self.name, self.port],
    limits: { cpu: self.scale, scale:: 1, memory: 128 * self.scale },
  },
}
