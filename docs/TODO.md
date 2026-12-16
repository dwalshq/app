1. update the discovery.q to rely on the **etcd module**. this will require starting a etcd server in the app as well

1. endpoints and max position limits should be published through etcd as key value pairs

1. show how to launch the app on bare metal rather than simply through a container. this should use a yaml file to call qmamba.install

1. test_quote to be replaced with a getQuote to introduce more dynamic pricing

1. expand the RTE to include the pnl

1. RTE to publish the pnl and position tables via a pubsub module.

1. At a set time (5pm EST), the pnl and position tables should be written to a google sheet on s3/gcp

1. introduce an RDB which can service queries. RDB should hold a keyed via of the position and pnl tables

1. postman collection getting authorization from Azure Entra ID before attempting to query the RDB