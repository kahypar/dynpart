DATA_DIR="${PWD}/../data"

if [ ! -d "$DATA_DIR" ]; then
        echo "Creating directory for benchmark result data."
        mkdir -p $DATA_DIR
fi

echo "=== Downloading benchmark results to ${DATA_DIR}... ==="

# random mixed changelists
wget https://zenodo.org/records/23667029/files/dynamic_hypergraph_changelists_mixed.zip?download=1 -O $DATA_DIR/dynamic_hypergraph_changelists_mixed.zip
unzip $DATA_DIR/dynamic_hypergraph_changelists_mixed.zip -d $DATA_DIR
rm -rf $DATA_DIR/dynamic_hypergraph_changelists_mixed.zip

# random walk changelists
wget https://zenodo.org/records/23667029/files/dynamic_hypergraph_changelists_random_walk.zip?download=1 -O $DATA_DIR/dynamic_hypergraph_changelists_random_walk.zip
unzip $DATA_DIR/dynamic_hypergraph_changelists_random_walk.zip -d $DATA_DIR
rm -rf $DATA_DIR/dynamic_hypergraph_changelists_random_walk.zip 

# rta changelists
wget https://zenodo.org/records/23667029/files/dynamic_hypergraph_changelists_rta.zip?download=1 -O $DATA_DIR/dynamic_hypergraph_changelists_rta.zip
unzip $DATA_DIR/dynamic_hypergraph_changelists_rta.zip -d $DATA_DIR/rta_changelists
rm -rf $DATA_DIR/dynamic_hypergraph_changelists_rta.zip 

#streaming changelists
wget https://zenodo.org/records/23667029/files/streaming.zip?download=1 -O $DATA_DIR/streaming.zip
unzip $DATA_DIR/streaming.zip -d $DATA_DIR
rm -rf $DATA_DIR/streaming.zip