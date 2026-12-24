{
  of(service):: {
    app: service.name,
    [if service.stage != 'local' then 'stage']: service.stage,
  },
}
