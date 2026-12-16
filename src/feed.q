

// modules
schema:   use`schema;
discovery:use`discovery;

.logger:use`kx.log;
.log:.logger.createLog[];
.log.info "Hello World!";

// config
zx:.Q.opt .z.x;
.h.rte:0N;
test_trade:enlist`time`sym`exch`size`price`side`id!(.z.p;`AAPL;`bbg;100;1.;`buy;0Ng);
test_quote:enlist`time`sym`bid`bsize`ask`asize!(.z.p;`AAPL;1.;100;1.2;200);

frst:first 1? 
getTrade:{
  s: frst `AAPL`GOOG`MSFT;
  sd:frst `buy`sell;
  ex:frst `bbg`reuters;
  sz:100* frst 10;
  px:frst 1.;
  enlist`time`sym`exch`size`price`side`id!(.z.p;s;ex;sz;px;sd;0Ng)
  }
pubTrade:{
  .h.rte(`upd;`trade; getTrade[])
  }
pubQuote:{ 
  .h.rte(`upd;`quote; test_quote)
  }

timer:{
  if[null .h.rte;:()];
  if[0=mod[;10]"I"$last":" vs string `second$.z.p; pubTrade[]];
  pubQuote[];
  }
.z.ts:timer

init:{
  myport:string first exec port from discovery.endpoints where proc in`$zx`name;  
  .log.info "Starting the process:", (first zx[`name])," on port: ",myport;
  system"p ",myport;
  peer_port: first exec port from discovery.endpoints where proc in`rte;  
  .log.info "Sleep for 10 seconds to let the RTE start up";
  system"sleep 10"; 
  .log.info "Connecting to peer process";
  .h.rte:hopen hsym`$"q-rte-0:5003";  // process should register instead of this
  .log.info "Connected to peer process: ",string[.h.rte];
  system"t 11000"
  }
init[]
/export([upd; getCallback; updPosition])
