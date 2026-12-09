<h1 align="center">DynPart - Dynamic Graph and Hypergraph Partitioner</h1>

License|Zenodo
:--:|:--:
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)|[![DOI](https://zenodo.org/badge/205879380.svg)](https://zenodo.org/badge/latestdoi/205879380)

Table of Contents
-----------

   * [DynPart](#dynpart)
   * [Getting Started](#getting-started)
   * [Reproducing Results](#reproducing-results)
   * [Building From Source](#building-from-source)
   * [Input Format](#input-format)
   * [Running DynPart](#running-dynpart)


DynPart
-----------
DynPart is a dynamic hypergraph partitioning algorithm that can efficiently maintain a high-quality balanced partition of a hypergraph under dynamic changes. Changes include the insertion and deletion of hyperedges, vertices and pins. DynPart computes a initial partition of the hypergraph using the Mt-KaHyPar framework. It utilizes incremental refinement, localized FM-based refinement and V-Cycles to move vertices between blocks on the fly and maintain a high-quality partition.

### Mt-KaHyPar
DynPart is based on the [Mt-KaHyPar][Mt-KaHyPar] framework. If you plan to partition non-dynamic hypergraphs, we recommend using Mt-KaHyPar instead of DynPart.

### Reproducing Results
The results presented in the paper "DynPart: Fully Dynamic Hypergraph Partitioning" can be reproduced using the instructions in the [Reproducing Results](#reproducing-results) section. The datasets and the raw benchmark result can be found in the [Zenodo repository](https://zenodo.org/records/23667029).


Getting Started
-----------

### Docker

From the root of the checkout, build the development image and open a shell.

```sh
docker build -t dynpart-dev .
docker run --rm -it --user "$(id -u):$(id -g)" -e HOME=/tmp \
    -v "$PWD:/workspace" dynpart-dev
```
To skip the plotting dependencies, build with `docker build --target build-tools -t dynpart-dev .`.

### Nix Flake

Nix Flakes were used during the development of DynPart to create a reproducible development environment. To use it, ensure you have the Nix Packet Manager installed and run the following command in the root of the repository:

```sh
nix develop
```


Reproducing Results
-----------

In the paper "DynPart: Fully Dynamic Hypergraph Partitioning" we benchmark DynPart in two different types of experiments. The first category evaluates the performance of DynPart on a set of 100 hypergraph partitioning benchmark instances with
three different fully dynamic update workloads. The second category evaluates the performance of DynPart on a set of graphs commonly used in dynamic graph partitioning, streaming the vertices.

For simplicity, we provide scripts to download the datasets, run the benchmarks, extract the results and plot the figures presented in the paper. The scripts can be found in the `scripts` directory.

### Reproduce all Benchmarks
To run and evaluate all experiments and plot the results, run the following commands:
    
    cd scripts
    ./run_all.sh

### Fast Evaluation Reproduction: 
To quickly evaluate the results of the experiments presented in the paper without re-running the benchmarks use the following commands to download the benchmark results from the Zenodo repository and plot the results, run the following commands:

    cd scripts
    ./download_results.sh
    ./plot.sh

Streaming Experiments include data points from external competitors like [FREIGHT][FREIGHT] we included the measured data points in the Zenodo repository. Use the fast evaluation reproduction to recreate the plots in the paper including the external competitors.


Building From Source
-----------

### Requirements

 - A 64-bit Linux operating system.
 - A modern, C++17-ready compiler such as `g++` version 7 or higher, `clang` version 11.0.3 or higher, or `MinGW` compiler on Windows.
 - The [cmake][cmake] build system (>= 3.26).
 - The [Boost - Program Options][Boost.Program_options] library and the boost header files (>= 1.48).
   If you don't want to install boost by yourself, you can add the `-DKAHYPAR_DOWNLOAD_BOOST=On` flag
   to the cmake command to download, extract, and build the necessary dependencies automatically.
 - The [Intel Thread Building Blocks][tbb] library (TBB, minimum required version is OneTBB 2021.5.0).
   If you don't want to install TBB by yourself, you can add the `-DKAHYPAR_DOWNLOAD_TBB=On` flag
   to the cmake command to download oneTBB and extract the necessary dependencies automatically.
 - The [Portable Hardware Locality][hwloc] library (hwloc). This dependency is not strictly necessary,
   you can add the `-DKAHYPAR_DISABLE_HWLOC=On` flag to remove it.

The following command will install most of the required dependencies on a Ubuntu machine:

    sudo apt-get install libtbb-dev libhwloc-dev libboost-program-options-dev

### Build Commands

To build DynPart, use the following commands:

1. Clone the repository including submodules:

   ```git clone https://github.com/kahypar/dynpart.git```
2. Create a build directory: `mkdir build && cd build`
3. Run cmake: `cmake .. --preset=minimal`
4. Run make: `make dynpart -j4`

The build produces the executable `dynpart`, which can be found in `build/application/`.

### Plotting

Dependencies for plotting can be found in the `flake.nix` file.


Input Format
-----------

### Input Hypergraph Format
The algorithm expects an input hypergraph in the **hMetis** format. The first line of the input file must contain two integers: the number of vertices and the number of hyperedges. Each subsequent line represents a hyperedge and contains a list of vertex IDs that are part of that hyperedge. IDs are 1-based.

### Input Changelist Format
The algorithm expects a changelist file in the following format:
- The first line contains a single integer `n`, which is the **number of changes** in the changelist.
- Each Change is represented by 6 lines:
  - **Added Vertices**: Space separated list of ID's for vertices added to the hypergraph in the current change
  - **Added Hyperedges**: Space separated list of ID's for hyperedges added to the hypergraph
  - **Added Pins**: Space separated list of pairs of vertex and hyperedge ID's for pins added to the hypergraph, e.g. `(vertexID,hyperedgeID) (vertexID,hyperedgeID) ...`
  - **Removed Vertices**: Space separated list of ID's
  - **Removed Hyperedges**: Space separated list of ID's for hyperedges removed from the hypergraph
  - **Removed Pins**: Space separated list of pairs of vertex and hyperedge ID's for pins removed from the hypergraph, similar to the added pins format.


Running DynPart
-----------

To dynamically partition a **hypergraph** and its **changelist**, run the following command:

    ./application/dynpart -h <path-to-hgr> --d-changes-file <path-to-changelist-file> --preset-type=mutable -o km1 -k <# blocks> -e <imbalance (e.g. 0.03)> -v 0 --p-enable-community-detection=0 --d-strategy "localFM_rebalance_vcycle" --d-sb-threshold 5 --d-fm-buffer 100 --d-vcycle-step-size-pct <frequency of vcycles (e.g. 0.1)>

Run `--help` for a detailed description of the different program options. The most relevant options for dynamic partitioning are listed under **Dynamic Options** and start with the prefix `--d-`.

[cmake]: http://www.cmake.org/ "CMake tool"
[Boost.Program_options]: http://www.boost.org/doc/libs/1_58_0/doc/html/program_options.html
[tbb]: https://software.intel.com/content/www/us/en/develop/tools/threading-building-blocks.html
[hwloc]: https://www.open-mpi.org/projects/hwloc/
[Mt-KaHyPar]: https://github.com/kahypar/mt-kahypar
[FREIGHT]: https://github.com/KaHIP/FREIGHT
