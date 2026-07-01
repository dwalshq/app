t:use`kx.test;
.logger:use`kx.log;
.log:.logger.createLog[];
.log.info "Unit tests for myapp";

/ useful for running local
/t.setDefaults ([breakOnError:1b;breakOnFail:1b])
t.runFile[`:tests/rte.q];

r:t.junitReport r0:t.getReport[];
.log.info "Number of successful tests: ",string[count where`pass=r0.status];
.log.info "Number of failed tests: ",string[count where`fail=r0.status];

$[`fail in r0.status; exit 1; exit 0];
