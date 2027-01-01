# ThorasicPark Solar Retrofit

Planning analysis for re-panelling a 2016 grid-tied ground-mount PV array (42 × LG 285 W, 2 × SMA SB5000TL-US-22) around an existing Tesla Powerwall 2. The design uses LONGi Hi-MO X10 Scientist 650 W modules (LR7-72HVD-650M); TOPCon modules will not be used. A January 2027 section compares layouts and alternative modules by how well they fit the existing rails. The analysis estimates how many modules fit on the existing racking, compares string-inverter options that reuse the existing Sunny Boys, assesses Victron inverters, and gives Monte Carlo energy estimates with 90% intervals.

**Live site:** https://dmhenke.github.io/ThorasicPark_Solar_Retrofit/

## Repository layout

```
.
├── index.html                      # GitHub Pages site (self-contained, no build step)
├── .nojekyll                       # serve files as-is
├── analysis/
│   ├── retrofit_calcs.R            # string sizing, DC/AC ratios, Monte Carlo energy (base R)
│   └── output/
│       └── retrofit_calcs_output.txt
├── figures/                        # photo overlays, one-line schematic of the existing system, and the scripts that draw them
├── docs/
│   └── design-options.md           # written summary of the options
└── private/                        # git-ignored: permits, manuals, contracts
```

## Reproduce the analysis

```sh
cd analysis
Rscript retrofit_calcs.R > output/retrofit_calcs_output.txt
```

The script uses base R only and `set.seed(27514)`. Assumptions are flagged in comments.

## Deploy

Go to **Settings → Pages → Build and deployment**, set **Source** to *Deploy from a branch*, and pick branch `main`, folder `/ (root)`.

## Privacy

Owner documents (system manual, installer work order, 2015–2016 permit set) contain names, the property address, account and permit numbers, and contract pricing. They are kept in `private/`, which is excluded by `.gitignore`. Do not commit them to this public repository.

## Disclaimer

This is a planning document, not a stamped design. Permitting and interconnection require a licensed professional and approval from the utility and the local AHJ.
