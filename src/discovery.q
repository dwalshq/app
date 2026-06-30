endpoints:([proc:`$()]host:();port:`long$());

upsert[`endpoints] ([proc:`rte`feed]host:2#`localhost;port:5003 5000);

export:([endpoints])
/
set[`:config.json] `proc xkey .j.j([proc:`rte`feed]host:2#`lptp1935;port:5003 5000)

register:{
   
  }

conn:{
  `$":" sv string(`;`$x`host;x`port)
  } 
/x:`proc`host`port!(`rte;"localhost";1234)
