# SPARTAN-7

Hardware (Verilog) for the Configurable Neural Processor on a **Spartan-7 `xc7s25csga225-1`**.
This is the follow-up of [CNP-ARTY-7](https://github.com/alexchtst-02/CNP-ARTY-7), made smaller for the Spartan-7
and controlled by a Raspberry Pi over **SPI**.

**Status: work in progress.** Some modules are still empty placeholders.

- No AMD / Vivado IP and no block design are used. Everything is plain Verilog in `rtl/`.
- The instruction memory is small (64 words). The host sends instructions over SPI and the
  core refills the memory when it reaches a refill instruction (opcode `0xF`).

## Folder structure

```
SPARTAN-7
├── 📁 rtl          Verilog sources and .mem files (top: control)
├── 📁 tb           testbenches
│   ├── 📁 mem-files   .mem input files for testbenches
│   └── 📁 txt-files   .txt input files for testbenches
├── 📁 tcl
│   ├── 📄 create-project.tcl   creates the Vivado project
│   ├── 📄 load_file.tcl        adds rtl, xdc, and tb files to an open project
│   └── 📁 dump                 output files written by testbenches
└── 📁 xdc          constraints (base.xdc, pins not set yet)
```

## Create the Vivado project

**0. Prerequisites**
- Vivado **2025.2**

**1. Clone the repository**
```bash
git clone https://github.com/alexchtst-02/LSI-2027.git
cd LSI-2027/SPARTAN-7/tcl
```

**2. Create the project**
```bash
vivado -mode batch -source create-project.tcl
```
or from the Vivado GUI: *Tools → Run Tcl Script → `SPARTAN-7/tcl/create-project.tcl`*.

The project is created at `SPARTAN-7/build/lsi_spartan7.xpr`
(part `xc7s25csga225-1`, top `control`, simulation top `tb_seq_addr_generator`).
`build/` is ignored by git.

**3. Add new files later**

After adding files to `rtl/`, `tb/`, or `xdc/`, run this in the Vivado Tcl console
(with the project open):
```tcl
source <path>/SPARTAN-7/tcl/load_file.tcl
```
Files that are already in the project are skipped.

## Simulation

- Testbenches are in `tb/`. Change the simulation top in Vivado
  (*Simulation Sources → right click → Set as Top*) to run another testbench.
- Put input data for testbenches in `tb/mem-files/` (`.mem`) or `tb/txt-files/` (`.txt`).
  They are copied to the simulation folder, so open them by file name only.
- Testbenches that write output files should write to `tcl/dump/`.
