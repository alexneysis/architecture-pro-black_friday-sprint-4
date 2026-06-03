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
      _id : "mongodb_shard_1",
      members: [
        { _id : 0, host : "mongodb_shard_1_primary:27018" },
        { _id : 1, host : "mongodb_shard_1_secondary_1:27028" },
        { _id : 2, host : "mongodb_shard_1_secondary_2:27038" },
        { _id : 3, host : "mongodb_shard_1_secondary_3:27048" },
      ]
    }
);
EOF

docker compose exec -T mongodb_shard_2_primary mongosh --port 27019 <<EOF
rs.initiate(
    {
      _id : "mongodb_shard_2",
      members: [
        { _id : 0, host : "mongodb_shard_2_primary:27019" },
        { _id : 1, host : "mongodb_shard_2_secondary_1:27029" },
        { _id : 2, host : "mongodb_shard_2_secondary_2:27039" },
        { _id : 3, host : "mongodb_shard_2_secondary_3:27049" },
      ]
    }
);
EOF

docker compose exec -T mongodb_router mongosh --port 27020 <<EOF
sh.addShard("mongodb_shard_1/mongodb_shard_1_primary:27018");
sh.addShard("mongodb_shard_2/mongodb_shard_2_primary:27019");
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

docker compose exec -T redis_1 bash <<EOF
echo "yes" | redis-cli --cluster create   redis_1:6379 redis_2:6379 redis_3:6379 redis_4:6379 redis_5:6379 redis_6:6379 --cluster-replicas 1
EOF