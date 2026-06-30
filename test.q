t:use`kx.test;
t.runFile[`:tests/rte.q];
show r0:t.getReport[];
r:t.junitReport r0;
-1 each r;
exit 0
