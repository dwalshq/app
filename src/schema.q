
trade:([]time:`timestamp$(); sym:`$(); exch:`$(); size:`long$(); price:`float$(); side:`$(); id:`guid$());
quote:([]time:`timestamp$(); sym:`$(); bid:`float$(); bsize:`long$(); ask:`float$(); asize:`long$());
position:([]sym:`$();time:`timestamp$(); pos:`long$())
pnl:([]sym:`$();time:`timestamp$(); pnl:`float$())

/export:([trade; quote; position; pnl])
t:tables[]
export:(raze{enlist[x]!enlist value x}each t)
