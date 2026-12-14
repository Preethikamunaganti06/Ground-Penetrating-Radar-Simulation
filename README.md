# Ground Penetrating Radar (GPR) Simulation Using MATLAB
MATLAB-based simulation of a Ground Penetrating Radar (GPR) system for subsurface target detection, incorporating radar signal generation, noise modelling, signal processing and target depth estimation.

## Project Overview
This project implements a Ground Penetrating Radar (GPR) simulation using MATLAB to study subsurface target detection.

The simulation models transmitted radar chirps, reflections from multiple buried targets, noise addition, signal filtering, background removal and target peak detection.

## Objectives
- Generate a frequency-modulated radar chirp.
- Simulate echoes from multiple buried targets.
- Generate a GPR radargram.
- Analyse the effect of Additive White Gaussian Noise (AWGN).
- Apply Butterworth bandpass filtering.
- Perform background removal.
- Detect target echo peaks.

## Simulation Parameters
| Parameter | Value |
|---|---|
| Sampling Frequency | 1 GHz |
| Chirp Frequency Range | 20–200 MHz |
| Pulse Duration | 100 ns |
| Relative Permittivity | 9 |
| Number of Targets | 3 |
| Target Depths | 0.5 m, 1.0 m, 1.5 m |
| SNR | 10 dB |

## Methodology

1. Transmitted Chirp Generation
2. Multiple Buried Target Echo Simulation
3. GPR Radargram Generation
4. AWGN Noise Addition
5. Butterworth Bandpass Filtering
6. Background Removal
7. Target Peak Detection
8. Comparing the MATLAB output with the calculated output

## Technologies Used
- MATLAB
- Radar Signal Processing
- Digital Signal Processing
- AWGN Noise Modelling
- Butterworth Filtering

## Requirements
- MATLAB
- Signal Processing Toolbox
- Communications Toolbox (for AWGN functionality)

## How to Run
1. Clone or download this repository.
2. Open MATLAB.
3. Open `GPR_Simulation.m`.
4. Run the script.
5. Observe the generated radar signals, radargrams and target detection plots.

## Project Scope and Limitations

This project demonstrates a simplified MATLAB-based Ground Penetrating Radar (GPR) simulation for detecting multiple buried targets at different horizontal positions and depths.

Although the simulation supports configurable target positions and multiple targets, it has the following limitations:

1. **Fixed Simulation Time Window:** The simulation uses a fixed pulse duration and time vector. Very deep targets may produce echoes outside the available time window.

2. **Limited Scanning Range:** The antenna scans a predefined horizontal range of -1 m to +1 m. Targets outside this range may not be represented accurately in the radargram.

3. **Simplified Soil Model:** The soil is assumed to have uniform relative permittivity. Variations in soil composition, moisture and conductivity are not considered.

4. **Idealised Signal Propagation:** The simulation does not fully model electromagnetic wave attenuation, dispersion, scattering or antenna characteristics.

5. **Target Detection Dependency:** Peak detection uses expected target echo times derived from predefined target depths. Therefore, it is not a completely blind or independent target detection system.

6. **Overlapping Echoes:** Closely spaced targets may produce overlapping reflections, making individual target identification difficult.

7. **Computational Constraints:** Increasing the number of targets and antenna scanning positions may increase simulation time and computational requirements.

## Future Improvements

- Implement adaptive simulation time windows for deeper targets.
- Extend the antenna scanning range.
- Incorporate different soil properties and heterogeneous subsurface models.
- Include realistic electromagnetic propagation and antenna characteristics.
- Develop independent target detection algorithms without prior knowledge of target depths.
- Improve the separation and detection of closely spaced targets.
- Explore advanced signal-processing and image-processing techniques.

## Author
Preethika

B.Tech – Electronics and Communication Engineering
