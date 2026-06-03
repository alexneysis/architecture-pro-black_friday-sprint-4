#!/bin/bash

docker compose exec -T mongodb_config mongosh <<EOF
rs.initiate(
  {
    _id : "config_server",
       configsvr: true,
    members: [
      { _id : 0, host : "mongodb_config:27017" }
    ]
  }
);
EOF

docker compose exec -T mongodb_shard_1_primary mongosh --port 27018 <<EOF
rs.initiate(
    {
      _id : "mongodb_shard_1_primary",
      members: [
        { _id : 0, host : "mongodb_shard_1_primary:27018" }
      ]
    }
);
EOF

docker compose exec -T mongodb_shard_2_primary mongosh --port 27019 <<EOF
rs.initiate(
    {
      _id : "mongodb_shard_2_primary",
      members: [
        { _id : 0, host : "mongodb_shard_2_primary:27019" }
      ]
    }
);
EOF

docker compose exec -T mongodb_router mongosh --port 27020 <<EOF
sh.addShard("mongodb_shard_1_primary/mongodb_shard_1_primary:27018");
sh.addShard("mongodb_shard_2_primary/mongodb_shard_2_primary:27019");
sh.enableSharding("somedb");
sh.shardCollection("somedb.helloDoc", { "name" : "hashed" } )
use somedb
db.helloDoc.countDocuments()
for(var i = 0; i < 1000; i++) db.helloDoc.insertOne({age:i, name:"ly"+i})
db.helloDoc.countDocuments()
EOF

docker compose exec -T mongodb_shard_1_primary mongosh --port 27018 <<EOF
use somedb;
db.helloDoc.countDocuments();
EOF

docker compose exec -T mongodb_shard_2_primary mongosh --port 27019 <<EOF
use somedb;
db.helloDoc.countDocuments();
EOF