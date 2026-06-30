

// modules
schema:   use`schema;
if[`name in key .Q.opt .z.x; discovery:use`discovery];

.logger:use`kx.log;
.log:.logger.createLog[];
.log.info "Hello World!";

// config
zx:.Q.opt .z.x;
test_trade:enlist`time`sym`exch`size`price`side`id!(.z.p;`AAPL;`bbg;100;1.;`buy;0Ng);
test_quote:enlist`time`sym`bid`bsize`ask`asize!(.z.p;`AAPL;1.;100;1.2;200);

trade:`sym`exch xkey schema.trade
quote:`sym xkey schema.quote
position:`sym xkey schema.position
pnl:`sym xkey schema.pnl

updTrade:{[t;x]
  .debug.trade:`t`x!(t;x);
  upsert[`trade] cols[trade]#x;
  x:first x;
  orig_pos:0^position[x`sym;`pos];
  sd:(`buy`sell!1 -1) x`side;
  new_pos:(sd*x`size)+orig_pos;
  upsert[`position] `sym`time`pos!(x`sym;.z.p;new_pos);
  }
updQuote:{[t;x] /todo
  .debug.quote:`t`x!(t;x);
  upsert[`quote] cols[quote]#x;
  // todo - pnl calc
  }
updNull:{[t;x]
  .log.info "No callback defined for this table: ",string[t];
  }

callback:`trade`quote!(`updTrade;`updQuote)


// @fileOverview  retrieve function to be called when process receives an update for a table.
// @param t {Symbol}  table name
// @returns {Symbol}  function name 
getCallback:{[t]
  foo:$[t in key callback; callback[t]; `updNull];
  foo
  }

// @fileOverview  function called when process receives an update.
// @param t {Symbol}  table name for update
// @param x {Dict}    payload with update for table
// @returns {Null}
upd:{[t;x]
  foo:getCallback t;
  .[value[foo]; (t;x); {.log.info "Error"}]
  }


init:{
  myport:string first exec port from discovery.endpoints where proc in`$zx`name;  
  .log.info "Starting the process:", (first zx[`name])," on port: ",myport;
  system"p ",myport;
  }
if[`name in key zx; init[]]
export:.z.m; /([upd; getCallback; updPosition])
