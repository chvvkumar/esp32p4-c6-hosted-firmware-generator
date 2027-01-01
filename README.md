# ESP32-P4 + ESP32-C6 Hosted Firmware Generator

This PowerShell script automates the build and deployment of ESP32-P4 in a Hosted configuration with an ESP32-C6 as the slave network adapter.

It handles the environment setup, building the host application (with embedded slave firmware), and generating flashable bin files.

## Features

- **Automated Environment Setup**: Automatically checks for and installs the required ESP-IDF version (Default: v5.5.7) if a local installation is not provided.
- **Device Profiles**: Selects flash size, partition layout, ESP32-P4 silicon revision and, for boards with a screen, the display driver per target board.
- **Slave Build from Source**: builds the ESP32-C6 slave firmware from source (using the same ESP-IDF version) to ensure compatibility.
- **Host Build Automation**: Configures the ESP32-P4 host example project (SDIO) from ESP-IDF and embeds the slave binary for OTA flashing.
- **Artifact Export**: Consolidates all necessary binaries (bootloader, partition table, app, slave firmware) into a single output directory.
- **Flash Helper**: Generates a ready-to-use script for flashing the device and offers immediate flashing capabilities.

## Prerequisites

Ensure the following tools are installed and available in your system `PATH`:

1.  **PowerShell** (Windows default)
2.  **Git**: Download Git
3.  **Python 3.x**: Download Python

## Usage

Open PowerShell and navigate to the directory containing the script.

### 1. Basic Execution
Run with default settings. This will use `C:\ESP_Build_Fast` as the working directory and download ESP-IDF v5.5.7. The script lists the device profiles and asks which one to build.

```powershell
.\Build-EspHostedFirmware.ps1
```

### 2. Custom Working Directory
Specify a custom directory for downloading tools and building the project.

```powershell
.\Build-EspHostedFirmware.ps1 -WorkDir "C:\Projects\ESP_Hosted"
```

### 3. Using an Existing ESP-IDF
If you already have ESP-IDF installed, provide the path to skip the download/install phase.

```powershell
.\Build-EspHostedFirmware.ps1 -ExistingIdfPath "C:\Espressif\frameworks\esp-idf-v5.5.7"
```

The installation must have the `esp32p4` and `esp32c6` toolchains. If `export.ps1` reports missing tools, run `install.ps1 esp32p4,esp32c6` in that ESP-IDF folder once.

### 4. Selecting a Device
Pass `-Device` with a profile id to skip the prompt. A non-interactive session requires it.

```powershell
.\Build-EspHostedFirmware.ps1 -Device waveshare-p4-touch-7b
```

## Device Profiles

Each folder under `devices\` holds one profile. The folder name is the profile id.

| Id | Board | Screen | P4 silicon | Flash size | Slave offset |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `headless` | Any ESP32-P4 + ESP32-C6 board, serial console only | None | Below 3.0 | 8MB | `0x5F0000` |
| `waveshare-p4-touch-3.4c` | Waveshare ESP32-P4-WIFI6-Touch-LCD-3.4C | 800x800 round | Below 3.0 | 16MB | `0xB00000` |
| `waveshare-p4-touch-4b` | Waveshare ESP32-P4-WIFI6-Touch-LCD-4B | 720x720 square | Below 3.0 | 16MB | `0xB00000` |
| `waveshare-p4-touch-4c` | Waveshare ESP32-P4-WIFI6-Touch-LCD-4C | 720x720 round | Below 3.0 | 16MB | `0xB00000` |
| `waveshare-p4-touch-7b` | Waveshare ESP32-P4-WIFI6-Touch-LCD-7B | 1024x600 | 3.x | 16MB | `0xB00000` |

Profiles with a screen show the co-processor update progress on the display. They share the code, partition table and sdkconfig in `devices\_common-display`.

ESP32-P4 silicon below revision 3.0 and revision 3.x need different binaries, and ESP-IDF 5.5.3 and later build for 3.x unless told otherwise. Each profile therefore sets `P4Rev`. Firmware built for one silicon line does not boot on the other, so flash only the image built for your board.

### On-Screen Progress

The update starts at power-on without confirmation. The photos show the `waveshare-p4-touch-7b` build.

| 1. Connecting to the ESP32-C6 | 2. Writing the firmware |
| :--- | :--- |
| ![Connecting to the ESP32-C6](docs/images/7b-1-connecting.jpg) | ![Update in progress at 15 percent](docs/images/7b-2-updating.jpg) |

| 3. Update complete, board restarts | 4. After the restart |
| :--- | :--- |
| ![Update complete, restarting](docs/images/7b-3-complete.jpg) | ![Co-processor up to date](docs/images/7b-4-up-to-date.jpg) |

The blue line shows the version in this firmware (`host`) and the version running on the ESP32-C6 (`slave`). The update runs whenever the two differ. When they match, the board shows screen 4 and does nothing else.

### Adding a Device

1. Create `devices\<id>\device.psd1`. Copy an existing profile as a starting point.
2. Set `P4Rev` to `lt3` (silicon below 3.0) or `v3` (3.x). The script refuses a profile without it.
3. Set `FlashSize` and `SlaveOffset`. `SlaveOffset` must match the `slave_fw` partition offset.
4. For a board with a screen, set `HasDisplay = $true` and fill in `Bsp` with the board support package name, CMake component name and version from the ESP Component Registry. The package must be built on `esp_lvgl_port`.
5. Optional: set `Rotate180 = $true` if the picture is upside down with the board standing the normal way up. The 7B profile sets it.
6. Optional: set `SdkconfigFragment` to a file in the profile folder with board-only sdkconfig lines, and `PartitionsCsv` to replace the shared partition table.
7. Run `tools\Test-DeviceProfiles.ps1` after updating its expected id list.

## Parameters

| Parameter | Default | Description |
| :--- | :--- | :--- |
| `-IdfVersion` | `v5.5.7` | The ESP-IDF version tag to clone and use for the build. Ignored when `-ExistingIdfPath` is set. |
| `-WorkDir` | `C:\ESP_Build_Fast` | The root directory where the environment, repositories, and builds are stored. |
| `-OutputDir` | `WorkDir\firmware` | The destination folder for the final compiled binaries. |
| `-Device` | `""` | The device profile id. If empty, the script prompts for one. |
| `-EspHostedRef` | `release/v2.x` | The esp-hosted-mcu branch or tag to build from. Host and slave are both built from this source. The 3.x line (`main`) has a different layout and is not supported. |
| `-ExistingIdfPath` | `""` | (Optional) Full path to a local ESP-IDF installation. |
| `-SlaveChip` | `esp32c6` | Not used. The device profile sets the slave chip. |

## Output Artifacts

Upon successful completion, the `OutputDir` will contain the following files:

- **bootloader.bin**: The project bootloader.
- **partition-table.bin**: The partition table configuration.
- **ota_data_initial.bin**: OTA data initialization binary.
- **host_performs_slave_ota.bin**: The main ESP32-P4 host application.
- **network_adapter.bin**: The ESP32-C6 slave firmware (standalone copy).
- **merged-flash.bin**: All of the above in one file. Flash it at address `0x0000`.
- **flash_firmware.ps1**: A generated script to flash all files to the device.

## Flashing the Device

### Immediate Flashing
The script will prompt you at the end: `Do you want to flash the device now? (y/N)`. If you select **Yes**, you will be asked to enter the COM port (e.g., `COM3`).

### Flashing Later
A convenience script `flash_firmware.ps1` is generated in the output folder.

1.  Open PowerShell.
2.  Navigate to the output folder (e.g., `C:\ESP_Build_Fast\firmware`).
3.  Run the script:
    ```powershell
    .\flash_firmware.ps1
    ```
    *Note: You may need to edit this file to change the COM port if it differs from the default or the one provided during the build.*

### Example output 

run
```shell
idf.py -p COMXX monitor
```

```powershell
I (2211) transport: Base transport is set-up, TRANSPORT_TX_ACTIVE
I (2217) H_API: Transport active
I (2220) transport: Slave chip Id[12]
I (2223) transport: raw_tp_dir[-], flow_ctrl: low[60] high[80]
I (2228) transport: transport_delayed_init
I (2232) esp_cli: Registering command: crash
I (2236) esp_cli: Registering command: reboot
I (2240) esp_cli: Registering command: mem-dump
I (2245) esp_cli: Registering command: task-dump
I (2249) esp_cli: Registering command: cpu-dump
I (2253) esp_cli: Registering command: heap-trace
I (2258) esp_cli: Registering command: sock-dump
I (2262) esp_cli: Registering command: host-power-save
I (2267) hci_stub_drv: Host BT Support: Disabled
I (2271) H_SDIO_DRV: Received INIT event
I (2275) H_SDIO_DRV: Event type: 0x22
I (2278) H_SDIO_DRV: Write thread started
I (2342) host_performs_slave_ota: ESP-Hosted initialized successfully
I (2436) RPC_WRAP: Coprocessor Boot-up
I (2438) host_performs_slave_ota: Host firmware version: 2.11.5
I (2438) host_performs_slave_ota: Slave firmware version: 2.11.3
I (2440) host_performs_slave_ota: Versions compatible - OTA not required
I (2446) main_task: Returned from app_main()
```
