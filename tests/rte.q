t:use`kx.test;
([assertMatch]) :use`kx.test;
([updTrade;updQuote]): use`rte;
([quote; trade; position]): use`schema

trade:`sym`exch xkey trade;
quote:`sym xkey quote;
position:`sym xkey position;
test_trade:enlist`time`sym`exch`size`price`side`id!(.z.p;`AAPL;`bbg;100;1.;`buy;0Ng);
test_quote:enlist`time`sym`bid`bsize`ask`asize!(.z.p;`AAPL;1.;100;1.2;200);


t.setup[{
  updTrade::`. `updTrade;
  updQuote::`. `updQuote;
  trade::`. `trade;
  position::`. `position;
  quote::`. `quote;
  test_quote::`. `test_quote;
  }]

t.feature`updTrade

t.assertMatch[ 
  {updTrade[`trade] enlist`time`sym`exch`size`price`side`id!(.z.p;`AAPL;`bbg;100;1.;`buy;0Ng); 
   position[`AAPL;`pos]};
  100;
  ([name:"buy 100 AAPL opens position at 100"])]

t.assertMatch[ 
  {updTrade[`trade] enlist`time`sym`exch`size`price`side`id!(.z.p;`AAPL;`bbg;100;1.1;`sell;0Ng); 
   position[`AAPL;`pos]};
  -100;
  ([name:"sell 100 AAPL closes position at -100"])]
t.feature`updQuote

t.assertMatch[
  {updQuote[`quote] test_quote;
   quote[`AAPL;`bid]};
  1.;
  ([name:"quote upserts bid price for AAPL"])]

t.assertMatch[
  {updQuote[`quote] test_quote;
   quote[`AAPL;`ask]};
  1.2;
  ([name:"quote upserts ask price for AAPL"])]


t.teardown[]
