# Genuine ModelSim screenshots to add

The uploaded ZIP did **not** contain PNG/JPG screenshots. After checking out the project and running ModelSim, save screenshots with **these exact filenames**:

| Filename | Capture |
|---|---|
| `single_cycle_pass.png` | Transcript showing `PASS: SINGLE CYCLE PROCESSOR` |
| `forwarding_waveform.png` | Waveforms with PC, ForwardA/B, Stall, and stage instructions |
| `forwarding_pass.png` | Transcript with 5 forwarding events, 1 stall, and PASS |
| `branch_prediction_waveform.png` | Waveforms with PC, PredNext, ActualNext, Taken, Redirect |
| `branch_prediction_pass.png` | Transcript with redirect and prediction counts and PASS |
| `control_flow_pass.png` | Transcript showing `14 PASS, 0 FAIL` |

Use `do scripts/wave_forwarding.do` and `do scripts/wave_branch_prediction.do` to set up waveforms. On Windows you can use **Win+Shift+S** to capture the real ModelSim window. Upload the images to this folder, then add them to this page and/or the main README.

Do not upload simulator `.wlf` caches as replacements for readable images, and do not edit counts or PASS statements inside screenshots.
